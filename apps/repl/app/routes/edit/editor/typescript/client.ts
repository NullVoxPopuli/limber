import { wrap } from 'comlink';
import { installer } from 'repl-sdk/fs';

import { bundledVersion } from '#app/utils/dependencies.ts';

import { importedPackages, READY, TYPE_PACKAGES } from './project.ts';

import type { Checker, ProjectFiles } from './worker.ts';
import type { Versions } from '#app/utils/dependencies.ts';
import type { Remote } from 'comlink';

/**
 * npm serves this with open CORS headers, and the browser may keep it for a year.
 * The wasm build and the `typescript` that talks to it must have the same version.
 */
function wasmPackageUrl() {
  const name = '@typescript/typescript-wasip1-wasm';

  return `https://registry.npmjs.org/${name}/-/typescript-wasip1-wasm-${bundledVersion('typescript-7')}.tgz`;
}

/**
 * Packages already asked for, so a name that npm does not have is asked for once.
 */
const requested = new Map<string, Promise<unknown>>();

function ensure(name: string, version: string) {
  const key = `${name}@${version}`;
  let request = requested.get(key);

  if (!request) {
    request = installer.ensure(name, version);
    requested.set(key, request);
  }

  return request;
}

/**
 * The compiler installs what it imports from npm, but not what the app bundles.
 * The checker needs the declaration files of both.
 */
async function ensureImports(project: ProjectFiles, versions: Versions) {
  const names = new Set(Object.values(project).flatMap(importedPackages));

  await Promise.all(
    Array.from(names, async (name) => {
      const version = versions[name] ?? bundledVersion(name);

      // ember-source has the types of its own `@ember/*` and `@glimmer/*` modules.
      if (!version && /^@(ember|glimmer)\//.test(name)) return;

      try {
        await ensure(name, version ?? 'latest');
      } catch (error) {
        // TypeScript reports the import.
        console.debug(`[typescript] could not install ${name}`, error);
      }
    })
  );
}

let checker: Promise<Remote<Checker>> | undefined;
let ready = false;

function workerReady(worker: Worker) {
  return new Promise<void>((resolve, reject) => {
    worker.addEventListener('message', (event) => event.data === READY && resolve());
    worker.addEventListener('error', (event) => {
      reject(new Error(`The TypeScript worker failed: ${event.message ?? 'it did not load'}`));
    });
  });
}

async function startChecker(): Promise<Remote<Checker>> {
  const worker = new Worker(new URL('./worker.ts', import.meta.url), {
    name: 'TypeScript',
    type: 'module',
  });
  const remote = wrap<Checker>(worker);

  try {
    await Promise.all([
      workerReady(worker).then(() => remote.load(wasmPackageUrl())),
      ...TYPE_PACKAGES.map((name) => ensure(name, bundledVersion(name) ?? 'latest')),
    ]);
    await remote.openProject();
  } catch (error) {
    worker.terminate();
    throw error;
  }

  ready = true;

  return remote;
}

export function isReady() {
  return ready;
}

/**
 * One checker per page. The first call downloads TypeScript.
 */
export async function checkerFor(
  project: ProjectFiles,
  versions: Versions
): Promise<Remote<Checker>> {
  if (!checker) {
    checker = startChecker();
    checker.catch(() => {
      // The next call tries again.
      checker = undefined;
      requested.clear();
    });
  }

  const [remote] = await Promise.all([checker, ensureImports(project, versions)]);

  return remote;
}
