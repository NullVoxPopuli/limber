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
import { Toolbar } from 'nvp.ui/toolbar';

import { Icon } from '#components/icon.gts';

import { AutoRender } from './auto-render.gts';
import { Button, buttonClasses } from './button.gts';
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
      {{! Each control keeps one label in every layout.
          A toggle tells its state with aria-pressed and its icon. }}
      <Toolbar
        aria-label="Editor"
        @orientation={{if @splitHorizontally "horizontal" "vertical"}}
        data-is-minimized="{{@isMinimized}}"
        data-controls={{if @splitHorizontally "row" "column"}}
        style={{htmlSafe (concat "right: " editor.scrollbarWidth "px;")}}
        class="limber__controls right-0 top-0 absolute z-[1]
          {{if @isMinimized 'bg-ember-black h-full content-start'}}
          "
        as |t|
      >
        {{! First, so that it is on the right of the row and stays in place when the labels show. }}
        <t.LabelsToggle class={{buttonClasses}} />
        <Button
          title="Maximize editor"
          aria-pressed={{if @isMaximized "true" "false"}}
          {{on "click" (fn @send "MAXIMIZE")}}
        >
          {{#if @isMaximized}}
            <Icon @svg={{ViewColumn}} />
          {{else}}
            <Icon @svg={{CropSquare}} />
          {{/if}}
          <t.Label>Maximize editor</t.Label>
        </Button>
        <Button
          title="Minimize editor"
          aria-pressed={{if @isMinimized "true" "false"}}
          {{on "click" (fn @send "MINIMIZE")}}
        >
          {{#if @isMinimized}}
            <Icon @svg={{ViewColumn}} />
          {{else}}
            <Icon @svg={{Remove}} />
          {{/if}}
          <t.Label>Minimize editor</t.Label>
        </Button>
        <Button
          title="Show files"
          aria-pressed={{if editor.filesOpen "true" "false"}}
          data-test-files-toggle
          {{on "click" editor.toggleFiles}}
        >
          <Icon @svg={{if editor.filesOpen FolderOpen AccountTree}} />
          <t.Label>Show files</t.Label>
        </Button>
        <FormatDocument />
        <AutoRender />
        <Button
          title="Rotate layout"
          disabled={{or @isMaximized @isMinimized}}
          {{on "click" (fn @send "ROTATE")}}
        >
          <Icon @svg={{Rotate90DegreesCw}} />
          <t.Label>Rotate layout</t.Label>
        </Button>
        {{! The frame has no shadowdom query param. }}
        {{#unless editor.rendersInFrame}}
          {{#let (getShadowValue (qp "shadowdom")) as |shadow|}}
            <a
              title="Shadow DOM wrapper"
              href={{withQP "shadowdom" (if shadow "off" "on")}}
              data-test-shadow-dom
              data-on={{shadow}}
              class={{buttonClasses}}
            >
              {{#if shadow}}
                <Icon @svg={{RadioButtonChecked}} />
              {{else}}
                <Icon @svg={{RadioButtonUnchecked}} />
              {{/if}}
              <t.Label>Shadow DOM wrapper</t.Label>
            </a>
          {{/let}}
        {{/unless}}

        {{#if (inIframe)}}
          <a
            title="Edit in a new tab"
            href={{(currentURL)}}
            rel="noreferrer noopener"
            target="_blank"
            class={{buttonClasses}}
          >
            <Icon @svg={{OpenInNew}} />
            <t.Label>Edit in a new tab</t.Label>
          </a>
        {{/if}}
      </Toolbar>
    {{/let}}
  {{/if}}
</template>;
