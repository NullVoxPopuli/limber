import 'nvp.ui/variables.css';
import 'nvp.ui/focus.css';
import './status-bar.css';

import { modifier } from 'ember-modifier';

import { DismissButton } from './dismiss-button.gts';

import type { TOC } from '@ember/component/template-only';

export interface Signature {
  /**
   * The bar. Place it where the status belongs,
   * for example at the bottom of a panel.
   */
  Element: HTMLDivElement;
  Args: {
    /**
     * What kind of message the bar shows. Default: `"info"`.
     *
     * Screen readers read an `"error"` at once (`role="alert"`).
     * They read the other kinds when the user is idle (`role="status"`).
     *
     * A `"progress"` bar shows a spinner.
     */
    variant?: 'info' | 'progress' | 'success' | 'error';

    /**
     * Called when the user clicks the dismiss button.
     * Without `@onDismiss`, the bar has no dismiss button.
     *
     * The bar does not hide itself:
     * the caller removes the message.
     */
    onDismiss?: () => void;

    /**
     * The name of the dismiss button for screen readers.
     * Default: `"Dismiss"`.
     */
    dismissLabel?: string;

    /**
     * Fade the bar out this many milliseconds after its content last changed.
     * New content shows the bar again.
     *
     * An `"error"` does not fade.
     * Without `@fadeAfter`, the bar does not fade.
     */
    fadeAfter?: number;
  };
  Blocks: {
    /**
     * The message.
     */
    default: [];
  };
}

/**
 * The bar fades when nothing changes in it for `delay` milliseconds.
 *
 * The content comes from a block, so the args do not show a change.
 * A MutationObserver sees each change, and starts the delay again.
 */
const fadeWhenIdle = modifier(
  (element: HTMLElement, [delay, variant]: [number | undefined, string | undefined]) => {
    element.removeAttribute('data-faded');

    if (delay === undefined || variant === 'error') return;

    let timer: ReturnType<typeof setTimeout> | undefined;

    const restart = () => {
      clearTimeout(timer);
      element.removeAttribute('data-faded');
      timer = setTimeout(() => element.setAttribute('data-faded', ''), delay);
    };

    const observer = new MutationObserver(restart);

    observer.observe(element, { childList: true, characterData: true, subtree: true });
    restart();

    return () => {
      observer.disconnect();
      clearTimeout(timer);
    };
  }
);

const isError = (variant: Signature['Args']['variant']) => variant === 'error';

/**
 * A bar with one message: information, progress, success or an error.
 *
 * The caller owns the message.
 * The bar shows it, and tells `@onDismiss` when the user dismisses it.
 */
export const StatusBar: TOC<Signature> = <template>
  <div
    class="nvp__status-bar"
    data-variant={{if @variant @variant "info"}}
    {{fadeWhenIdle @fadeAfter @variant}}
    ...attributes
  >
    <span class="nvp__status-bar__icon" aria-hidden="true"></span>

    {{!
      Both live regions stay on the page, and the message moves between them.
      A screen reader reads a change in a live region that was already there,
      but it can miss a live region that comes with its content.
    }}
    <div class="nvp__status-bar__message">
      <div role="status" class="nvp__status-bar__region">
        {{#unless (isError @variant)}}
          {{yield}}
        {{/unless}}
      </div>
      <div role="alert" class="nvp__status-bar__region">
        {{#if (isError @variant)}}
          {{yield}}
        {{/if}}
      </div>
    </div>

    {{#if @onDismiss}}
      <DismissButton
        class="nvp__status-bar__dismiss"
        @label={{if @dismissLabel @dismissLabel "Dismiss"}}
        @onClick={{@onDismiss}}
      />
    {{/if}}
  </div>
</template>;
