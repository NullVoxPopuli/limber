import './header.css';

import FaIcon from '@fortawesome/ember-fontawesome/components/fa-icon';
import { faEmber, faGithub } from '@fortawesome/free-brands-svg-icons';
import { faCubes } from '@fortawesome/free-solid-svg-icons';
import { notInIframe } from 'ember-primitives/iframe';
import { ExternalLink } from 'nvp.ui/external-link';
import { Header } from 'nvp.ui/header';

import { ThemeToggle } from '#components/theme-toggle.gts';
import { default as Docs } from '~icons/pajamas/document?raw';

import DemoSelect from './demo-select.gts';
import { Dependencies } from './dependencies.gts';
import { FormatMenu } from './format-menu.gts';
import { Share } from './share.gts';

<template>
  <Header @position="top" class="limber__header">
    <:left>
      <h1>
        <a href="https://emberjs.com" target="_blank" rel="noreferrer noopener">
          <FaIcon @icon={{faEmber}} @size="3x" />
          <span class="nvp__sr-only">Ember.JS homepage</span>
        </a>
        <span class="nvp__sr-only">Limber, a playground and REPL</span>
      </h1>

      {{#if (notInIframe)}}
        <FormatMenu />
      {{/if}}
      <DemoSelect />
      <Share />
      <Dependencies />
    </:left>

    <:right>
      <nav>
        <ExternalLink href="/docs">
          <span class="limber__header__label">Docs</span>
          <span class="limber__header__icon">
            {{! eslint-disable-next-line ember/template-no-triple-curlies }}
            {{{Docs}}}
            <span class="nvp__sr-only">Docs</span>
          </span>
        </ExternalLink>
        <ExternalLink href="/bundle.html">
          <span class="limber__header__label">Bundle</span>
          <span class="limber__header__icon">
            <FaIcon @icon={{faCubes}} />
            <span class="nvp__sr-only">Bundle</span>
          </span>
        </ExternalLink>
        <ExternalLink href="https://github.com/nullvoxpopuli/limber">
          <span class="limber__header__label">GitHub</span>
          <span class="limber__header__icon">
            <FaIcon @icon={{faGithub}} />
            <span class="nvp__sr-only">GitHub</span>
          </span>
        </ExternalLink>
      </nav>
      <ThemeToggle />
    </:right>
  </Header>
</template>
