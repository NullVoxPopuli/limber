import KeyboardDoubleArrowLeft from '@material-symbols/svg-600/outlined/keyboard_double_arrow_left.svg';
import KeyboardDoubleArrowRight from '@material-symbols/svg-600/outlined/keyboard_double_arrow_right.svg';
import { service } from 'ember-primitives/helpers/service';

import { Button } from '@nullvoxpopuli/limber-shared';

import { Icon } from './icon.gts';

import type { TOC } from '@ember/component/template-only';

export const SmallScreenToggle: TOC<{ Element: HTMLButtonElement }> = <template>
  {{#let (service "docs") as |docs|}}

    <Button
      {{on "click" docs.toggleProse}}
      class="tutorial__toggle"
      ...attributes
    >
      {{#if docs.isViewingProse}}
        <Icon @svg={{KeyboardDoubleArrowLeft}} />
      {{else}}
        <Icon @svg={{KeyboardDoubleArrowRight}} />
      {{/if}}
    </Button>

  {{/let}}
</template>;
