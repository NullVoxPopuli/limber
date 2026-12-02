import 'nvp.ui/variables.css';
import './keys.css';

import { hash } from '@ember/helper';

import {
  Key as PrimitiveKey,
  KeyCombo as PrimitiveKeyCombo,
} from 'ember-primitives/components/keys';

import type { TOC } from '@ember/component/template-only';
import type { ComponentLike } from '@glint/template';

export interface KeySignature {
  /**
   * The `<kbd>` element.
   */
  Element: HTMLElement;
  Blocks: {
    /**
     * The label of the key, for example `Esc` or `Z`.
     */
    default: [];
  };
}

/**
 * One key, styled as a keycap.
 */
export const Key: TOC<KeySignature> = <template>
  <PrimitiveKey class="nvp__key" ...attributes>{{yield}}</PrimitiveKey>
</template>;

export interface KeyComboSignature {
  /**
   * The `<span>` that holds the keys.
   */
  Element: HTMLElement;
  Args: {
    /**
     * The keys to press together.
     *
     * A string splits on `+`, so `"Ctrl+Shift+Z"` is three keys.
     * An array is used as is, for a combo that has the `+` key in it.
     */
    keys: string[] | string;
    /**
     * The keys to show on a Mac, in the same format as `@keys`.
     *
     * For example `"⌘+Shift+Z"`.
     * Other platforms show `@keys`.
     */
    mac?: string[] | string;
  };
}

/**
 * Keys to press together, with a `+` between each key.
 */
export const KeyCombo: TOC<KeyComboSignature> = <template>
  <PrimitiveKeyCombo class="nvp__key-combo" @keys={{@keys}} @mac={{@mac}} ...attributes />
</template>;

export interface ShortcutSignature {
  /**
   * The `<div>` that holds the `<dt>` and the `<dd>` of one shortcut.
   */
  Element: HTMLDivElement;
  Args: {
    /**
     * The keys of the shortcut, as in `KeyCombo`.
     *
     * Not needed when the `<:keys>` block is used.
     */
    keys?: string[] | string;
    /**
     * The keys to show on a Mac, as in `KeyCombo`.
     */
    mac?: string[] | string;
  };
  Blocks: {
    /**
     * What the shortcut does.
     */
    default: [];
    /**
     * Custom content for the keys, in place of `@keys`.
     *
     * Use it for a range or a pair of keys, for example "1 to 9".
     */
    keys: [];
  };
}

export interface ShortcutsSignature {
  /**
   * The `<dl>` element.
   */
  Element: HTMLDListElement;
  Blocks: {
    default: [
      {
        /**
         * One shortcut: the keys in a `<dt>`, and what they do in a `<dd>`.
         */
        Item: ComponentLike<ShortcutSignature>;
      },
    ];
  };
}

const Shortcut: TOC<ShortcutSignature> = <template>
  <div class="nvp__shortcuts__item" ...attributes>
    <dt>
      {{#if (has-block "keys")}}
        {{yield to="keys"}}
      {{else if @keys}}
        <KeyCombo @keys={{@keys}} @mac={{@mac}} />
      {{/if}}
    </dt>
    <dd>{{yield}}</dd>
  </div>
</template>;

/**
 * A list of keyboard shortcuts, as a description list.
 */
export const Shortcuts: TOC<ShortcutsSignature> = <template>
  <dl class="nvp__shortcuts" ...attributes>
    {{yield (hash Item=Shortcut)}}
  </dl>
</template>;
