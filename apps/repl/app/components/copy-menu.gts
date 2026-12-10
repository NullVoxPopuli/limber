import Component from '@glimmer/component';

import ContentCopy from '@material-symbols/svg-600/outlined/content_copy.svg';
import { Menu } from 'nvp.ui/menu';

import { copyToClipboard, getSnippetElement } from './copy-utils.ts';
import { Icon } from './icon.gts';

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
    {{! The menu is in the rendered markdown, and not-prose keeps the prose styles off the menu. }}
    <div class="not-prose right-4 top-3 absolute z-10" data-test-copy-menu>
      <Menu @placement="bottom-end" as |m|>
        <m.Trigger aria-label="Copy">
          <Icon @svg={{ContentCopy}} />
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
