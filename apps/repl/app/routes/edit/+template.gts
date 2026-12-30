import Component from '@glimmer/component';
import { service } from '@ember/service';

import { service as serviceHelper } from 'ember-primitives/helpers/service';
import { notInIframe } from 'ember-primitives/iframe';
import { ExternalLink } from 'nvp.ui/external-link';

import Output from '#components/output.gts';
import { PinnedOutput } from '#components/pinned-output.gts';
import { VerifyDanger } from '#components/verify-danger.gts';

import { Editor } from './editor/index.gts';
import Guest from './guest.gts';
import Header from './header.gts';
import Layout from './layout/index.gts';

import type RouterService from '@ember/routing/router-service';

class OpenOutput extends Component {
  @service accessor router!: RouterService;

  get href() {
    return this.router.currentURL?.replace('/edit?', '/output?');
  }

  <template>
    <div style="position: absolute; top: 3rem; right: 1rem; color: rgb(80,80,80);">
      <ExternalLink href={{this.href}} title="Open output" style="padding: 0.5rem;">
        <span class="nvp__sr-only">Open output</span>
      </ExternalLink>
    </div>
  </template>
}

<template>
  <Guest />

  <main class="limber__edit {{if (notInIframe) 'limber__edit--with-header'}}">
    {{#if (notInIframe)}}
      <Header />
    {{/if}}

    <Layout>
      <:editor>
        <Editor />
      </:editor>

      <:output>
        <div style="width: 100%; height: 100%;">
          {{#let (serviceHelper "editor") as |editor|}}
            {{#if editor.rendersInFrame}}
              {{! The frame has its own VerifyDanger. }}
              <PinnedOutput />
            {{else}}
              <VerifyDanger>
                <Output />
              </VerifyDanger>
            {{/if}}
          {{/let}}
          <OpenOutput />
        </div>
      </:output>
    </Layout>
  </main>

  <style>
    /* The nvp.ui styles give main a padding. The editor fills the screen. */
    main.limber__edit {
      display: grid;
      grid-auto-flow: column;
      height: 100vh;
      max-height: 100vh;
      padding: 0;
    }

    .limber__edit--with-header {
      grid-template-rows: min-content 1fr;
    }
  </style>
</template>
