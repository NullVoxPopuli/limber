import './styles.css';

import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { concat } from '@ember/helper';
import { service } from '@ember/service';
import { htmlSafe } from '@ember/template';

import { Resizable, ResizableHandle as Handle, ResizablePanel as Panel } from 'ember-primitives';
import { Key } from 'nvp.ui/keys';

import { codemirror } from './code-mirror.ts';
import { Files } from './files.gts';
import Loader from './loader.gts';
import { LoadingError } from './loading-error.gts';
import { Placeholder } from './placeholder.gts';

import type EditorService from '#app/services/editor.ts';

export class Editor extends Component {
  @service declare editor: EditorService;

  @tracked isLoading = false;
  @tracked isDone = false;
  @tracked error = null;

  handleStateChange = (state: { isLoading: boolean; isDone: boolean; error: unknown }) => {
    // What could go wrong? ;)
    Object.assign(this, state);
  };

  <template>
    <Resizable
      class="limber__editor-with-files"
      data-files-open={{this.editor.filesOpen}}
      @onLayoutChange={{this.editor.persistFilesSize}}
      style={{htmlSafe (concat "--limber-scrollbar-width: " this.editor.scrollbarWidth "px;")}}
    >
      <Panel class="limber__editor overflow-hidden overflow-y-auto">
        <div class="limber__editor__tab-help">press <Key>esc</Key> to <Key>tab</Key> out</div>
        <div
          class="limber__editor__codemirror"
          {{codemirror defer=true onStateChange=this.handleStateChange}}
        >{{this.editor.text}}</div>
      </Panel>
      {{! The panel stays in the group while closed, so the group keeps its size. }}
      <Handle class="limber__files__handle" aria-label="Resize the file list" />
      <Panel
        class="limber__files-panel"
        @size={{this.editor.filesSize}}
        @minSize={{20}}
        @maxSize={{70}}
      >
        {{#if this.editor.filesOpen}}
          <Files />
        {{/if}}
      </Panel>
    </Resizable>

    {{#unless this.isDone}}
      <div class="limber__editor__pending syntax-dark">

        {{#if this.isLoading}}
          <Loader />
        {{/if}}

        {{#if this.error}}
          <LoadingError @error={{this.error}} />
        {{/if}}

        <Placeholder />
      </div>
    {{/unless}}
  </template>
}
