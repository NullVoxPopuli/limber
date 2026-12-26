type Injections = Array<object | undefined>;

type LazyTrackedArgs = {
  positional?: Array<unknown>;
  named?: Record<string, unknown>;
};

declare module '@sentry/ember';
declare module '@babel/plugin-proposal-decorators';
declare module 'split-grid';
declare module 'unist-util-flatmap';

declare module '@ember/template-compilation' {
  export interface CompileOptions {
    moduleName: string;
    strictMode: boolean;
    locals: Array<unknown>;
    isProduction: boolean;
    meta: Record<string, unknown>;
    plugins: {
      ast: Array<unknown>;
    };
  }
  export function compileTemplate(template: string, options: CompileOptions): any;
}

declare module 'virtual:bundled-versions' {
  /**
   * Package name → installed version, see config/bundled-versions.mjs.
   */
  const versions: Record<string, string>;
  export default versions;
}

/**
 * ember-content-mapper has no types for its own modules.
 */
declare module 'ember-content-mapper/src/requests/transform.js' {
  export function transform(params: {
    projectHandle: number;
    fileName: string;
    content: string;
  }): unknown;
}

declare module 'ember-content-mapper/src/util/projects.js' {
  export const projects: Map<number, unknown>;
}

declare module 'ember-content-mapper/src/util/references.js' {
  export function buildReferencePrefix(emberSourceVersion: string | undefined): string;
}
