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
  @service declare router: RouterService;

  get href() {
    return this.router.currentURL?.replace('/edit?', '/output?');
  }

  <template>
    <div style="position: absolute; top: 3rem; right: 1rem; color: rgb(80,80,80);">
      <ExternalLink href={{this.href}} title="Open output" style="padding: 0.5rem;">
        <span class="sr-only">Open output</span>
      </ExternalLink>
    </div>
  </template>
}

<template>
  <Guest />

  {{! The nvp.ui styles give main a padding. The editor fills the screen, so p-0. }}
  <main
    class="p-0 grid h-screen max-h-screen grid-flow-col {{if (notInIframe) 'grid-rows-editor'}} "
  >
    {{#if (notInIframe)}}
      <Header />
    {{/if}}

    <Layout>
      <:editor>
        <Editor />
      </:editor>

      <:output>
        <div class="h-full w-full">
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
</template>
