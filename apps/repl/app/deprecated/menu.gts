import { hash } from '@ember/helper';

import { Menu as NvpMenu } from 'nvp.ui/menu';

import type { TOC } from '@ember/component/template-only';
import type { ComponentLike } from '@glint/template';

type Trigger = ComponentLike<{ Element: HTMLButtonElement; Blocks: { default: [] } }>;

type Item = ComponentLike<{
  Element: HTMLButtonElement;
  Args: { onSelect?: (event: Event) => void };
  Blocks: { default: [] };
}>;

/**
 * The menu of nvp.ui, with the blocks of the old limber menu.
 *
 * Old demos import it as `limber/components/menu`,
 * and their code lives in URLs, so the blocks cannot change:
 * - `<:trigger>` yields `Default` and `Button`, both the nvp.ui trigger
 * - `<:options>` yields the menu item
 *
 * Deprecated: the import map warns and points to `nvp.ui/menu`.
 */
const Menu: TOC<{
  Blocks: {
    trigger: [{ Default: Trigger; Button: Trigger }];
    options: [Item];
  };
}> = <template>
  <NvpMenu as |m|>
    {{yield (hash Default=m.Trigger Button=m.Trigger) to="trigger"}}

    <m.Content as |Items|>
      {{yield Items.Item to="options"}}
    </m.Content>
  </NvpMenu>
</template>;

export default Menu;
