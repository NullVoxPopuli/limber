import Component from '@glimmer/component';
import { action } from '@ember/object';
import { service } from '@ember/service';
import { waitFor } from '@ember/test-waiters';

import ArrowDropDown from '@material-symbols/svg-600/outlined/arrow_drop_down.svg';
import { Menu } from 'nvp.ui/menu';

import { infoFor } from '#app/languages.gts';
import { Icon } from '#components/icon.gts';

import { ALL, type DemoEntry, getFromLabel } from 'limber/snippets';

import type RouterService from '@ember/routing/router-service';
import type EditorService from 'limber/services/editor';

export class DemoSelect extends Component {
  @service declare editor: EditorService;
  @service declare router: RouterService;

  @action
  @waitFor
  async select(demo: DemoEntry) {
    const text = await getFromLabel(demo.label);

    this.editor.updateDemo(text, demo);
  }

  <template>
    <Menu as |m|>
      <m.Trigger data-test-demo-select class="demo-select__trigger">
        <span class="md:inline-block hidden">Select demo</span>
        <span class="md:hidden inline-block">Demo</span>
        <Icon @svg={{ArrowDropDown}} class="demo-select__icon" />
      </m.Trigger>

      <m.Content as |Items|>
        {{#each ALL as |demo|}}
          <Items.Item @onSelect={{fn this.select demo}} data-test-demo>
            <div class="menu-item-with-icon">
              {{#let (infoFor demo.format) as |info|}}
                <info.icon />
              {{/let}}
              <span>{{demo.label}}</span>
            </div>
          </Items.Item>
        {{/each}}
      </m.Content>
    </Menu>
    <style>
      .menu-item-with-icon {
        display: flex;
        gap: 0.75rem;
        align-items: center;
      }
      .demo-select__trigger {
        gap: 0.5rem;
        white-space: nowrap;
      }
      .demo-select__icon {
        transition: 0.25s all;
      }
      [aria-expanded="true"] > .demo-select__icon {
        transform: rotate(180deg);
      }
    </style>
  </template>
}

export default DemoSelect;
