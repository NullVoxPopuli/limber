import ChevronLeft from '@material-symbols/svg-600/outlined/chevron_left.svg';
import ChevronRight from '@material-symbols/svg-600/outlined/chevron_right.svg';
import { service } from 'ember-primitives/helpers/service';
import { not } from 'tutorial/utils';

import { Link } from '@nullvoxpopuli/limber-shared';

import { Icon } from './icon.gts';
import { Selection } from './selection.gts';

export const Nav = <template>
  <nav class="gap-2 p-2 shadow grid grid-cols-[min-content_1fr_min-content]">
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
</template>;
