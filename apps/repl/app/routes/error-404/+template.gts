import Header from '../edit/header.gts';

import type { TOC } from '@ember/component/template-only';

<template>
  <main class="error-page">
    <Header />

    <div class="error-content">
      <h1>ope!</h1>

      <p class="human-readable-error">
        {{#if @model.label}}
          <div class="error-label">
            {{@model.label}}
          </div>
        {{/if}}
        {{#if @model.intent}}
          I attempted to show you
          <br /><code>{{@model.intent}}</code>,<br />
          but it is not a valid path, so I can't help, sorry.

          <br />
          Perhaps, check if the URL is what you intended it to be? I can't tell 🤔
        {{/if}}
      </p>

    </div>
  </main>

  <style>
    .error-page {
      display: grid;
      grid-auto-flow: column;
      grid-template-rows: min-content 1fr;
      height: 100vh;
      max-height: 100vh;
    }

    .error-content {
      padding: 40px;
      display: flex;
      flex-direction: column;
      gap: 1rem;

      h1 {
        text-align: center;
        font-size: 4rem;
      }
      .human-readable-error {
        max-width: 80ch;
        text-align: center;
        position: relative;
        width: fit-content;
        margin: 0 auto;
        border: 1px solid lightgray;
        padding: 2rem;
        border-radius: 0.5rem;

        .error-label {
          position: absolute;
          top: -0.75rem;
          left: -0.125rem;
          font-size: 0.75rem;
          background: var(--limber-surface);
          border: 1px solid lightgray;
          padding: 0.125rem 0.25rem;
        }

        code {
          border: 1px solid var(--limber-border);
          background: var(--limber-surface-hover);
          padding: 0.125rem 0.25rem;
        }
      }
    }
  </style>
</template> satisfies TOC<{
  Args: {
    model: {
      intent: string;
      label: string;
    };
  };
}>;
