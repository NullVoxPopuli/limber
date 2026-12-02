import { Button } from 'nvp.ui/button';

import type { TOC } from '@ember/component/template-only';

/**
 * The close button of the StatusBar and the Toast.
 * The icon has no text, so `@label` is the name of the button.
 */
export const DismissButton: TOC<{
  Element: HTMLButtonElement;
  Args: { label: string; onClick: () => void };
}> = <template>
  <Button @variant="bare" @onClick={{@onClick}} aria-label={{@label}} ...attributes>
    <svg
      class="nvp__dismiss-icon"
      viewBox="0 0 16 16"
      width="1em"
      height="1em"
      aria-hidden="true"
    ><path
        d="M4 4l8 8M12 4l-8 8"
        stroke="currentColor"
        stroke-width="1.75"
        stroke-linecap="round"
        fill="none"
      /></svg>
  </Button>
</template>;
