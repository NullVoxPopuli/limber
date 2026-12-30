import Component from '@glimmer/component';
import { assert } from '@ember/debug';
import { service } from '@ember/service';

import MenuIcon from '@material-symbols/svg-600/outlined/menu.svg';
import { isPageTree } from 'kolay';
import { isNotHidden, lessonPath, titleize } from 'tutorial/utils';

import { Icon } from './icon.gts';

import type RouterService from '@ember/routing/router-service';
import type DocsService from 'tutorial/services/docs';

export class Selection extends Component {
  @service accessor docs!: DocsService;
  @service accessor router!: RouterService;

  get humanSelected() {
    const path = this.docs.currentPath;

    if (!path) return;

    return path.split('/').filter(Boolean).map(titleize).join(' / ');
  }

  handleChange = (event: Event) => {
    assert(
      `Target must be select element`,
      event.target instanceof HTMLSelectElement
    );

    this.router.transitionTo(event.target.value);
  };

  isSelected = (tutorial: Parameters<typeof lessonPath>[0]) => {
    return this.docs.currentPath === lessonPath(tutorial);
  };

  <template>
    <label class="limber__selection">
      <span class="sr-only">Change tutorial</span>
      <span class="limber__selection__label">
        <Icon @svg={{MenuIcon}} />
        <span class="limber__selected">{{this.humanSelected}}</span>
      </span>
      <style>
        .limber__selection {
          position: relative;
          width: 100%;

          select {
            width: 100%;
            height: 100%;
            padding: 0.5rem;
            border: 1px solid #111827;
            border-radius: 0.25rem;
            /* The label shows the text, so that it can have an icon. */
            text-indent: -100000px;
          }
        }
        .limber__selection__label {
          position: absolute;
          display: grid;
          grid-auto-flow: column;
          align-items: center;
          justify-content: start;
          gap: 0.75rem;
          width: 100%;
          height: 100%;
          padding-inline: 1rem;
          pointer-events: none;
        }
        .limber__selected {
          text-wrap: nowrap;
          white-space: nowrap;
          text-overflow: ellipsis;
          overflow: hidden;
        }
      </style>

      <select name="tutorial" {{on "change" this.handleChange}}>
        {{#each this.docs.grouped.pages as |group|}}
          {{#if (isNotHidden group)}}

            <optgroup label={{titleize group.name}}>

              {{#if (isPageTree group)}}
                {{#each group.pages as |tutorial|}}
                  {{#if (isNotHidden tutorial)}}

                    <option
                      value={{lessonPath tutorial}}
                      selected={{this.isSelected tutorial}}
                    >
                      {{titleize tutorial.name}}
                    </option>

                  {{/if}}
                {{/each}}
              {{/if}}

            </optgroup>

          {{/if}}
        {{/each}}
      </select>
    </label>
  </template>
}
