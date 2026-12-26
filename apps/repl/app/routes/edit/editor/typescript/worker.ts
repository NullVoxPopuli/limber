/**
 * TypeScript 7 and Glint, for the editor.
 *
 * TypeScript is the official wasm build. It runs in this worker through its API.
 * That build cannot run content mappers, which is how TypeScript 7 supports gts elsewhere,
 * so this worker runs `ember-content-mapper` first and TypeScript only sees its output.
 */
import { GlintEnvironment } from '@glint/ember-tsc/config/environment';
import { expose } from 'comlink';
import { transform } from 'ember-content-mapper/src/requests/transform.js';
import { projects } from 'ember-content-mapper/src/util/projects.js';
import { buildReferencePrefix } from 'ember-content-mapper/src/util/references.js';
import { Storage } from 'repl-sdk/fs/storage';
import { untarBytes } from 'repl-sdk/fs/tar';
import { API, CompletionItemKind, DiagnosticCategory } from 'typescript-7/async';
import { instantiateWasm, WasmTransport } from 'typescript-7/wasm';

import { Files, LIB_DIRECTORY } from './files.ts';
import { diagnosticsOf, Feature, toGenerated, toOriginal } from './mappings.ts';
import { setEmberSourceVersion } from './node-module.ts';
import { READY, TSCONFIG } from './project.ts';

import type { FileDiagnostic, Range, Transformed } from './mappings.ts';
import type { Diagnostic, Snapshot } from 'typescript-7/async';

/**
 * Path in the project → text
 */
export type ProjectFiles = Record<string, string>;

export interface Hover extends Range {
  signature: string;
  documentation: string;
}

export interface Completion {
  label: string;
  type: string;
  sortText?: string;
}

const TSCONFIG_PATH = '/tsconfig.json';
const DECLARATION = /\.d\.([^/]+\.)?[cm]?ts$|\.json$/;
const SCRIPT = /\.[cm]?[jt]sx?$/;
const PLACEHOLDER = '__completion__';
const PROJECT_HANDLE = 1;

const decoder = new TextDecoder();
const storage = new Storage();
const files = new Files();

/** Package name → the version in `files` */
const packages = new Map<string, string>();

/** Path in the project → its text, and the TypeScript for it */
const sources = new Map<string, { source: string; transformed: Transformed }>();

let api: API | undefined;
let snapshot: Snapshot | undefined;
let created: string[] = [];
let changed: string[] = [];
let deleted: string[] = [];

/**
 * One request at a time, because each one can replace the snapshot.
 */
let queue: Promise<unknown> = Promise.resolve();

function enqueue<Result>(task: () => Promise<Result>): Promise<Result> {
  const result = queue.then(task);

  queue = result.catch(() => {});

  return result;
}

/**
 * Glint's output for `button.gts` is at `button.gts.ts`.
 * TypeScript looks there for an import of `./button.gts`.
 */
function generatedPath(path: string) {
  if (path.endsWith('.gts')) return `/src/${path}.ts`;
  if (path.endsWith('.gjs')) return `/src/${path}.js`;

  return `/src/${path}`;
}

function toTypeScript(path: string, source: string): Transformed {
  if (!/\.g[jt]s$/.test(path)) return { text: source };

  return transform({
    projectHandle: PROJECT_HANDLE,
    fileName: `/src/${path}`,
    content: source,
  }) as Transformed;
}

function writeSource(path: string, source: string) {
  const known = sources.get(path);

  if (known?.source === source) return;

  const transformed = toTypeScript(path, source);
  const generated = generatedPath(path);

  sources.set(path, { source, transformed });
  files.write(generated, transformed.text);
  (known ? changed : created).push(generated);
}

/**
 * Copies the declaration files of the linked packages out of storage.
 * An import can add a package at any time, so this runs before each check.
 */
