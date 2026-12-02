import 'nvp.ui/variables.css';
import 'nvp.ui/focus.css';
import './dialog.css';

import { hash, uniqueId } from '@ember/helper';

import { Modal } from 'ember-primitives/components/dialog';
import { Button } from 'nvp.ui/button';

import { dragDialog } from './drag-dialog.ts';

import type { TOC } from '@ember/component/template-only';
import type { ModifierLike, WithBoundArgs } from '@glint/template';
import type { Signature as ModalSignature } from 'ember-primitives/components/dialog';

type PrimitiveDialog = ModalSignature['Blocks']['default'][0]['Dialog'];

export interface DialogContentSignature {
  /**
   * The native `<dialog>` element.
   *
   * For example, `closedby="any"` lets a click on the backdrop close it.
   */
  Element: HTMLDialogElement;
  Args: {
    /**
     * The text of the heading in the title bar.
     *
     * The heading is the accessible name of the dialog.
     */
    title: string;

    /**
     * Set to `false` to keep the dialog in the center. Default: `true`.
     *
     * When the dialog can move, a pointer drag on the title bar moves it.
     * The dialog stays inside the viewport.
     */
    draggable?: boolean;

    /**
     * Accessible name of the close button. Default: `"Close"`.
     */
    closeLabel?: string;

    /**
     * @internal
     */
    Dialog: PrimitiveDialog;

    /**
     * @internal
     */
    close: () => void;
  };
  Blocks: {
    /**
     * The body of the dialog. It scrolls when it is too tall for the viewport.
     */
    default: [{ close: () => void }];

    /**
     * Actions at the bottom of the dialog, such as a `Button` that closes it.
     *
     * Without this block, the dialog has no footer.
     */
    footer: [{ close: () => void }];
  };
}

export interface Signature {
  Args: {
    /**
     * Opens or closes the dialog when the value changes.
     *
     * The dialog keeps its own state too,
     * so this value does not need to follow every open and close.
     */
    open?: boolean;

    /**
     * Called when the dialog closes, with the `returnValue` of the `<dialog>`.
     *
     * A `<form method="dialog">` sets the `returnValue`
     * to the `value` of the button that submitted it.
     */
    onClose?: (returnValue: string) => void;
  };
  Blocks: {
    default: [
      {
        /**
         * True while the dialog is open.
         */
        isOpen: boolean;

        /**
         * Opens the dialog as a modal.
         */
        open: () => void;

        /**
         * Closes the dialog.
         */
        close: () => void;

        /**
         * Put this modifier on the button that opens the dialog.
         * Focus goes back to that button when the dialog closes.
         */
        focusOnClose: ModifierLike<{ Element: HTMLElement }>;

        /**
         * The styled `<dialog>`, with a title bar, a body and a footer.
         * Render it once.
         */
        Dialog: WithBoundArgs<typeof DialogContent, 'Dialog' | 'close'>;
      },
    ];
  };
}

const notFalse = (value: boolean | undefined) => value !== false;

const CloseIcon: TOC<{ Element: SVGSVGElement }> = <template>
  <svg
    viewBox="0 0 16 16"
    width="16"
    height="16"
    aria-hidden="true"
    fill="none"
    stroke="currentColor"
    stroke-width="2"
    stroke-linecap="round"
    ...attributes
  >
    <path d="M4 4l8 8M12 4l-8 8" />
  </svg>
</template>;

const DialogContent: TOC<DialogContentSignature> = <template>
  {{#let (uniqueId) (notFalse @draggable) as |titleId draggable|}}
    <@Dialog
      class="nvp__dialog"
      aria-labelledby={{titleId}}
      data-draggable={{draggable}}
      ...attributes
    >
      <div class="nvp__dialog__title-bar" {{dragDialog enabled=draggable}}>
        <h2 id={{titleId}} class="nvp__dialog__title">{{@title}}</h2>

        <Button
          @variant="bare"
          @onClick={{@close}}
          class="nvp__dialog__close"
          aria-label={{if @closeLabel @closeLabel "Close"}}
        >
          <CloseIcon />
        </Button>
      </div>

      <div class="nvp__dialog__body">
        {{yield (hash close=@close)}}
      </div>

      {{#if (has-block "footer")}}
        <div class="nvp__dialog__footer">
          {{yield (hash close=@close) to="footer"}}
        </div>
      {{/if}}
    </@Dialog>
  {{/let}}
</template>;

/**
 * A modal `<dialog>` with a title bar, a body and an optional footer.
 * A pointer drag on the title bar moves it.
 *
 * It is a styled `Modal` from ember-primitives,
 * so the block gives the same `isOpen`, `open`, `close` and `focusOnClose`.
 */
export const Dialog: TOC<Signature> = <template>
  <Modal @open={{@open}} @onClose={{@onClose}} as |m|>
    {{yield
      (hash
        isOpen=m.isOpen
        open=m.open
        close=m.close
        focusOnClose=m.focusOnClose
        Dialog=(component DialogContent Dialog=m.Dialog close=m.close)
      )
    }}
  </Modal>
</template>;
