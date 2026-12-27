import { Compiler } from 'repl-sdk';
import { describe, expect, test } from 'vitest';

/**
 * One compiler for each format, because the REPL has one for the life of the page.
 * The second pin must replace the first, and no pin must bring back the default.
 */
function setup() {
  const loaded = new Map<string, string | undefined>();
  const compiler = new Compiler({
    on: { dependency: (name, version) => loaded.set(name, version) },
  });

  return { compiler, loaded };
}

/**
 * These load the frameworks from their CDNs.
 */
describe('versions of the frameworks', () => {
  test('react', async () => {
    const { compiler, loaded } = setup();

    // A hook fails when react-dom has its own copy of react.
    const text = `
      import { useState, version } from 'react';
      import { version as domVersion } from 'react-dom';

      function Demo() {
        const [prefix] = useState('react');

        return <p>{prefix} {version} {domVersion}</p>;
      }

      export default <Demo />;
    `;

    const render = async (versions?: Record<string, string>) => {
      const { element } = await compiler.compile('jsx', text, { flavor: 'react', versions });

      return element.querySelector('p')?.textContent;
    };

    expect(await render({ react: '18.2.0', 'react-dom': '18.2.0' })).toContain('18.2.0');
    expect(loaded.get('react')).toBe('18.2.0');

    // react-dom follows react
    expect(await render({ react: '19.0.0' })).toBe('react 19.0.0 19.0.0');
    expect(await render()).toBe('react 19.2.3 19.2.3');
    expect(loaded.get('react')).toBe('19.2.3');
  });

  test('vue', async () => {
    const { compiler, loaded } = setup();
    const text = `
      <script setup>
        import { ref, version } from 'vue';

        const prefix = ref('vue');
      </script>

      <template><p>{{ prefix }} {{ version }}</p></template>
    `;

    const render = async (versions?: Record<string, string>) => {
      const { element } = await compiler.compile('vue', text, { versions });

      return element.querySelector('p')?.textContent;
    };

    expect(await render({ vue: '3.4.0' })).toBe('vue 3.4.0');
    expect(loaded.get('vue')).toBe('3.4.0');
    expect(await render({ vue: '3.5.0' })).toBe('vue 3.5.0');
    expect(await render()).toBe('vue 3.5.16');
  });

  test('svelte', async () => {
    const { compiler, loaded } = setup();
    const text = `
      <script>
        import { VERSION } from 'svelte/compiler';

        let prefix = $state('svelte');
      </script>

      <p>{prefix} {VERSION}</p>
    `;

    const render = async (versions?: Record<string, string>) => {
      const { element } = await compiler.compile('svelte', text, { versions });

      return element.querySelector('p')?.textContent;
    };

    expect(await render({ svelte: '5.20.0' })).toBe('svelte 5.20.0');
    expect(loaded.get('svelte')).toBe('5.20.0');
    expect(await render({ svelte: '5.30.0' })).toBe('svelte 5.30.0');
    expect(await render()).toBe('svelte 5.35.7');
  });

  test('an unsupported svelte says so', async () => {
    const { compiler } = setup();

    await expect(
      compiler.compile('svelte', '<p>hi</p>', { versions: { svelte: '4.2.19' } })
    ).rejects.toThrow('Pin svelte 5 or newer');
  });
});