async function readPackages() {
  const links = await storage.links();

  await Promise.all(
    Object.entries(links).map(async ([name, version]) => {
      if (packages.get(name) === version) return;

      packages.set(name, version);

      const paths = await storage.list(`/node_modules/${name}`);

      await Promise.all(
        paths.map(async (path) => {
          if (DECLARATION.test(path)) {
            files.write(path, (await storage.read(path)) ?? '');
            created.push(path);
          } else if (SCRIPT.test(path)) {
            /**
             * Only that the file exists matters. It is the difference between
             * a package with no types and a package that is not there.
             */
            files.write(path, '');
            created.push(path);
          }
        })
      );
    })
  );
}

async function sync(project: ProjectFiles): Promise<Snapshot> {
  await readPackages();

  for (const path of Array.from(sources.keys())) {
    if (path in project) continue;

    sources.delete(path);
    files.delete(generatedPath(path));
    deleted.push(generatedPath(path));
  }

  for (const [path, source] of Object.entries(project)) writeSource(path, source);

  return refresh();
}

async function refresh(): Promise<Snapshot> {
  if (!api) throw new Error('TypeScript is not loaded');
  if (snapshot && created.length + changed.length + deleted.length === 0) return snapshot;

  const previous = snapshot ?? (await api.createSnapshot());

  /**
   * Without `openProjects`, the project keeps the program from before the change.
   */
  const next = await previous.update({
    openProjects: [TSCONFIG_PATH],
    fileNotifications: { created, changed, deleted },
  });

  created = [];
  changed = [];
  deleted = [];
  snapshot = next;
  await previous.dispose();

  return next;
}

function projectOf(current: Snapshot) {
  const project = current.getConfiguredProject(TSCONFIG_PATH);

  if (!project) throw new Error('TypeScript did not load the project');

  return project;
}

function messageOf(diagnostic: Diagnostic, indent = ''): string {
  const chain = (diagnostic.messageChain ?? []).map((next) => messageOf(next, `${indent}  `));

  return [`${indent}${diagnostic.text}`, ...chain].join('\n');
}

const SEVERITIES: Record<number, FileDiagnostic['severity']> = {
  [DiagnosticCategory.Error]: 'error',
  [DiagnosticCategory.Warning]: 'warning',
};

/**
 * Downloads and starts TypeScript.
 */
async function load(wasmPackageUrl: string) {
  const response = await fetch(wasmPackageUrl);

  if (!response.ok) throw new Error(`Could not load TypeScript: ${response.status}`);

  const contents = await untarBytes(await response.arrayBuffer());
  const wasm = contents.get('lib/tsc.wasm');

  if (!wasm) throw new Error(`${wasmPackageUrl} has no TypeScript in it`);

  for (const [path, bytes] of contents) {
    if (!/^lib\/lib\..*d\.ts$/.test(path)) continue;

    files.write(`${LIB_DIRECTORY}/${path.slice('lib/'.length)}`, decoder.decode(bytes));
  }

  const instance = await instantiateWasm(await WebAssembly.compile(wasm));

  api = new API({
    transport: new WasmTransport({ instance, cwd: '/', useCaseSensitiveFileNames: true }),
    fs: files.callbacks,
  });
}

/**
 * Sets up Glint. The type packages must be in storage.
 */
async function openProject() {
  const emberSource = await storage.linkOf('ember-source');

  setEmberSourceVersion(emberSource);
  projects.set(PROJECT_HANDLE, {
    params: { projectHandle: PROJECT_HANDLE },
    environment: GlintEnvironment.load({}),
    referencePrefix: buildReferencePrefix(emberSource),
  });

  files.write(TSCONFIG_PATH, JSON.stringify(TSCONFIG));
}

