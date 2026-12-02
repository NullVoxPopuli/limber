import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { registerDestructor } from '@ember/destroyable';
import { service } from '@ember/service';

import { Toast, Toaster } from '#pr-nvp.ui-139/toast.gts';

import type { TOC } from '@ember/component/template-only';
import type Owner from '@ember/owner';
import type EditorService from 'limber/services/editor';

export const SHOW_TIME = 2000;

/**
 * The Toaster stays on the page, so that screen readers know its live region
 * before a toast goes in it.
 */
export const CopiedToast = <template>
  <Toaster @position="bottom-start">
    {{#if @isShowing}}
      <Toast @variant="success" @duration={{SHOW_TIME}} @onDismiss={{@onDismiss}} data-test-copied>
        URL copied to clipboard
      </Toast>
    {{/if}}
  </Toaster>
</template> satisfies TOC<{ Args: { isShowing: boolean; onDismiss: () => void } }>;

export default class Save extends Component {
  <template><CopiedToast @isShowing={{this.isShowing}} @onDismiss={{this.hide}} /></template>

  @service declare editor: EditorService;

  @tracked isShowing = false;

  constructor(owner: Owner, args: any) {
    super(owner, args);

    const handler = (e: KeyboardEvent) => {
      const isSave = (e.ctrlKey && e.key === 's') || (e.metaKey && e.key === 's');

      if (isSave) {
        e.preventDefault();

        return this.onSave();
      }

      return;
    };

    window.addEventListener('keydown', handler);

    registerDestructor(this, () => window.removeEventListener('keydown', handler));
  }

  hide = () => {
    this.isShowing = false;
  };

  onSave = async () => {
    await this.editor.fileURIComponent.toClipboard();
    this.isShowing = true;
  };
}
