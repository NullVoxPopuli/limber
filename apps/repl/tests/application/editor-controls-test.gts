import { click } from '@ember/test-helpers';
import { module, test } from 'qunit';

import { setupApplicationCompilerTest } from '#tests/helpers.ts';

import { Page } from './-page';

const toolbar = '[role="toolbar"][aria-label="Editor"]';
const labelsToggle = `${toolbar} .nvp__toolbar__labels-toggle`;
const files = '[data-test-files-toggle]';

/**
 * The labels show and hide with CSS transitions, which test waiters do not see.
 * A hidden label keeps its size, with opacity 0, so it stays the name of its control.
 */
const animationsDone = () =>
  Promise.all(document.getAnimations().map((animation) => animation.finished));

module('Editor > Controls', function (hooks) {
  setupApplicationCompilerTest(hooks);

  const page = new Page();

  test('the labels show until the next action', async function (assert) {
    await page.visitEdit('gjs', '<template>hi</template>');

    assert.dom(toolbar).doesNotHaveAttribute('data-labels');
    assert.dom(`${files} .nvp__toolbar__label`).hasText('Show files');
    assert.dom(`${files} .nvp__toolbar__label`).hasStyle({ opacity: '0' });

    await click(labelsToggle);
    await animationsDone();

    assert.dom(toolbar).hasAttribute('data-labels');
    assert.dom(`${files} .nvp__toolbar__label`).hasStyle({ opacity: '1' });

    await click(files);

    assert.dom(files).hasAttribute('aria-pressed', 'true');
    assert.dom(`${files} .nvp__toolbar__label`).hasText('Show files', 'the label stays the same');
    assert.dom(toolbar).doesNotHaveAttribute('data-labels');
  });
});
