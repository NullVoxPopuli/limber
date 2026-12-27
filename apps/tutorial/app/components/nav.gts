import ChevronLeft from '@material-symbols/svg-600/outlined/chevron_left.svg';
import ChevronRight from '@material-symbols/svg-600/outlined/chevron_right.svg';
import { service } from 'ember-primitives/helpers/service';
import { not } from 'tutorial/utils';

import { Link } from '@nullvoxpopuli/limber-shared';

import { Icon } from './icon.gts';
import { Selection } from './selection.gts';

export const Nav = <template>
  <nav class="tutorial__nav">
    {{#let (service "selected") as |selected|}}
      <Link href={{selected.previous}} @isDisabled={{not selected.previous}}>
        <Icon @svg={{ChevronLeft}} />
      </Link>

      <Selection />

      <Link href={{selected.next}} @isDisabled={{not selected.next}}>
        <Icon @svg={{ChevronRight}} />
      </Link>
    {{/let}}
  </nav>

  <style>
    .tutorial__nav {
      display: grid;
      grid-template-columns: min-content 1fr min-content;
      gap: 0.5rem;
      padding: 0.5rem;
      box-shadow:
        0 1px 3px 0 rgb(0 0 0 / 10%),
        0 1px 2px -1px rgb(0 0 0 / 10%);
    }
  </style>
</template>;
