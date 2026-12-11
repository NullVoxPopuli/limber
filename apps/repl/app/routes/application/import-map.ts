import { cell } from 'ember-resources';
import { ExternalLink } from 'nvp.ui/external-link';

import type { ModuleMap } from 'ember-repl';

export const importMap: ModuleMap = {
  // svelte: () => import('svelte'),
  // Ember Libraries Bundled with this REPL
  'ember-deep-tracked': () => import('ember-deep-tracked'),
  'ember-modifier': () => import('ember-modifier'),
  'ember-resources': () => import('ember-resources'),
  tabster: () => import('tabster'),
  'ember-primitives/components/portal-targets': () =>
    import('ember-primitives/components/portal-targets'),
  'ember-primitives/components/menu': () => import('ember-primitives/components/menu'),
  'tracked-built-ins': () => import('tracked-built-ins'),
  'ember-repl': () => import('ember-repl'),
  'ember-focus-trap': () => import('ember-focus-trap'),
  'ember-element-helper': () => import('ember-element-helper'),
  // Library does not provide types :(
  // eslint-disable-next-line @typescript-eslint/ban-ts-comment
  // @ts-expect-error
  'tracked-toolbox': () => import('tracked-toolbox'),

  // Components from this app
  // Used in demos
  'limber-ui': () => import('limber-ui'),
  /**
   * ExternalLink moved to nvp.ui, and old links still import it from here.
   */
  '@nullvoxpopuli/limber-shared': async () => ({
    ...(await import('@nullvoxpopuli/limber-shared')),
    ExternalLink,
  }),
  'limber/components/header': () => import('#edit/header.gts'),
  'nvp.ui': () => import('nvp.ui'),
  'nvp.ui/menu': () => import('nvp.ui/menu'),
  'nvp.ui/external-link': () => import('nvp.ui/external-link'),
  '@fortawesome/fontawesome-svg-core': () => import('@fortawesome/fontawesome-svg-core'),

  // non-ember libraries
  xstate: () => import('xstate'),

  // Polyfills for old behavior
  // We still want old links to work
  // aka Legacy things that don't exist anymore
  'limber/helpers/state':
    async () =>
    (...args: unknown[]) => {
      const c = cell(...args);

      return {
        ...c,

        // I don't want to type this, and the type wouldn't be used by anything
        // eslint-disable-next-line @typescript-eslint/ban-ts-comment
        // @ts-expect-error
        increment: () => c.current++,
        get value() {
          return c.current;
        },
      };
    },
};

function defineWithWarning(
  obj: Record<string, unknown> | (() => Promise<unknown>),
  {
    name,
    original,
    replacement,
    message,
  }: { name?: string; original: string; replacement?: string; message?: string }
) {
  /**
   * ember-repl copies this map with a spread, so the alias must be a plain
   * property. The warning goes in the loader, so it shows only for documents
   * that import the alias.
   */
  importMap[original] = () => {
    const suggestion = replacement
      ? `Please use ${replacement} going forward.`
      : `There is not a direct replacement, please consult the docs for the library you're trying to use.`;

    if (message) {
      console.warn(message);
    } else if (name) {
      console.warn(
        `${name} is no longer located at ${original} and has been aliased for you. ${suggestion}`
      );
    } else {
      console.warn(
        `The import you are using at ${original} no longer exists and has been aliased for you. ${suggestion}`
      );
    }

    if (typeof obj === 'function') {
      return obj();
    }

    return obj;
  };
}

/**
 * These paths are for backcompat
 * Since code is maintained in URLs,
 * we can't upgrade any of it.
 *
 * We could probably log a deprecation message on these paths
 */
defineWithWarning(
  { default: ExternalLink, ExternalLink },
  {
    name: '<ExternalLink />',
    original: 'limber/components/external-link',
    replacement: 'nvp.ui/external-link',
  }
);
defineWithWarning(
  async () => {
    const ePrimitives = await import('ember-primitives');

    return { default: ePrimitives.Shadowed, Shadowed: ePrimitives.Shadowed };
  },
  { name: '<Shadowed />', original: 'limber/components/shadowed', replacement: 'ember-primitives' }
);

const MENU_DEPRECATION =
  `limber/components/menu is deprecated. Please use the Menu of nvp.ui going forward: ` +
  `import { Menu } from 'nvp.ui/menu'. See https://ui.nullvoxpopuli.com`;

defineWithWarning(() => import('#app/deprecated/menu.gts'), {
  original: 'limber/components/menu',
  message: MENU_DEPRECATION,
});
defineWithWarning(() => import('#app/deprecated/menu.gts'), {
  original: 'limber/components/limber/menu',
  message: MENU_DEPRECATION,
});
defineWithWarning(() => import('#edit/header.gts'), {
  original: 'limber/components/limber/header',
  replacement: 'limber/components/header',
});
defineWithWarning(() => import('ember-resources'), {
  original: 'ember-resources/core',
  replacement: 'ember-resources',
});
defineWithWarning(() => import('reactiveweb/link'), {
  name: 'link',
  original: 'ember-resources/link',
  replacement: 'reactiveweb/link',
});
defineWithWarning(() => import('reactiveweb/resource/service'), {
  name: 'service',
  original: 'ember-resources/service',
  replacement: 'reactiveweb/resource/service',
});
defineWithWarning(() => import('reactiveweb/resource/modifier'), {
  name: 'modifier',
  original: 'ember-resources/modifier',
  replacement: 'reactiveweb/resource/modifier',
});
defineWithWarning(() => import('reactiveweb/map'), {
  name: 'map',
  original: 'ember-resources/util/map',
  replacement: 'reactiveweb/map',
});
defineWithWarning(() => import('reactiveweb/debounce'), {
  name: 'debounce',
  original: 'ember-resources/util/debounce',
  replacement: 'reactiveweb/debounce',
});
defineWithWarning(() => import('reactiveweb/keep-latest'), {
  name: 'keepLatest',
  original: 'ember-resources/util/keep-latest',
  replacement: 'reactiveweb/keep-latest',
});
defineWithWarning(() => import('reactiveweb/function'), {
  name: 'function',
  original: 'ember-resources/util/function',
  replacement: 'reactiveweb/function',
});
defineWithWarning(() => import('reactiveweb/fps'), {
  name: 'FrameRate or UpdateFrequency',
  original: 'ember-resources/util/fps',
  replacement: 'reactiveweb/fps',
});
defineWithWarning(() => import('reactiveweb/remote-data'), {
  name: 'RemoteData',
  original: 'ember-resources/util/remote-data',
  replacement: 'reactiveweb/remote-data',
});
defineWithWarning(
  async () => {
    const module = await import('ember-focus-trap');

    return {
      default: module.focusTrap,
    };
  },
  {
    name: 'focusTrap',
    original: 'ember-focus-trap/modifiers/focus-trap',
    replacement: 'ember-focus-trap',
  }
);
