import { serverFS } from 'typescript-7/fs';

import type { FileSystemCallbacks } from 'typescript-7/fs';

/**
 * TypeScript asks for its own `lib` files here.
 */
export const LIB_DIRECTORY = 'bundled:///libs';

/**
 * The files that TypeScript sees.
 *
 * In memory, because its file system calls are synchronous
 * and the storage of the browser is not.
 */
export class Files {
  #files = new Map<string, string>();
  #directories = new Map<string, Set<string>>([['/', new Set()]]);

  read(path: string) {
    return this.#files.get(path);
  }

  write(path: string, text: string) {
    this.#files.set(path, text);

    for (let child = path; ;) {
      const slash = child.lastIndexOf('/');
      const parent = child.slice(0, slash) || '/';

      if (slash < 0 || child === '/') return;

      const siblings = this.#directories.get(parent);

      if (siblings) {
        siblings.add(child.slice(slash + 1));

        return;
      }

      this.#directories.set(parent, new Set([child.slice(slash + 1)]));
      child = parent;
    }
  }

  delete(path: string) {
    const slash = path.lastIndexOf('/');

    this.#files.delete(path);
    this.#directories.get(path.slice(0, slash) || '/')?.delete(path.slice(slash + 1));
  }

  callbacks: FileSystemCallbacks = {
    readFile: (path) => this.#files.get(path),
    fileExists: (path) => this.#files.has(path),
    directoryExists: (path) => this.#directories.has(path),
    getAccessibleEntries: (path) => {
      const files: string[] = [];
      const directories: string[] = [];

      for (const name of this.#directories.get(path) ?? []) {
        const child = path === '/' ? `/${name}` : `${path}/${name}`;

        (this.#directories.has(child) ? directories : files).push(name);
      }

      return { files, directories, symlinks: undefined };
    },
    realpath: serverFS.identity,
    stat: serverFS.fakeStat,
    writeFile: serverFS.noop,
    removeFile: serverFS.noop,
  };
}