async function diagnostics(project: ProjectFiles, path: string): Promise<FileDiagnostic[]> {
  const { program } = projectOf(await sync(project));
  const file = generatedPath(path);
  const transformed = sources.get(path)?.transformed;

  if (!transformed) return [];

  const syntactic = await program.getSyntacticDiagnostics(file);
  const reported = syntactic.length > 0 ? syntactic : await program.getSemanticDiagnostics(file);

  return diagnosticsOf(
    transformed,
    reported.map((diagnostic) => ({
      pos: diagnostic.pos,
      end: diagnostic.end,
      message: `${messageOf(diagnostic)} (${diagnostic.code})`,
      severity: SEVERITIES[diagnostic.category] ?? 'info',
    }))
  );
}

async function hover(
  project: ProjectFiles,
  path: string,
  position: number
): Promise<Hover | undefined> {
  const { checker } = projectOf(await sync(project));
  const transformed = sources.get(path)?.transformed;
  const at = transformed && toGenerated(transformed, position, Feature.Hover);

  if (!transformed || at === undefined) return;

  const file = generatedPath(path);
  const symbol = await checker.getSymbolAtPosition(file, at);

  if (!symbol) return;

  const word = wordAt(transformed.text, at);
  const range = toOriginal(transformed, word.from, word.to);
  const type = await checker.getTypeAtPosition(file, at);

  if (!type || !range) return;

  return {
    ...range,
    signature: `${symbol.name}: ${await checker.typeToString(type)}`,
    documentation: await checker.getDocumentationCommentOfSymbol(symbol),
  };
}

function wordAt(text: string, position: number): Range {
  let from = position;
  let to = position;

  while (from > 0 && /[\w$]/.test(text.charAt(from - 1))) from--;
  while (to < text.length && /[\w$]/.test(text.charAt(to))) to++;

  return { from, to };
}

/**
 * `{{this.}}` and `{{@}}` are not valid templates, so Glint has no TypeScript for them.
 * A name at the cursor makes them valid, and TypeScript completes in front of it.
 */
async function completions(
  project: ProjectFiles,
  path: string,
  position: number
): Promise<Completion[]> {
  const source = project[path] ?? '';
  const isIncomplete = /[.@]$/.test(source.slice(0, position));
  const text = isIncomplete
    ? source.slice(0, position) + PLACEHOLDER + source.slice(position)
    : source;

  const { languageService } = projectOf(await sync({ ...project, [path]: text }));
  const transformed = sources.get(path)?.transformed;
  const at = transformed && toGenerated(transformed, position, Feature.Completion);

  if (at === undefined) return [];

  const info = await languageService.getCompletionsAtPosition(generatedPath(path), at);

  return (info?.entries ?? [])
    .filter((entry) => !entry.name.startsWith('__glint') && entry.name !== PLACEHOLDER)
    .map((entry) => ({
      label: entry.name,
      type: COMPLETION_TYPES[entry.kind ?? 0] ?? 'variable',
      sortText: entry.sortText,
    }));
}

/**
 * The names that CodeMirror has icons for.
 */
const COMPLETION_TYPES: Record<number, string> = {
  [CompletionItemKind.Class]: 'class',
  [CompletionItemKind.Constant]: 'constant',
  [CompletionItemKind.Enum]: 'enum',
  [CompletionItemKind.Field]: 'property',
  [CompletionItemKind.Function]: 'function',
  [CompletionItemKind.Interface]: 'interface',
  [CompletionItemKind.Keyword]: 'keyword',
  [CompletionItemKind.Method]: 'method',
  [CompletionItemKind.Module]: 'namespace',
  [CompletionItemKind.Property]: 'property',
};

const checker = {
  load,
  openProject,
  diagnostics: (project: ProjectFiles, path: string) => enqueue(() => diagnostics(project, path)),
  hover: (project: ProjectFiles, path: string, position: number) =>
    enqueue(() => hover(project, path, position)),
  completions: (project: ProjectFiles, path: string, position: number) =>
    enqueue(() => completions(project, path, position)),
};

export type Checker = typeof checker;

expose(checker);

/**
 * The imports of this file load wasm, and a message that arrives before they finish is lost.
 */
postMessage(READY);
