import Component from '@glimmer/component';

import { Menu } from 'nvp.ui/menu';

import { copyToClipboard, getSnippetElement } from './copy-utils.ts';

/**
 * This component is injected via the markdown rendering
 */
export default class CopyMenu extends Component {
  copyAsText = (event: Event) => {
    const code = getSnippetElement(event);

    navigator.clipboard.writeText(code.innerText);
  };

  copyAsImage = async (event: Event) => {
    const code = getSnippetElement(event);

    await copyToClipboard(code);
  };

  <template>
    {{! The wrapper places the menu. On the trigger, nvp.ui sets the position. }}
    <div class="right-4 top-3 absolute z-10" data-test-copy-menu>
      <Menu @placement="bottom-end" as |m|>
        <m.Trigger aria-label="Copy">
          📋
        </m.Trigger>

        <m.Content as |Items|>
          <Items.Item @onSelect={{this.copyAsText}}>
            Copy as text
          </Items.Item>
          <Items.Item @onSelect={{this.copyAsImage}}>
            Copy as image
          </Items.Item>
        </m.Content>
      </Menu>
    </div>
  </template>
}
