import { babel, esmSh } from '../cdn.js';
import { parseSpecifier } from '../specifier.js';
import { deCDN } from '../utils.js';

const DEFAULT_VERSION = '19.2.3';

/**
 * The files that every document needs, without the redirects of esm.sh.
 *
 * NOTE: react still only publishes CJS to NPM
 */
const cdn = new Map([
  ['react', `https://esm.sh/react@19.2.3/es2022/react.development.mjs`],
  ['react/jsx-dev-runtime', `https://esm.sh/react@19.2.3/es2022/jsx-dev-runtime.development.mjs`],
  ['react/jsx-runtime', `https://esm.sh/react@19.2.3/es2022/jsx-runtime.mjs`],
  ['react-dom/client', `https://esm.sh/react-dom@19.2.3/es2022/client.development.mjs`],
]);

/**
 * @type {import('../types.ts').Plugin}
 */
const cdnPlugin = {
  name: 'repl-sdk:react:cdn',

  resolveId(source, _importer, { versions }) {
    const id = deCDN(source);
    const { name, version } = parseSpecifier(id);

    if (version || (name !== 'react' && name !== 'react-dom')) return;

    /**
     * The two only work together at the same version, so a pin of one applies to both.
     */
    const react = versions['react'] ?? versions['react-dom'];
    const reactDom = versions['react-dom'] ?? versions['react'];

    if (!react || !reactDom) {
      return cdn.get(id) ?? `${esmSh({ [name]: DEFAULT_VERSION }, id)}?dev&target=es2022`;
    }

    const url = `${esmSh({ react, 'react-dom': reactDom }, id)}?dev&target=es2022`;

    /**
     * Else react-dom brings the newest react that it accepts,
     * and hooks fail when a page has two copies of react.
     */
    return name === 'react-dom' ? `${url}&external=react` : url;
  },
};

/**
 * @type {import('../types.ts').CompilerConfig}
 */
export const jsx = {
  plugins: [babel, cdnPlugin],
  codemirror: {
    lang: async () => {
      const { javascript } = await import('@codemirror/lang-javascript');

      return javascript({ jsx: true });
    },
  },
  compiler: async (config, api) => {
    // react-dom only downloads here, at the same time as babel. See render.
    const [babel] = await api.tryResolveAll(['@glimdown/babel-8-lite', 'react-dom/client']);

    return {
      async compile(text) {
        const result = babel.transform(text, {
          filename: `repl.js`,
          presets: [
            [
              babel.availablePresets.react,
              {
                /**
                 * The production automatic runtime (jsx/jsxs from
                 * 'react/jsx-runtime') works under both dev- and
                 * production-built hosts.
                 *
                 * The default (development) transform emits jsxDEV from
                 * 'react/jsx-dev-runtime', which a production build of react
                 * deliberately exports as undefined — every compiled demo
                 * then throws "_jsxDEV is not a function" at evaluation.
                 */
                runtime: 'automatic',
                development: false,
                // useBuiltIns: true,
              },
            ],
          ],
        });

        return result.code;
      },
      async render(element, component) {
        // Each compile can pin another version. The loader caches each one.
        const { createRoot } = await api.tryResolve('react-dom/client');
        const root = createRoot(element);

        await new Promise((resolve) => requestAnimationFrame(resolve));
        root.render(component);

        // Wait for react-dom to render
        await new Promise((resolve) => requestAnimationFrame(resolve));

        // The return value is this render's destroy handle (see Compiler#render).
        // Without unmounting, every rendered demo leaves a live FiberRootNode
        // pinning its container element -- and through DOM parent/child links,
        // the entire (detached) tree the demo was rendered into. In dev,
        // react-refresh additionally roots every FiberRootNode globally
        // (helpersByRoot), so nothing about an abandoned render is ever
        // garbage-collected.
        return () => root.unmount();
      },
    };
  },
};
