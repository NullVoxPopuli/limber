/**
 * `node:module` for the type checking worker.
 *
 * Glint asks for the installed ember-source with `createRequire`,
 * because the version decides which helpers are built in.
 */
let emberSourceVersion: string | undefined;

export function setEmberSourceVersion(version: string | undefined) {
  emberSourceVersion = version;
}

export function createRequire() {
  return (specifier: string) => {
    if (specifier === 'ember-source/package.json' && emberSourceVersion) {
      return { name: 'ember-source', version: emberSourceVersion };
    }

    throw new Error(`Cannot require ${specifier} in the browser`);
  };
}
