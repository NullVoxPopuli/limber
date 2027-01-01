import './share.css';

import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { service } from '@ember/service';

import ShareIcon from '@material-symbols/svg-600/outlined/share.svg';
import { Button } from 'nvp.ui/button';
import { Callout } from 'nvp.ui/callout';
import { Dialog } from 'nvp.ui/dialog';
import { KeyCombo } from 'nvp.ui/keys';

import { Icon } from '#components/icon.gts';

import { shortenUrl } from 'limber/utils/editor-text';

import { CopiedBanner, CopiedMessage } from './save.gts';

import type { TOC } from '@ember/component/template-only';
import type RouterService from '@ember/routing/router-service';

const copied = new CopiedMessage();

export const Share = <template>
  <Dialog as |d|>
    <Button @onClick={{d.open}} data-share-button aria-label="Share" {{d.focusOnClose}}>
      <span class="limber__header__label">Share</span>
      <Icon @svg={{ShareIcon}} />
    </Button>

    <d.Dialog @title="Share" @closeLabel="Close the share dialog" class="limber__share">
      <:default>
        {{#if d.isOpen}}
          <ShareForm />

          {{!
            The banner joins the top layer when it renders.
            It renders after the dialog opens, so it shows above the dialog.
          }}
          <CopiedBanner @message={{copied}} />
        {{/if}}
      </:default>

      <:footer as |f|>
        <Button @onClick={{f.close}}>Close</Button>
      </:footer>
    </d.Dialog>
  </Dialog>
</template>;

class ShareForm extends Component {
  <template>
    <form class="limber__share__form" {{on "submit" this.handleSubmit}}>
      {{#if this.error}}
        <div class="limber__share__error">{{this.error}}</div>
      {{/if}}
      <div class="limber__share__row">
        <ReadonlyField
          @label="shortened URL"
          @value={{this.shortUrl}}
          @copyable={{Boolean this.shortUrl}}
          placeholder="Click 'Create'"
        />

        {{#unless this.shortUrl}}
          <Button @variant="primary" type="submit">Create</Button>
        {{/unless}}
      </div>
      <Callout @variant="tip">
        <KeyCombo @keys={{Array "Ctrl" "S"}} @mac={{Array "Command" "S"}} />
        will copy a shortened URL to your clipboard.
      </Callout>
    </form>
  </template>

  @service accessor router!: RouterService;

  @tracked accessor shortUrl: string | undefined;
  @tracked accessor error: string | undefined;

  toClipboard = async () => {
    let url = location.origin + this.router.currentURL;

    try {
      url = await shortenUrl(url);
      this.shortUrl = url;
    } catch (e) {
      console.error(`Could not shorten the URL`);
      console.error(e);
      throw e;
    }

    await writeToClipboard(url);
  };

  handleSubmit = async (event: SubmitEvent) => {
    event.preventDefault();
    this.error = undefined;

    const href = window.location.href;

    if (!href.includes('glimdown.com')) {
      if (href.includes('localhost')) {
        this.error = "You're on localhost, silly, here is a fake error with fake URL";
        this.shortUrl = 'https://share.glimdown.com/something';
      } else {
        this.error = 'This is only supported on glimdown.com';
      }

      return;
    }

    try {
      await this.toClipboard();
    } catch (e) {
      if (typeof e === 'object' && e !== null) {
        if ('message' in e && typeof e.message === 'string') {
          this.error = e.message;

          return;
        }
      }

      console.error(e);
      this.error = `An unknown error occurred. Details in the console. If you have time, a bug report would be appreciated <3`;
    }
  };
}

async function writeToClipboard(text: string | undefined) {
  if (!text) return;

  try {
    await navigator.clipboard.writeText(text);
    copied.show();
  } catch (error) {
    console.error(error);
  }
}

const ReadonlyField: TOC<{
  Element: HTMLInputElement;
  Args: {
    label: string;
    value: string | undefined;
    copyable?: boolean | undefined;
  };
}> = <template>
  <span class="limber__share__field">
    <label for="share-copy">{{@label}}</label>
    <span class="limber__share__field-input">
      <input id="share-copy" value={{@value}} name="share-copy" readonly ...attributes />
      {{#if @copyable}}
        <Button @onClick={{fn writeToClipboard @value}}>Copy</Button>
      {{/if}}
    </span>
  </span>
</template>;
