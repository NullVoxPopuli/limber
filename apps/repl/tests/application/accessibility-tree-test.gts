import { find, visit, waitUntil } from '@ember/test-helpers';
import { module, test } from 'qunit';

import { setupApplicationCompilerTest } from '#tests/helpers.ts';

module('Accessibility tree', function (hooks) {
  setupApplicationCompilerTest(hooks);

  test('tabster adds no hidden, focusable elements to the page', async function (assert) {
    await visit('/edit?format=gjs&t=<template>hi</template>');
    // Tabster reads its attributes, and adds these elements, in timers that test waiters do not see.
    await new Promise((resolve) => setTimeout(resolve, 100));

    assert.dom(document.body).hasAttribute('data-tabster');
    assert.dom('[data-tabster-dummy]', document.body).doesNotExist();
  });

  test('the code editor has a name', async function (assert) {
    await visit('/edit?format=gjs&editorLoad=force&t=<template>hi</template>');
    await waitUntil(() => find('[role="textbox"]'), { timeout: 10_000 });

    assert.dom('[role="textbox"]').hasAttribute('aria-label', 'Code editor');
  });
});
