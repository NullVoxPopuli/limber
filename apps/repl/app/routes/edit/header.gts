import './header.css';

import FaIcon from '@fortawesome/ember-fontawesome/components/fa-icon';
import { faEmber, faGithub } from '@fortawesome/free-brands-svg-icons';
import { faCubes } from '@fortawesome/free-solid-svg-icons';
import { notInIframe } from 'ember-primitives/iframe';
import { ExternalLink } from 'nvp.ui/external-link';

import { ThemeToggle } from '#components/theme-toggle.gts';
import { default as Docs } from '~icons/pajamas/document?raw';

import DemoSelect from './demo-select.gts';
import { Dependencies } from './dependencies.gts';
import { FormatMenu } from './format-menu.gts';
import { Share } from './share.gts';

<template>
  <header
    class="limber__header bg-ember-black max-h-12 px-1 py-2 drop-shadow-lg md:px-4 z-20 flex items-center justify-between"
  >
    <div class="gap-2 flex items-center">
      <h1 class="text-ember-brand gap-2 flex items-center">
        <a
          class="md:inline-block hidden focus:ring-4 focus:outline-none focus-visible:outline-none"
          href="https://emberjs.com"
          target="_blank"
          rel="noreferrer noopener"
        >
          <FaIcon @icon={{faEmber}} @size="3x" class="-mb-3 -mt-2" />
          <span class="sr-only">Ember.JS homepage</span>
        </a>
        <span class="sr-only">Limber, a playground and REPL</span>
      </h1>

      {{#if (notInIframe)}}
        <FormatMenu />
      {{/if}}
      <DemoSelect />
      <Share />
      <Dependencies />
    </div>

    <nav class="gap-2 text-white flex items-center">
      {{!
        The wrappers hide the links on small screens.
        On the link itself, the display of nvp.ui would win over the hidden class.
      }}
      <span class="sm:block hidden">
        <ExternalLink
          href="/docs"
          class="rounded-sm px-1 hover:underline focus:ring-4 focus:outline-none focus-visible:outline-none"
        >
          <span class="md:inline hidden">Docs</span>
          <span class="md:hidden">
            {{! eslint-disable-next-line ember/template-no-triple-curlies }}
            {{{Docs}}}
            <span class="sr-only">Docs</span>
          </span>
        </ExternalLink>
      </span>
      <span class="sm:block hidden">
        <ExternalLink
          href="/bundle.html"
          class="rounded-sm px-1 hover:underline focus:ring-4 focus:outline-none focus-visible:outline-none"
        >
          <span class="md:inline hidden">Bundle</span>
          <span class="md:hidden">
            <FaIcon @icon={{faCubes}} />
            <span class="sr-only">Bundle</span>
          </span>
        </ExternalLink>
      </span>
      <span class="sm:block hidden">
        <ExternalLink
          href="https://github.com/nullvoxpopuli/limber"
          class="rounded-sm px-1 hover:underline focus:ring-4 focus:outline-none focus-visible:outline-none"
        >
          <span class="md:inline hidden">GitHub</span>
          <span class="md:hidden">
            <FaIcon @icon={{faGithub}} />
            <span class="sr-only">GitHub</span>
          </span>
        </ExternalLink>
      </span>
      <ThemeToggle />
    </nav>
  </header>
</template>
