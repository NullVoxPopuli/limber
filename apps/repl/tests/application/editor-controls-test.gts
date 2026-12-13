import { click } from '@ember/test-helpers';
import { module, test } from 'qunit';

import { setupApplicationCompilerTest } from '#tests/helpers.ts';

import { Page } from './-page';

const toolbar = '[role="toolbar"][aria-label="Editor"]';
const labelsToggle = `${toolbar} .nvp__toolbar__labels-toggle`;
const files = '[data-test-files-toggle]';

module('Editor > Controls', function (hooks) {
  setupApplicationCompilerTest(hooks);

  const page = new Page();

  test('the labels show until the next action', async function (assert) {
    await page.visitEdit('gjs', '<template>hi</template>');

    assert.dom(toolbar).doesNotHaveAttribute('data-labels');
    assert.dom(`${files} .nvp__toolbar__label`).hasText('Show files');
    assert.dom(`${files} .nvp__toolbar__label`).isNotVisible();

    await click(labelsToggle);

    assert.dom(toolbar).hasAttribute('data-labels');
    assert.dom(`${files} .nvp__toolbar__label`).isVisible();

    await click(files);

    assert.dom(files).hasAttribute('aria-pressed', 'true');
    assert.dom(`${files} .nvp__toolbar__label`).hasText('Show files', 'the label stays the same');
    assert.dom(toolbar).doesNotHaveAttribute('data-labels');
  });
});
