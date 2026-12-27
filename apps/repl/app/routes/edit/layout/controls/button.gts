import type { TOC } from '@ember/component/template-only';

export const Button: TOC<{
  Element: HTMLButtonElement;
  Blocks: { default: [] };
}> = <template>
  <button type="button" class="limber__control" ...attributes>
    {{yield}}
  </button>
</template>;
