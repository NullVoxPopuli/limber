import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { registerDestructor } from '@ember/destroyable';
import { service } from '@ember/service';

import { Banner } from '#pr-nvp.ui-157/banner.gts';

import type { TOC } from '@ember/component/template-only';
import type Owner from '@ember/owner';
import type EditorService from 'limber/services/editor';

export const SHOW_TIME = 2000;

/**
 * The message after a copy of the URL.
 * The Banner hides it again after `SHOW_TIME`.
 */
export class CopiedMessage {
  @tracked isShowing = false;
  @tracked failed = false;

  #timer: ReturnType<typeof setTimeout> | undefined;

  show = (failed = false) => {
    this.failed = failed;
    this.isShowing = true;
    clearTimeout(this.#timer);
    this.#timer = setTimeout(() => (this.isShowing = false), SHOW_TIME);
  };

  stop = () => clearTimeout(this.#timer);
}

export const CopiedBanner = <template>
  <Banner
    @variant={{if @message.failed "info" "success"}}
    @isShowing={{@message.isShowing}}
    data-test-copied
  >
    {{if @message.failed "Could not copy the URL" "URL copied to clipboard"}}
  </Banner>
</template> satisfies TOC<{ Args: { message: CopiedMessage } }>;

export default class Save extends Component {
  <template><CopiedBanner @message={{this.message}} /></template>

  @service declare editor: EditorService;

  message = new CopiedMessage();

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

    registerDestructor(this, () => {
      window.removeEventListener('keydown', handler);
      this.message.stop();
    });
  }

  /**
   * The browser can refuse the clipboard, for example without the permission.
   * The message then says so, in place of no message at all.
   */
  onSave = async () => {
    try {
      await this.editor.fileURIComponent.toClipboard();
      this.message.show();
    } catch (error) {
      console.error(error);
      this.message.show(true);
    }
  };
}
