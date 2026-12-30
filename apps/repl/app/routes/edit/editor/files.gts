import './files.css';

import Component from '@glimmer/component';
import { service } from '@ember/service';

import { FileTree } from 'nvp.ui/file-tree';

import type EditorService from '#app/services/editor.ts';

/**
 * The files of the project. The entry is always first, and cannot be renamed or removed:
 * its name comes from the format, so the compiler knows how to start.
 *
 * The button that shows and hides this list is with the other editor controls.
 */
export class Files extends Component {
  @service accessor editor!: EditorService;

  get files() {
    const entry = { path: this.editor.entryName, pinned: true };

    return Array.of<string | typeof entry>(entry).concat(Object.keys(this.editor.files));
  }

  /**
   * The editor service knows the entry as `undefined`, not by its name.
   */
  get current() {
    return this.editor.activePath ?? this.editor.entryName;
  }

  isEntry = (path: string) => path === this.editor.entryName;

  open = (path: string) => {
    this.editor.openFile(this.isEntry(path) ? undefined : path);
  };

  /**
   * A file whose name is taken is an error, not a replacement.
   */
  importFiles = async (files: File[]) => {
    const problems: string[] = [];

    for (const file of files) {
      const problem = this.editor.addFile(file.name, await file.text());

      if (problem) problems.push(problem);
    }

    return problems.join(' ') || undefined;
  };

  <template>
    <FileTree
      class="limber__files"
      data-test-files
      @files={{this.files}}
      @current={{this.current}}
      @newFileName="component.gjs"
      @onOpen={{this.open}}
      @onAdd={{this.editor.addFile}}
      @onRename={{this.editor.renameFile}}
      @onRemove={{this.editor.removeFile}}
      @onImport={{this.importFiles}}
    >
      <:badge as |path|>
        {{#if (this.isEntry path)}}
          <span class="limber__files__badge">entry</span>
        {{/if}}
      </:badge>
      <:footer>Import with
        <code>./name.ext</code>. Drop files here to add them.</:footer>
    </FileTree>
  </template>
}
