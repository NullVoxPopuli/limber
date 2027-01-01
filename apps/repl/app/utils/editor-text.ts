import { tracked } from '@glimmer/tracking';
import { assert } from '@ember/debug';
import { isDestroyed, isDestroying, registerDestructor } from '@ember/destroyable';
import { service } from '@ember/service';
import { buildWaiter } from '@ember/test-waiters';
import { isTesting, macroCondition } from '@embroider/macros';

import LZString from 'lz-string';

const { compressToEncodedURIComponent } = LZString;

import { formatFrom, type FormatQP, formatQPFrom } from '#app/languages.gts';

import { encodeFiles, fileFromParams, parseFiles } from 'limber/utils/messaging';

import type RouterService from '@ember/routing/router-service';

const DEBOUNCE_MS = 250;
const queueWaiter = buildWaiter('FileURIComponent::queue');

export async function shortenUrl(url: string) {
  const response = await fetch(`https://links.nvp.gg/api/v1/links`, {
    method: 'POST',
    headers: {
      Accept: 'application/vnd.api+json',
      'Content-Type': 'application/vnd.api+json',
    },
    body: JSON.stringify({ data: { type: 'link', attributes: { original: url } } }),
  });

  const json = await response.json();

  if (!response.ok) {
    const [error] = json.errors;

    throw new Error(error.detail ?? error.title);
  }

  const shortUrl = json.data.attributes.shortUrl;

  /**
   * We don't need to replace if the REPL is on the nvp.gg domain
   */
  if (location.href.includes('glimdown.com')) {
    // fake our custom domain
    // Will be done for us later
    return shortUrl.replace('nvp.gg', 'share.glimdown.com');
  }

  return shortUrl;
}

/**
 * Manages the URL state, representing the editor text.
 * Editor text may be newer than the URL state.
 *
 * Text + Format = File. The URL represents a file.
 *
 * --------------------------------------------------------------
 *
 * NOTE: that the URL (and this service) *never* sets the editor content.
 *       Editor content flows unidirectionally to the URL.
 *
 *       The only time the URL is read is on page load.
 *
 * Query Params:
 *  - t: Original URI-encoded text // original implementation
 *  - c: Compressed URI-encoded text // new implementation
 *  - f: Compressed JSON of the other files, as path → text
 *
 * Flow:
 *  - on load:
 *    - read URL: determine if plain text or encoded (via query param)
 *      - if plain text,
 *        - write to Editor
 *      - if encoded,
 *        - decode
 *        - write to Editor
 *
 *  - on editor update:
 *    - write to URL (debounced and encoded)
 *
 *  - on ctrl+s
 *    - write URL to clipboard
 *
 * We do this here instead if a route, because the routing system can't be trusted :(
 */
export class FileURIComponent {
  @service accessor router!: RouterService;

  #currentURL = () => {
    // On initial load,
    // we may not have a currentURL, because the first transition has yet to complete
    // NOTE: this omits the origin. We add the origin later so we can use `new URL(..)`
    let base = this.router.currentURL;

    if (macroCondition(isTesting())) {
      base ??= (this.router as any) /* private API? */?.location?.path;
    } else {
      base ??= window.location.toString();
    }

    if (base && !base.includes(window.origin)) {
      return window.origin + base;
    }

