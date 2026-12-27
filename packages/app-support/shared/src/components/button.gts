import './button.css';

import type { TOC } from '@ember/component/template-only';

export const Button: TOC<{
  Element: HTMLButtonElement;
  Args: {
    variant?: 'primary' | 'default' | 'secondary';
  };
  Blocks: { default: [] };
}> = <template>
  <button
    type="button"
    class="limber__button"
    data-variant={{@variant}}
    ...attributes
  >
    {{yield}}
  </button>
</template>;

export const FAB: TOC<{
  Element: HTMLButtonElement;
  Blocks: { default: [] };
}> = <template>
  <button type="button" class="limber__round-button limber__fab" ...attributes>
    {{yield}}
  </button>
</template>;

export const FlatButton: TOC<{
  Element: HTMLButtonElement;
  Blocks: { default: [] };
}> = <template>
  <button type="button" class="limber__round-button" ...attributes>
    {{yield}}
  </button>
</template>;
