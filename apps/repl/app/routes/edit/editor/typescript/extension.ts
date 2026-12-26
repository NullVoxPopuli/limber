import { linter } from '@codemirror/lint';
import { EditorState } from '@codemirror/state';
import { hoverTooltip } from '@codemirror/view';

import { checkerFor, isReady } from './client.ts';

import type { ProjectFiles } from './worker.ts';
import type { CompletionContext, CompletionResult } from '@codemirror/autocomplete';
import type { Diagnostic } from '@codemirror/lint';
import type { Extension } from '@codemirror/state';
import type { EditorView, Tooltip } from '@codemirror/view';
import type { Versions } from '#app/utils/dependencies.ts';

export interface ActiveFile {
  /** The file in the editor */
  path: string;
  /** The other files of the project */
  files: ProjectFiles;
  versions: Versions;
}

interface Options {
  /**
   * Undefined when the file in the editor has no type checking.
   */
  activeFile: () => ActiveFile | undefined;
  onError: (error: unknown) => void;
}

/**
 * Type errors, types on hover, and completions.
 *
 * Nothing loads until a file with type checking is in the editor.
 */
export function typeScript({ activeFile, onError }: Options): Extension {
  async function ask(state: EditorState) {
    const active = activeFile();

    if (!active) return;

    const { path, files, versions } = active;
    const project = { ...files, [path]: state.doc.toString() };

    return { path, project, checker: await checkerFor(project, versions) };
  }

  async function lint(view: EditorView): Promise<Diagnostic[]> {
    try {
      const request = await ask(view.state);

      if (!request) return [];

      const found = await request.checker.diagnostics(request.project, request.path);

      return found.map((diagnostic) => ({ ...diagnostic, source: 'typescript' }));
    } catch (error) {
      onError(error);

      return [];
    }
  }

  async function hover(view: EditorView, position: number): Promise<Tooltip | null> {
    if (!activeFile()) return null;
    if (!isReady()) return tooltip({ pos: position }, 'Loading TypeScript…');

    const request = await ask(view.state);
    const info = await request?.checker.hover(request.project, request.path, position);

    if (!info) return null;

    return tooltip({ pos: info.from, end: info.to }, info.signature, info.documentation);
  }

  async function complete(context: CompletionContext): Promise<CompletionResult | null> {
    const word = context.matchBefore(/[\w$]*/);
    const before = context.state.sliceDoc(Math.max(0, context.pos - 1), context.pos);

    if (!context.explicit && !word?.text && !/[.@]/.test(before)) return null;
    if (!activeFile() || !isReady()) return null;

    const request = await ask(context.state);

    if (!request || context.aborted) return null;

    const options = await request.checker.completions(request.project, request.path, context.pos);

    if (options.length === 0) return null;

    return { from: word?.from ?? context.pos, options, validFor: /^[\w$]*$/ };
  }

  return [
    linter(lint, {
      delay: 400,
      // A change of format keeps the text.
      needsRefresh: (update) => update.transactions.some((transaction) => transaction.reconfigured),
    }),
    hoverTooltip(hover),
    EditorState.languageData.of(() => [{ autocomplete: complete }]),
  ];
}

function tooltip(range: { pos: number; end?: number }, signature: string, text = ''): Tooltip {
  return {
    ...range,
    above: true,
    create() {
      const dom = document.createElement('div');
      const code = document.createElement('code');

      dom.className = 'cm-typescript-hover';
      code.textContent = signature;
      dom.append(code);

      if (text) {
        const documentation = document.createElement('p');

        documentation.textContent = text;
        dom.append(documentation);
      }

      return { dom };
    },
  };
}
