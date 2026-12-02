import Component from '@glimmer/component';
import { cached } from '@glimmer/tracking';
import { service } from '@ember/service';

import FaIcon from '@fortawesome/ember-fontawesome/components/fa-icon';
import { faCaretDown } from '@fortawesome/free-solid-svg-icons';
import { Menu } from 'nvp.ui/menu';

import { formatQPFrom, infoFor } from '#languages';

import { snippetForFormat } from 'limber/snippets';
import { getStoredDocumentForFormat, getStoredFilesForFormat } from 'limber/utils/editor-text';

import type { TOC } from '@ember/component/template-only';
import type RouterService from '@ember/routing/router-service';
import type { ComponentLike } from '@glint/template';
import type { Format, FormatQP } from '#app/languages.gts';
import type EditorService from '#app/services/editor.ts';

/**
 * The document of the new format is what the user last wrote in it,
 * or a sample when they never used it.
 * Text that the user edited stays, because they can write a document
 * and then pick its format.
 */
export async function switchFormat(editor: EditorService, value: string): Promise<void> {
  const qp = formatQPFrom(value);

  if (editor.didDocChange) {
    editor.updateFormat(qp);

    return;
  }

  const stored = getStoredDocumentForFormat(qp);

  if (stored !== null) {
    editor.load(stored, qp, getStoredFilesForFormat(qp));

    return;
  }

  editor.load(await snippetForFormat(qp), qp);
}

const IconItem: TOC<{
  Args: {
    format: string;
    onClick: (format: FormatQP, flavor: string | undefined) => void;
    item: ComponentLike<{
      Element: HTMLButtonElement;
      Args: { onSelect?: (event: Event) => void };
      Blocks: { default: [] };
    }>;
  };
}> = <template>
  {{#let (infoFor @format) as |info|}}
    {{! @glint-expect-error I got too strict with the types here, or need to get stricter with format/flavor }}
    <@item @onSelect={{fn @onClick @format}} class="menu-item">
      <info.icon />
      {{info.name}}
    </@item>
  {{/let}}
</template>;

export class FormatMenu extends Component<{ Element: HTMLButtonElement }> {
  @service declare router: RouterService;
  @service declare editor: EditorService;

  switch = (format: FormatQP): Promise<void> => switchFormat(this.editor, format);

  get format(): Format {
    return this.router.currentRoute?.queryParams?.format as Format;
  }

  @cached
  get currentInfo() {
    if (!this.format) return;

    const format = formatQPFrom(this.format);

    return infoFor(format);
  }

  <template>
    <style>
      .menu-item {
        display: flex;
        align-items: center;
        gap: 0.75rem;
      }
      .menu-trigger {
        gap: 0.75rem;
        white-space: nowrap;
      }
      .menu-icon {
        transition: 0.25s all;
      }
      [aria-expanded="true"] > .menu-icon {
        transform: rotate(180deg);
      }
    </style>
    <Menu as |m|>
      <m.Trigger
        title="Change document language"
        class="menu-trigger sm:text-sm select-none"
        ...attributes
      >
        {{#if this.currentInfo}}
          <this.currentInfo.icon />
          <span>{{this.currentInfo.name}}</span>
        {{else}}
          <span>Select</span>
        {{/if}}
        <FaIcon @icon={{faCaretDown}} class="menu-icon" />
      </m.Trigger>

      <m.Content as |Items|>
        {{#let (component IconItem item=Items.Item onClick=this.switch) as |Button|}}
          <Button @format="gmd" />
          <Button @format="md" />
          <Button @format="js" />
          <Button @format="html" />
          <Button @format="gjs" />
          <Button @format="gts" />
          <Button @format="hbs" />
          <Button @format="svelte" />
          <Button @format="vue" />
          <Button @format="mermaid" />
          <Button @format="jsx|react" />
        {{/let}}
      </m.Content>
    </Menu>
  </template>
}
