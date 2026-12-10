import { concat } from '@ember/helper';
import { htmlSafe } from '@ember/template';

import AccountTree from '@material-symbols/svg-600/outlined/account_tree.svg';
import CropSquare from '@material-symbols/svg-600/outlined/crop_square.svg';
import FolderOpen from '@material-symbols/svg-600/outlined/folder_open.svg';
import OpenInNew from '@material-symbols/svg-600/outlined/open_in_new.svg';
import RadioButtonChecked from '@material-symbols/svg-600/outlined/radio_button_checked.svg';
import RadioButtonUnchecked from '@material-symbols/svg-600/outlined/radio_button_unchecked.svg';
import Remove from '@material-symbols/svg-600/outlined/remove.svg';
import Rotate90DegreesCw from '@material-symbols/svg-600/outlined/rotate_90_degrees_cw.svg';
import ViewColumn from '@material-symbols/svg-600/outlined/view_column.svg';
import { service } from 'ember-primitives/helpers/service';
import { inIframe } from 'ember-primitives/iframe';
import { castToBoolean, qp, withQP } from 'ember-primitives/qp';

import { Icon } from '#components/icon.gts';

import { AutoRender } from './auto-render.gts';
import { Button } from './button.gts';
import currentURL from './current-url.ts';
import { FormatDocument } from './format-document.gts';

import type { TOC } from '@ember/component/template-only';

const or = (a: boolean, b: boolean) => a || b;

function getShadowValue(qpValue: string | undefined) {
  if (qpValue === undefined) return true;

  return castToBoolean(qpValue);
}

export const Controls: TOC<{
  Args: {
    needsControls: boolean;
    splitHorizontally: boolean;
    isMinimized: boolean;
    isMaximized: boolean;
    send: (eventName: string) => void;
  };
}> = <template>
  {{#if @needsControls}}
    {{#let (service "editor") as |editor|}}
      <div
        data-is-minimized="{{@isMinimized}}"
        data-controls={{if @splitHorizontally "row" "column"}}
        style={{htmlSafe (concat "right: " editor.scrollbarWidth "px;")}}
        class="right-0 top-0 absolute z-[1]
          {{if @splitHorizontally 'flex flex-row-reverse' 'grid'}}
          {{if @isMinimized 'bg-ember-black h-full content-start'}}
          "
      >
        <Button
          title={{if @isMaximized "Back to split view" "Maximize Editor"}}
          {{on "click" (fn @send "MAXIMIZE")}}
        >
          {{#if @isMaximized}}
            <Icon @svg={{ViewColumn}} />
          {{else}}
            <Icon @svg={{CropSquare}} />
          {{/if}}
        </Button>
        <Button
          title={{if @isMinimized "Back to split view" "Minimize Editor"}}
          {{on "click" (fn @send "MINIMIZE")}}
        >
          {{#if @isMinimized}}
            <Icon @svg={{ViewColumn}} />
          {{else}}
            <Icon @svg={{Remove}} />
          {{/if}}
        </Button>
        <Button
          title={{if editor.filesOpen "Hide files" "Show files"}}
          aria-pressed={{if editor.filesOpen "true" "false"}}
          data-test-files-toggle
          {{on "click" editor.toggleFiles}}
        >
          <Icon @svg={{if editor.filesOpen FolderOpen AccountTree}} />
        </Button>
        <FormatDocument />
        <AutoRender />
        <Button
          title="Rotate Editor/Output orientation"
          disabled={{or @isMaximized @isMinimized}}
          {{on "click" (fn @send "ROTATE")}}
        >
          <Icon @svg={{Rotate90DegreesCw}} />
        </Button>
        {{! The frame has no shadowdom query param. }}
        {{#unless editor.rendersInFrame}}
          {{#let (getShadowValue (qp "shadowdom")) as |shadow|}}
            <a
              title="Toggle Shadow DOM wrapper (currently: {{if shadow 'on' 'off'}})"
              href={{withQP "shadowdom" (if shadow "off" "on")}}
              class="px-2 py-1.5 text-xl leading-none text-white flex items-center justify-center select-none ring-inset hover:bg-[#9b2918] focus:ring-4 focus:outline-none disabled:opacity-30"
            >
              {{#if shadow}}
                <Icon @svg={{RadioButtonChecked}} />
              {{else}}
                <Icon @svg={{RadioButtonUnchecked}} />
              {{/if}}
            </a>
          {{/let}}
        {{/unless}}

        {{#if (inIframe)}}
          <a
            title="Edit in a new tab"
            href={{(currentURL)}}
            rel="noreferrer noopener"
            target="_blank"
            class="px-2 py-1.5 text-xl leading-none text-white flex items-center justify-center select-none ring-inset hover:bg-[#9b2918] focus:ring-4 focus:outline-none disabled:opacity-30"
          >
            <Icon @svg={{OpenInNew}} />
          </a>
        {{/if}}
      </div>
    {{/let}}
  {{/if}}
</template>;
