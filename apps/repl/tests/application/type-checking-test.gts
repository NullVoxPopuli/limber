import { settled, waitFor, waitUntil } from '@ember/test-helpers';
import { module, test } from 'qunit';

import { getService, setupApplicationCompilerTest } from '#tests/helpers.ts';

import { Page } from './-page';

const ERROR = '.cm-lintRange-error';

/**
 * The first test downloads TypeScript.
 */
const timeout = 60_000;

function errors() {
  return Array.from(document.querySelectorAll(ERROR), (element) => element.textContent);
}

module('Editor > type checking', function (hooks) {
  setupApplicationCompilerTest(hooks);

  const page = new Page();

  async function open(assert: Assert, format: string, text: string) {
    assert.timeout(timeout * 2);

    await page.visitEdit(format, text);
    await page.editor.load();
    await settled();
  }

  test('marks type errors in the script and the template', async function (assert) {
    await open(
      assert,
      'gts',
      [
        `import Component from '@glimmer/component';`,
        `import { tracked } from '@glimmer/tracking';`,
        ``,
        `export default class Demo extends Component {`,
        `  @tracked count = 0;`,
        `  wrong: string = 5;`,
        ``,
        `  <template>{{this.count}} {{this.nope}}</template>`,
        `}`,
      ].join('\n')
    );

    await waitFor(ERROR, { timeout });

    assert.deepEqual(errors(), ['wrong', 'nope']);
  });

  test('checks imports of other files, and follows edits', async function (assert) {
    await open(assert, 'gts', `<template>hi</template>`);

    const editor = getService('editor');
    const problem = editor.addFile(
      'greet.gts',
      [
        `import type { TOC } from '@ember/component/template-only';`,
        ``,
        `export const Greet: TOC<{ Args: { name: string } }> = <template>{{@nope}}</template>;`,
      ].join('\n')
    );

    assert.strictEqual(problem, undefined);

    await waitUntil(() => errors().includes('nope'), { timeout });
    assert.deepEqual(errors(), ['nope'], 'the added file');

    editor.openFile(undefined);
    editor.setCodemirrorState?.(
      `import { Greet } from './greet.gts';\n\n<template><Greet @name={{2}} /></template>`,
      'gts'
    );

    await waitUntil(() => errors().includes('name'), { timeout });
    assert.deepEqual(errors(), ['name'], 'the entry sees the types of the added file');
  });

  test('leaves other formats alone', async function (assert) {
    await open(assert, 'gjs', `const wrong = 5;\n\n<template>{{wrong.nope.nope}}</template>`);

    // Longer than the delay before a check
    await new Promise((resolve) => setTimeout(resolve, 1_000));

    assert.dom(ERROR).doesNotExist();
  });
});