    return base ?? window.location.toString();
  };

  #initialFile: ReturnType<typeof fileFromParams> | undefined;

  @tracked accessor _text: undefined | null | string;
  @tracked accessor _files: undefined | Record<string, string>;

  /**
   * Used so we no-op when qps match
   */
  get #currentQPs(): Record<string, unknown> {
    return this.router.currentRoute?.queryParams ?? {};
  }

  get #fromURL() {
    if (!this.#initialFile) {
      this.#initialFile = fileFromParams(this.#currentURL().split('?')[1] ?? location.search);
    }

    return this.#initialFile;
  }

  get #text() {
    return this._text ?? this.#fromURL.text;
  }

  /**
   * The files next to the entry, as path → text.
   */
  get files(): Record<string, string> {
    return this._files ?? this.#fromURL.files;
  }

  /**
   * Replaces all of the files next to the entry.
   */
  setFiles = (files: Record<string, string>) => {
    this._files = files;
    this.#tokens.push(queueWaiter.beginAsync());
    this.#pendingFiles = files;
    this.#pushUpdate();
  };
  set #text(value) {
    this._text = value;
  }

  get format(): FormatQP {
    const location = this.#currentURL();

    const search = location.split('?')[1];
    const queryParams = new URLSearchParams(search);

    return formatFrom(queryParams.get('format'));
  }
  set format(value: string) {
    this.#updateFormatQP(value);
    this.#pushUpdate();
  }

  constructor() {
    registerDestructor(this, () => {
      this.#cleanup();
    });
  }

  get decoded() {
    return this.#text;
  }

  /**
   * When the user presses control+s or command+s,
   * - wait for the queue to flush
   *   - copy the updated URL to the clipboard
   *   - display a message to the user that the URL is now in their clipboard
   */
  toClipboard = async () => {
    this.flush();

    let url = location.origin + this.router.currentURL;

    if (window.location.href.includes('glimdown.com')) {
      try {
        url = await shortenUrl(url);
      } catch (e) {
        console.error(`Could not shorten the URL`);
        console.error(e);
      }
    }

    await navigator.clipboard.writeText(url);
  };

  /**
   * Called during normal typing.
   */
  set = (rawText: string, format: FormatQP, extraQPs?: undefined | Record<string, string>) => {
    this.#updateFormatQP(format);
    this.#updateTextQP(rawText);

    if (extraQPs) {
      for (const [k, v] of Object.entries(extraQPs)) {
        this.#qps.set(k, v);
      }
    }

    this.#pushUpdate();
  };

  /**
   * Force the format - handy when supporting
   * old legacy URLs that are out in the wild.
   * Today, both format and text are required whenever
   * talking about what should be rendered / placed in the editor.
   */
  forceFormat = (format: FormatQP) => {
    this.#updateFormatQP(format);
    this.#pushUpdate();
  };

  queue = (rawText: string) => {
    this.#updateTextQP(rawText);
    this.#pushUpdate();
  };

  flush = async () => {
    await Promise.resolve();
    this.#setURL();
  };

  #qps = new URLSearchParams();

  /**
   * Files that the URL does not have yet. Undefined when they did not change.
   */
  #pendingFiles: Record<string, string> | undefined;
  #tokens: unknown[] = [];

  #cleanup = () => {
    this.#qps = new URLSearchParams();
    this.#pendingFiles = undefined;
    this.#tokens.forEach((token) => {
      queueWaiter.endAsync(token);
    });
  };

  /**
   * The raw text.
   * For efficiency, we don't compress it until we are about to write to the URL
   */
  #updateTextQP = (rawText: string | undefined) => {
    this.#tokens.push(queueWaiter.beginAsync());
    this.#qps ||= new URLSearchParams();

    if (!rawText) {
      this.#qps.delete('rawText');

      return;
    }

    this.#qps.set('rawText', rawText);
    this.#qps.delete('t');
    this.#qps.delete('c');
  };

  #updateFormatQP = (format: string) => {
    this.#tokens.push(queueWaiter.beginAsync());
    this.#qps ||= new URLSearchParams();

    if (format) {
      this.#qps.set('format', formatQPFrom(format));
    }
  };

  #pushUpdate = () => {
    const rawText = this.#qps.get('rawText');
    const formatQP = formatFrom(this.#qps.get('format') ?? this.format);

    /**
     * The document and its files are stored together,
     * so that a stored document never has the files of another one.
     */
    const text = rawText ?? (this.#pendingFiles ? this.#text : undefined);

    if (text) {
      setStoredDocument(formatQP, text);
      setStoredFiles(formatQP, this.files);
    }

    this.#pushUpdateToURL();
  };

  #pushUpdateToURL = makeDebounced(() => {
    if (isDestroyed(this) || isDestroying(this)) {
      this.#cleanup();

      return;
    }

    this.#setURL();
  });

  #setURL = () => {
    this.#pushUpdateToURL.clear();

    const current = this.#currentURL();
    let { pathname: base, searchParams: activeQPs } = new URL(current);

    if (base === '/' || base.startsWith('/docs')) {
      base = '/edit/';
    }

    /**
     * At some point this added qps
     * we don't want them though, so we'll strip them
     */

    const rawText = this.#qps.get('rawText');
    const files = this.#pendingFiles;
    let encoded = '';

    if (rawText) {
      encoded = compressToEncodedURIComponent(rawText);
      this.#qps.delete('rawText');
    }

    this.#pendingFiles = undefined;

    const qps = new URLSearchParams(this.#qps);

    if (encoded) {
      qps.set('c', encoded);
    }

    if (files) {
      const encodedFiles = encodeFiles(files);

      activeQPs.delete('f');

      if (encodedFiles) qps.set('f', encodedFiles);
    }

    if (qps.size === 0 && !files) {
      this.#cleanup();
      console.debug(`No query params, not redirecting`);

      return;
    }

    if (!qps.has('format')) {
      qps.set('format', this.format);
    }

    if (!qps.has('c') && this.#text) {
      const encoded = compressToEncodedURIComponent(this.#text);

      qps.set('c', encoded);
    }

    // If either of these throw, we have something to debug.
    // Correct path execution should not result in these throwing
    assert(`Cannot update URL without required QP:format`, qps.get('format'));
    assert(`Cannot update URL without required QP:c (compressed text)`, qps.get('c'));

    /**
     * We convert to an object here because URLSearchParams returns `null`
     * when a param is missing, and we want to compare undefined when a value is missing
     */
    const q = Object.fromEntries(qps);

    if (
      q.c === this.#currentQPs.c &&
      q.t === this.#currentQPs.t &&
      (!files || q.f === this.#currentQPs.f) &&
      q.format === this.#currentQPs.format &&
      q.shadowdom === this.#currentQPs.shadowdom
    ) {
      this.#cleanup();
      console.debug(`All query params that affect the render output are the same`);

      return;
    }

    // These are all required to be in `qps`
    activeQPs.delete('c');
    activeQPs.delete('t');
    activeQPs.delete('format');

    const nextQPs = mergeQPs(activeQPs, qps);

    const next = `${base}?${nextQPs}`;

    this.router.replaceWith(next);
    if (rawText) this.#text = rawText;

    this.#cleanup();
  };
}

function getKey(formatQP: FormatQP) {
  return `${formatQP}-doc`;
}

export function setStoredDocument(formatQP: FormatQP, text: string) {
  localStorage.setItem('active-format', formatQP);
  localStorage.setItem(getKey(formatQP), text);
}

export function getStoredDocumentForFormat(formatQP: FormatQP) {
  const key = getKey(formatQP);

  return localStorage.getItem(key);
}

/**
 * The files next to the stored document of a format, as path → text.
 */
export function getStoredFilesForFormat(formatQP: FormatQP): Record<string, string> {
  return parseFiles(localStorage.getItem(filesKey(formatQP)));
}

function setStoredFiles(formatQP: FormatQP, files: Record<string, string>) {
  localStorage.setItem(filesKey(formatQP), JSON.stringify(files));
}

function filesKey(formatQP: FormatQP) {
  return `${formatQP}-files`;
}

/**
 * We store the document per format, as well as which format
 * was last active.
 *
 * This enables us to have different documents load while changing formats
 * without fear of losing what we were working on.
 *
 * Default starting doc is
 * user-configurable.
 * (whatever they did last)
 *
 */
export function getStoredDocument() {
  const active = localStorage.getItem('active-format');

  if (active) {
    // Earlier versions stored the storage key instead of the format.
    const format = active.replace(/-doc$/, '');
    const doc = localStorage.getItem(getKey(format as FormatQP));

    if (doc) {
      return { format, doc, files: getStoredFilesForFormat(format as FormatQP) };
    }
  }

  // fallback to the prior implemenntation so we don't break
  // existing users.
  const format = localStorage.getItem('format');
  const doc = localStorage.getItem('document');

  return { format, doc, files: {} };
}

/**
 * Don't invoke a function if we try to invoke again within
 * the timeout.
 */
function makeDebounced(fu: () => void) {
  let timeout: number;

  function runner() {
    clearTimeout(timeout);
    timeout = setTimeout(() => {
      fu();
    }, DEBOUNCE_MS);
  }

  runner.clear = () => clearTimeout(timeout);

  return runner;
}

function mergeQPs(...qps: URLSearchParams[]) {
  const result = Object.assign({}, ...qps.map((qp) => Object.fromEntries(qp)));

  return new URLSearchParams(result);
}
