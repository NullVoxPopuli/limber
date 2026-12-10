import type { TOC } from '@ember/component/template-only';

export const buttonClasses = `
  flex items-center justify-center select-none py-1.5 px-2 text-white text-xl leading-none
  hover:bg-[#9b2918]
  focus:ring-4 ring-inset focus:outline-none
  disabled:opacity-30
`;

export const Button: TOC<{
  Element: HTMLButtonElement;
  Blocks: { default: [] };
}> = <template>
  <button type="button" class={{buttonClasses}} ...attributes>
    {{yield}}
  </button>
</template>;
