import 'nvp.ui/variables.css';
import './banner.css';

import { modifier } from 'ember-modifier';

import type { TOC } from '@ember/component/template-only';

export interface Signature {
  /**
   * A band across the middle of the window, in front of the page.
   * The page under it still takes the clicks.
   */
  Element: HTMLDivElement;
  Args: {
    /**
     * Shows the message. The banner fades in and out.
     *
     * You own the time: set it back to `false` when the message must go away.
     */
    isShowing: boolean;

    /**
     * The color of the edges. Default: `"info"`.
     */
    variant?: 'info' | 'success';
  };
  Blocks: {
    /**
     * The message. Keep it short: the banner is for a confirmation
     * that the user cannot miss, for example "URL copied to clipboard".
     */
    default: [];
  };
}

/**
 * The banner joins the top layer once, when it renders,
 * so it shows above the rest of the page.
 * Only a dialog or popover that opens after it goes in front of it.
 */
const showPopover = modifier((element: HTMLElement) => {
  element.showPopover();
});

/**
 * The banner stays in the page while it is hidden,
 * so that screen readers know the live region before the message shows.
 */
export const Banner: TOC<Signature> = <template>
  <div
    class="nvp__banner"
    popover="manual"
    role="status"
    data-showing={{@isShowing}}
    data-variant={{if @variant @variant "info"}}
    {{showPopover}}
    ...attributes
  >
    {{yield}}
  </div>
</template>;
