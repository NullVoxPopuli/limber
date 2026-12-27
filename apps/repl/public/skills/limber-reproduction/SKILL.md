---
name: limber-reproduction
description: Make a link to a running, editable reproduction in Limber, a browser REPL for Ember, Svelte, Vue, React, HTML, vanilla JS, and Mermaid. Use when someone needs a minimal reproduction of a front-end bug, for example for an issue report, or a live example they can open without setting up a project.
---

# Limber reproductions

Limber (https://limber.glimdown.com) compiles and renders code in the browser. The code is stored in the link itself, so making a reproduction only means building a URL. There is no account, upload, or API.

Anyone who has the link can read the code. Leave out secrets and private source.

## 1. Write the smallest document that shows the problem

Remove everything that the problem does not need. Render the actual result next to the expected one when that makes the problem obvious.

| `format`      | The document                                                                                  |
| ------------- | --------------------------------------------------------------------------------------------- |
| `gjs`, `gts`  | An Ember component with a `<template>` tag. `gts` is not type checked                         |
| `jsx\|react`  | A React module that default exports an element, not a component: `export default <Demo />;`   |
| `svelte`      | A Svelte 5 component, in runes mode                                                           |
| `vue`         | A Vue single-file component                                                                   |
| `html`        | A whole HTML page. It runs in its own iframe                                                  |
| `js`          | A module that default exports a function, which receives the element to render in to           |
| `mermaid`     | A Mermaid diagram                                                                             |
| `md`          | GitHub-flavored markdown. A code fence such as ` ```gjs live ` renders in place               |

Each of these is a complete document.

`jsx|react`:

```jsx
import { useState } from 'react';

function Demo() {
  const [count, setCount] = useState(0);

  return <button onClick={() => setCount(count + 1)}>{count}</button>;
}

export default <Demo />;
```

`svelte`:

```svelte
<script>
  let count = $state(0);
</script>

<button onclick={() => count++}>{count}</button>
```

`vue`:

```vue
<script setup>
import { ref } from 'vue';

const count = ref(0);
</script>

<template>
  <button @click="count++">{{ count }}</button>
</template>
```

`gjs`:

```gjs
import { tracked } from '@glimmer/tracking';
import Component from '@glimmer/component';
import { on } from '@ember/modifier';

export default class Demo extends Component {
  @tracked count = 0;

  increment = () => this.count++;

  <template>
    <button type="button" {{on "click" this.increment}}>{{this.count}}</button>
  </template>
}
```

Imports of npm packages work without an install step, and get the latest version. The frameworks have a default version, which `deps` can change (see below).

### More than one file

A Svelte or Vue file can only define one component, so a reproduction with a parent and a child needs a file for each. The other formats can define several components in one file, but can use more files too.

The first file is the document. It imports the others as `./name.ext`, with the extension, and they can import each other. Put them all in one folder. They can be `.svelte`, `.vue`, `.jsx`, `.gjs`, `.gts`, `.js`, `.css`, or `.json`. Do not import a `.ts` file, because it does not load yet.

For example, `App.svelte` is the document:

```svelte
<script>
  import Counter from './Counter.svelte';

  let count = $state(0);
</script>

<Counter {count} onIncrement={() => count++} />
```

`Counter.svelte`:

```svelte
<script>
  import './styles.css';

  let { count, onIncrement } = $props();
</script>

<button onclick={onIncrement}>{count}</button>
```

The same in Vue, with `App.vue` as the document:

```vue
<script setup>
import { ref } from 'vue';
import Counter from './Counter.vue';

const count = ref(0);
</script>

<template>
  <Counter :count="count" @increment="count++" />
</template>
```

`Counter.vue`:

```vue
<script setup>
import './styles.css';

defineProps(['count']);
defineEmits(['increment']);
</script>

<template>
  <button @click="$emit('increment')">{{ count }}</button>
</template>
```

Limber ignores the `<style>` block of an imported `.svelte` or `.vue` file. Put those styles in a `.css` file and import it, as above. A `<style>` block in the document itself works.

## 2. Build the link

Run this with Node, in a scratch directory, after `npm install lz-string`:

```js
// link.mjs: node link.mjs <format> <document> [other files...]
import { readFileSync } from 'node:fs';
import { basename } from 'node:path';
import LZString from 'lz-string';

const [format, entry, ...others] = process.argv.slice(2);
const read = (path) => readFileSync(path, 'utf8');
const compress = LZString.compressToEncodedURIComponent;

const params = new URLSearchParams({ format, c: compress(read(entry)) });

if (others.length) {
  const files = Object.fromEntries(others.map((path) => [basename(path), read(path)]));

  params.set('f', compress(JSON.stringify(files)));
}

console.log(`https://limber.glimdown.com/edit?${params}`);
```

Give the document first, then every file that it needs: `node link.mjs svelte App.svelte Counter.svelte styles.css`.

Quote the format in a shell: `node link.mjs 'jsx|react' demo.jsx`.

The query parameters:

- `format`: from the table above. Always set it.
- `c`: the document, compressed with lz-string's `compressToEncodedURIComponent`.
- `t`: the document as URL-encoded plain text, instead of `c`. Use it when you cannot run lz-string. Never write a `c` value by hand.
- `f`: other files, as compressed JSON of file name to text. The document imports them as `./name.ext`.
- `deps`: pinned npm versions, separated by commas, such as `deps=react@18.3.1` or `deps=ember-source@6.10.0,ember-modifier@4.2.0`. It works for the frameworks and for any package that the document imports. The Dependencies drawer in the editor shows and changes the same pins.

Pin the versions that the bug report names. Limber can run React 18 and newer, Svelte 5, Vue 3, and `ember-source` 6.10 and newer. For an older version, say that Limber cannot reproduce it.

## 3. Check the link before you share it

If you have a browser, open the link with `/output` in place of `/edit`. That page shows only the rendered result.

- Wait for the result. The first load downloads the compiler and the packages.
- An error shows in a bar at the bottom, which matches `[data-test-error]`. Fix it, unless that error is the bug.
- Confirm that the page shows the problem, including any clicks it needs.
- "Would you like to run the code?" means that the code contains text such as `open`, `iframe`, or `location.href =`. Any use of the word `open` counts, even in a class name. Rename it if you can. Otherwise, tell the reader to expect the question.

If you have no browser, say that you did not run the reproduction.

## 4. Share it

Give the `/edit` link, so the reader can change the code. Next to it, write what to do, what happens, and what should happen. Put the link in markdown link text, because it is long.
