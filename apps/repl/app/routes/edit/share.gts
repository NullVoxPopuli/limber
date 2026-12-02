import './share.css';

import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { service } from '@ember/service';

import FaIcon from '@fortawesome/ember-fontawesome/components/fa-icon';
import { faShareFromSquare } from '@fortawesome/free-solid-svg-icons';
import { Button } from 'nvp.ui/button';

import { KeyCombo } from '#pr-nvp.ui-136/keys.gts';
import { Dialog } from '#pr-nvp.ui-137/dialog.gts';

import { shortenUrl } from 'limber/utils/editor-text';

import { CopiedToast } from './save.gts';

import type { TOC } from '@ember/component/template-only';
import type RouterService from '@ember/routing/router-service';

const isShowing = tracked(false);
const hideToast = () => isShowing.set(false);

export const Share = <template>
  <Dialog as |d|>
    <button
      data-share-button
      type="button"
      aria-label="Share"
      {{on "click" d.open}}
      {{d.focusOnClose}}
    >
      <span class="sm:inline-flex hidden">Share</span>
      <FaIcon @icon={{faShareFromSquare}} />
    </button>

    <d.Dialog @title="Share" @closeLabel="Close the share dialog" class="limber__share">
      <:default>
        {{#if d.isOpen}}
          <ShareForm />

          {{!
            The toaster joins the top layer when it renders.
            It renders after the dialog opens, so the toast shows above the dialog.
          }}
          <CopiedToast @isShowing={{isShowing.value}} @onDismiss={{hideToast}} />
        {{/if}}
      </:default>

      <:footer as |f|>
        <Button @onClick={{f.close}}>Close</Button>
      </:footer>
    </d.Dialog>
  </Dialog>
</template>;

class ShareForm extends Component {
  <template>
    <form class="limber__share__form" {{on "submit" this.handleSubmit}}>
      {{#if this.error}}
        <div class="limber__share__error">{{this.error}}</div>
      {{/if}}
      <div class="limber__share__row">
        <ReadonlyField
          @label="shortened URL"
          @value={{this.shortUrl}}
          @copyable={{Boolean this.shortUrl}}
          placeholder="Click 'Create'"
        />

        {{#unless this.shortUrl}}
          <Button @variant="primary" type="submit">Create</Button>
        {{/unless}}
      </div>
      <Tip>
        <KeyCombo @keys={{Array "Ctrl" "S"}} @mac={{Array "Command" "S"}} />
        will copy a shortened URL to your clipboard.</Tip>
    </form>
  </template>

  @service declare router: RouterService;

  @tracked shortUrl: string | undefined;
  @tracked error: string | undefined;

  toClipboard = async () => {
    let url = location.origin + this.router.currentURL;

    try {
      url = await shortenUrl(url);
      this.shortUrl = url;
    } catch (e) {
      console.error(`Could not shorten the URL`);
      console.error(e);
      throw e;
    }

    await writeToClipboard(url);
  };

  handleSubmit = async (event: SubmitEvent) => {
    event.preventDefault();
    this.error = undefined;

    const href = window.location.href;

    if (!href.includes('glimdown.com')) {
      if (href.includes('localhost')) {
        this.error = "You're on localhost, silly, here is a fake error with fake URL";
        this.shortUrl = 'https://share.glimdown.com/something';
      } else {
        this.error = 'This is only supported on glimdown.com';
      }

      return;
    }

    try {
      await this.toClipboard();
    } catch (e) {
      if (typeof e === 'object' && e !== null) {
        if ('message' in e && typeof e.message === 'string') {
          this.error = e.message;

          return;
        }
      }

      console.error(e);
      this.error = `An unknown error occurred. Details in the console. If you have time, a bug report would be appreciated <3`;
    }
  };
}

/**
 * The toast hides itself after a while, through `hideToast`.
 */
async function writeToClipboard(text: string | undefined) {
  if (!text) return;

  await navigator.clipboard.writeText(text);
  isShowing.set(true);
}

const ReadonlyField: TOC<{
  Element: HTMLInputElement;
  Args: {
    label: string;
    value: string | undefined;
    copyable?: boolean | undefined;
  };
}> = <template>
  <span class="limber__share__field">
    <label for="share-copy">{{@label}}</label>
    <span class="limber__share__field-input">
      <input id="share-copy" value={{@value}} name="share-copy" readonly ...attributes />
      {{#if @copyable}}
        <Button @onClick={{fn writeToClipboard @value}}>Copy</Button>
      {{/if}}
    </span>
  </span>
</template>;

const Tip: TOC<{
  Blocks: {
    default: [];
  };
}> = <template>
  <div class="preem__tip"><span class="preem__tip__bulb">💡</span><p
      class="preem__tip__text"
    >{{yield}}</p></div>
</template>;
