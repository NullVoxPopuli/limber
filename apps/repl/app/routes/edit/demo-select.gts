import Component from '@glimmer/component';
import { action } from '@ember/object';
import { service } from '@ember/service';
import { waitFor } from '@ember/test-waiters';

import { Menu } from 'nvp.ui/menu';

import { infoFor } from '#app/languages.gts';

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
      <m.Trigger data-test-demo-select>
        <span class="md:inline-block hidden">Select demo</span>
        <span class="md:hidden inline-block">Demo</span>
      </m.Trigger>

      <m.Content as |Items|>
        {{#each ALL as |demo|}}
          <Items.Item @onSelect={{fn this.select demo}} data-test-demo>
            {{#let (infoFor demo.format) as |info|}}
              <info.icon />
            {{/let}}
            <span>{{demo.label}}</span>
          </Items.Item>
        {{/each}}
      </m.Content>
    </Menu>
  </template>
}

export default DemoSelect;
