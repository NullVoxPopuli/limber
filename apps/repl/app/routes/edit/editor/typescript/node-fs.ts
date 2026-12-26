/**
 * `node:fs` for the type checking worker.
 *
 * ember-content-mapper looks for a declaration file next to the gts file.
 * A project in the REPL has none.
 */
export function existsSync() {
  return false;
}

export function readFileSync(path: string): never {
  throw new Error(`Cannot read ${path} in the browser`);
}
