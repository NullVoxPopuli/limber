import { module, test } from 'qunit';

import {
  diagnosticsOf,
  Feature,
  toGenerated,
  toOriginal,
} from '#app/routes/edit/editor/typescript/mappings.ts';
import { importedPackages, isChecked } from '#app/routes/edit/editor/typescript/project.ts';

import type { Transformed } from '#app/routes/edit/editor/typescript/mappings.ts';

/**
 * file:       {{this.a}}
 * generated:  emit(ref.this.a);
 */
const transformed: Transformed = {
  text: 'emit(ref.this.a);',
  mappings: [
    [0, 9, 0, 10, 1, 0],
    [9, 4, 2, 4, 0],
    [13, 1, 0, 10, 1, 0],
    [14, 1, 7, 1, 0],
    [15, 2, 0, 10, 1, 0],
  ],
};

module('Unit | type checking', function () {
  test('positions go to the generated TypeScript and back', function (assert) {
    assert.strictEqual(toGenerated(transformed, 7, Feature.Hover), 14);
    assert.strictEqual(toGenerated(transformed, 8, Feature.Completion), 15, 'the end of a name');
    assert.strictEqual(toGenerated(transformed, 0, Feature.Hover), undefined, 'the curlies');

    assert.deepEqual(toOriginal(transformed, 14, 15), { from: 7, to: 8 });
    assert.deepEqual(
      toOriginal(transformed, 0, 4),
      { from: 0, to: 10 },
      'code that Glint adds stands for the whole expression'
    );
  });

  test('a file that Glint does not change keeps its positions', function (assert) {
    assert.strictEqual(toGenerated({ text: 'a' }, 1, Feature.Hover), 1);
    assert.deepEqual(toOriginal({ text: 'a' }, 0, 1), { from: 0, to: 1 });
  });

  test('@glint-expect-error hides an error, or is one', function (assert) {
    const expecting: Transformed = {
      ...transformed,
      diagnosticDirectives: {
        unusedExpectDirectiveDiagnostics: [{ code: 2578, messageText: 'Unused' }],
        directives: [[0, 2, 9, 15, 1, 0]],
      },
    };
    const error = { pos: 14, end: 15, message: 'no a', severity: 'error' as const };

    assert.deepEqual(diagnosticsOf(expecting, [error]), []);
    assert.deepEqual(diagnosticsOf(expecting, []), [
      { from: 0, to: 2, message: 'Unused', severity: 'error' },
    ]);
  });

  test('finds the packages that a file imports', function (assert) {
    const text = [
      `import a from 'one';`,
      `import { b } from "@scope/two/deep";`,
      `import 'three/style.css';`,
      `const c = await import('four');`,
      `import d from './five.gts';`,
      `import e from 'https://esm.sh/six';`,
      `import f from '#seven';`,
    ].join('\n');

    assert.deepEqual(importedPackages(text), ['one', '@scope/two', 'three', 'four']);
  });

  test('checks typed files only', function (assert) {
    assert.true(isChecked('index.gts'));
    assert.true(isChecked('a/b.ts'));
    assert.false(isChecked('index.gjs'));
    assert.false(isChecked('style.css'));
  });
});
