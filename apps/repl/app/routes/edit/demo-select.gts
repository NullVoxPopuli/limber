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
  @service accessor editor!: EditorService;
  @service accessor router!: RouterService;

  @action
  @waitFor
  async select(demo: DemoEntry) {
    const text = await getFromLabel(demo.label);

    this.editor.updateDemo(text, demo);
  }

  <template>
    <Menu as |m|>
      <m.Trigger data-test-demo-select>
        <span class="limber__demo-select__long">Select demo</span>
        <span class="limber__demo-select__short">Demo</span>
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

    <style>
      .limber__demo-select__long {
        display: none;
      }

      @media (min-width: 768px) {
        .limber__demo-select__long {
          display: inline-block;
        }

        .limber__demo-select__short {
          display: none;
        }
      }
    </style>
  </template>
}

export default DemoSelect;
