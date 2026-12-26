/**
 * What the type checker reads: the packages, the tsconfig, and which files it checks.
 */

/**
 * The packages that every gts document needs.
 * The checker reads the declaration files, from the same npm storage that imports use.
 */
export const TYPE_PACKAGES = [
  'ember-source',
  '@glimmer/component',
  '@glint/template',
  '@glint/ember-tsc',
  '@ember/app-tsconfig',
];

/**
 * The tsconfig.json of an app from `ember.nvp`, with three differences:
 *
 * - `types` leaves out `vite/client` and `@embroider/core/virtual`,
 *   because the REPL has no Vite and no Embroider
 * - `include` names the directory of the document
 * - no `contentMappers`, because the wasm build cannot run them. See worker.ts
 *
 * https://github.com/NullVoxPopuli/ember.nvp/blob/main/src/bases/minimal-app/files/tsconfig.json
 */
export const TSCONFIG = {
  extends: '@ember/app-tsconfig',
  include: ['src/**/*'],
  exclude: ['dist', 'node_modules'],
  compilerOptions: {
    allowJs: true,
    lib: ['esnext', 'dom', 'dom.iterable'],
    types: ['ember-source/types', '@glint/ember-tsc/types'],
  },
};

/**
 * The first message of the worker.
 */
export const READY = 'ready';

const CHECKED = /\.(gts|ts|mts)$/;
const SPECIFIER = /(?:\bfrom|\bimport)\s*\(?\s*(['"])([^'"\n]+)\1/g;

export function isChecked(path: string): boolean {
  return CHECKED.test(path);
}

/**
 * The npm packages that a file imports.
 */
export function importedPackages(text: string): string[] {
  const names = new Set<string>();

  for (const [, , specifier] of text.matchAll(SPECIFIER)) {
    // Relative paths, subpath imports, and URLs
    if (!specifier || /^[./#]|:/.test(specifier)) continue;

    const segments = specifier.split('/');
    const name = segments.slice(0, specifier.startsWith('@') ? 2 : 1).join('/');

    if (name.startsWith('@') && segments.length < 2) continue;

    names.add(name);
  }

  return Array.from(names);
}
