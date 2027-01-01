import Component from '@glimmer/component';
import { service } from '@ember/service';

import { Button } from '@nullvoxpopuli/limber-shared';

import type DocsService from 'tutorial/services/docs';

/**
 * TODO: how do you correctly animate the width
 *       of a button that gets text added?
 */
export class UnShowMe extends Component {
  <template>
    <Button
      @variant="secondary"
      class="tutorial__answer-toggle"
      {{on "click" this.docs.unShowMe}}
    >
      <span>
        Hide Answer
      </span>
    </Button>
  </template>

  @service accessor docs!: DocsService;
}
