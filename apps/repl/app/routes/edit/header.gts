import './header.css';

import DeployedCode from '@material-symbols/svg-600/outlined/deployed_code.svg';
import Description from '@material-symbols/svg-600/outlined/description.svg';
import { notInIframe } from 'ember-primitives/iframe';
import { ExternalLink } from 'nvp.ui/external-link';
import { Header } from 'nvp.ui/header';

import { Icon } from '#components/icon.gts';
import { ThemeToggle } from '#components/theme-toggle.gts';
import Ember from '#icons/ember.svg';
import GitHub from '#icons/github.svg';

import DemoSelect from './demo-select.gts';
import { Dependencies } from './dependencies.gts';
import { FormatMenu } from './format-menu.gts';
import { Share } from './share.gts';

<template>
  <Header @position="top" class="limber__header">
    <:left>
      <h1>
        <a href="https://emberjs.com" target="_blank" rel="noreferrer noopener">
          <Icon @svg={{Ember}} class="limber__header__logo" />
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
            <Icon @svg={{Description}} />
            <span class="nvp__sr-only">Docs</span>
          </span>
        </ExternalLink>
        <ExternalLink href="/bundle.html">
          <span class="limber__header__label">Bundle</span>
          <span class="limber__header__icon">
            <Icon @svg={{DeployedCode}} />
            <span class="nvp__sr-only">Bundle</span>
          </span>
        </ExternalLink>
        <ExternalLink href="https://github.com/nullvoxpopuli/limber">
          <span class="limber__header__label">GitHub</span>
          <span class="limber__header__icon">
            <Icon @svg={{GitHub}} />
            <span class="nvp__sr-only">GitHub</span>
          </span>
        </ExternalLink>
      </nav>
      <ThemeToggle />
    </:right>
  </Header>
</template>
