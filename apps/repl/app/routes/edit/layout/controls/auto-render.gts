import Component from '@glimmer/component';
import { service } from '@ember/service';

import Pause from '@material-symbols/svg-600/outlined/pause.svg';
import PlayArrow from '@material-symbols/svg-600/outlined/play_arrow.svg';
import SkipNext from '@material-symbols/svg-600/outlined/skip_next.svg';

import { Icon } from '#components/icon.gts';

import { Button } from './button.gts';

import type RouterService from '@ember/routing/router-service';
import type EditorService from 'limber/services/editor';

export class AutoRender extends Component {
  @service declare editor: EditorService;
  @service declare router: RouterService;

  toggle = () => {
    const url = new URL(this.router.currentURL ?? '/edit', location.origin);

    if (this.editor.autoRender) {
      url.searchParams.set('autorender', 'off');
    } else {
      url.searchParams.delete('autorender');
    }

    this.router.replaceWith(url.pathname + url.search);
  };

  <template>
    <Button
      title={{if this.editor.autoRender "Pause automatic rendering" "Resume automatic rendering"}}
      data-test-auto-render
      {{on "click" this.toggle}}
    >
      {{#if this.editor.autoRender}}
        <Icon @svg={{Pause}} />
      {{else}}
        <Icon @svg={{PlayArrow}} />
      {{/if}}
    </Button>
    {{#unless this.editor.autoRender}}
      <Button title="Render" data-test-render {{on "click" this.editor.render}}>
        <Icon @svg={{SkipNext}} />
      </Button>
    {{/unless}}
  </template>
}
