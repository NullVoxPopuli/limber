import './link.css';

import type { TOC } from '@ember/component/template-only';

export const Link: TOC<{
  Element: HTMLAnchorElement | HTMLSpanElement;
  Args: {
    /**
     * Link / Anchor tags can't really be disabled,
     * so we need a another way to communicate that the link is inactive.
     *
     * When `@isDisabled` is true, the anchor will be swapped out with a span
     * but with the same styling (except for communicating that the element is disabled).
     */
    isDisabled?: boolean;
  };
  Blocks: { default: [] };
}> = <template>
  {{#if @isDisabled}}

    <span class="limber__link" data-disabled ...attributes tabindex="0">
      {{yield}}
    </span>

  {{else}}

    {{! href attribute should be passed in to Link }}
    {{! The lints maybe need a runtime integration. }}
    {{! eslint-disable-next-line ember/template-link-href-attributes }}
    <a class="limber__link" ...attributes>
      {{yield}}
    </a>

  {{/if}}
</template>;
