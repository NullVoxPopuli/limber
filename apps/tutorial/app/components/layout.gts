import './layout.css';

import { service } from 'ember-primitives/helpers/service';

import { Editor } from './editor.gts';
import { Footer } from './footer.gts';
import { Nav } from './nav.gts';
import { Prose } from './prose/index.gts';
import { SmallScreenToggle } from './small-toggle.gts';

function removeAppShell() {
  document.querySelector('#initial-loader')?.remove();
}

<template>
  {{#let (service "selected") as |tutorial|}}
    {{#if tutorial.isReady}}

      {{(removeAppShell)}}

      <main class="tutorial__layout" data-container>
        <section class="tutorial__words" data-words>
          <div class="tutorial__words__content">
            <Nav />
            <Prose />
          </div>
          <Footer />
        </section>
        <Editor class="tutorial__editor" />
        <SmallScreenToggle />
      </main>
    {{/if}}
  {{/let}}
</template>
