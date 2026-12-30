import Component from '@glimmer/component';
import { service } from '@ember/service';

import { notInIframe } from 'ember-primitives/iframe';
import { ExternalLink } from 'nvp.ui/external-link';

import Output from '#components/output.gts';
import { VerifyDanger } from '#components/verify-danger.gts';
import Guest from '#edit/guest.gts';
import { Status } from '#edit/layout/status.gts';

import type RouterService from '@ember/routing/router-service';

class EditThis extends Component {
  @service accessor router!: RouterService;

  get href() {
    return this.router.currentURL?.replace('/output?', '/edit?');
  }

  <template>
    <div style="position: fixed; bottom: 1rem; right: 1rem;" data-test-edit-this>
      <ExternalLink href={{this.href}}>Edit</ExternalLink>
    </div>
  </template>
}

<template>
  {{! The edit page frames this page when ember-source is pinned, and sends the text. }}
  <Guest />
  <VerifyDanger>
    <Output @shadow={{false}} />
  </VerifyDanger>
  {{! In a frame, the editor is already next to this page. }}
  {{#if (notInIframe)}}
    <EditThis />
  {{/if}}
  <Status />
</template>
