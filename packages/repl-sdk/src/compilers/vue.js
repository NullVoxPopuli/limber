import { deCDN } from '../utils.js';

/**
 * Known to work with how the compiler and render functions are configured.
 */
const cdn = new Map([
  ['vue', `https://cdn.jsdelivr.net/npm/vue@3.5.16/+esm`],
  ['@vue/repl', `https://cdn.jsdelivr.net/npm/@vue/repl@4.5.1/+esm`],
]);

/**
 * @type {import('../types.ts').Plugin}
 */
const cdnPlugin = {
  name: 'repl-sdk:vue:cdn',

  resolveId(source, _importer, { versions }) {
    const id = deCDN(source);
    const version = versions['vue'];

    // The build that jsDelivr makes needs `__VUE_*__` globals in some versions.
    if (version && id === 'vue') {
      return `https://cdn.jsdelivr.net/npm/vue@${version}/dist/vue.runtime.esm-browser.js`;
    }

    if (version && id === '@vue/compiler-sfc') {
      return `https://cdn.jsdelivr.net/npm/@vue/compiler-sfc@${version}/dist/compiler-sfc.esm-browser.js`;
    }

    return cdn.get(id);
  },
};

/**
 * @type {import('../types.ts').CompilerConfig}
 */
export const vue = {
  plugins: [cdnPlugin],
  codemirror: {
    lang: async () => {
      const { vue } = await import('@codemirror/lang-vue');

      return vue();
    },
  },
  compiler: async (config, api) => {
    // vue only downloads here, at the same time as the compiler. See render.
    const [{ compileFile, useStore }] = await api.tryResolveAll(['@vue/repl', 'vue']);

    const store = useStore();
    const defaultCompiler = store.compiler;

    return {
      compile: async (text, options) => {
        const output = { js: '', css: '', ssr: '' };

        // Each compile can pin another version. The loader caches each one.
        store.compiler = config.versions['vue']
          ? await api.tryResolve('@vue/compiler-sfc')
          : defaultCompiler;

        await compileFile(store, {
          code: text,
          filename: options.fileName,
          language: 'vue',
          compiled: output,
        });

        return { compiled: output.js, css: output.css };
      },
      render: async (element, component, { css }, compiler) => {
        const { createApp } = await api.tryResolve('vue');
        const div = document.createElement('div');
        const style = document.createElement('style');

        style.innerHTML = /** @type {string} */ (css);

        element.appendChild(div);
        element.appendChild(style);

        const app = createApp(component);

        app.mount(div);
        compiler.announce('info', 'Done');

        // The return value is this render's destroy handle (see Compiler#render).
        return () => app.unmount();
      },
    };
  },
};
