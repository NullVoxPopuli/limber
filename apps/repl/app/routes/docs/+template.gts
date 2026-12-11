import './styles.css';
// This side-effect import is needed because I forgot
// to include some variables imports in the sub-components.
import 'nvp.ui';

import { Header } from 'nvp.ui/header';

import { ThemeToggle } from '#components/theme-toggle.gts';

import { NavLink, Topics } from './topics.gts';

<template>
  <Header @position="top" class="docs-nav">
    <:left>
      <nav>
        <Topics />
      </nav>
    </:left>
    <:right>
      <NavLink href="/edit">Back to REPL</NavLink>
      <ThemeToggle />
    </:right>
  </Header>

  <div class="centered-content">
    <main class="prose">
      {{outlet}}
    </main>
  </div>
</template>
