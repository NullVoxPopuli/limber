import ChevronRight from '@material-symbols/svg-600/outlined/chevron_right.svg';
import { service } from 'ember-primitives/helpers/service';
import { ExternalLink } from 'nvp.ui/external-link';

import { Link } from '@nullvoxpopuli/limber-shared';

import { Icon } from '../icon.gts';
import { ShowMe } from './show-me.gts';
import { UnShowMe } from './un-show-me.gts';

const editPath = (path: string | undefined) =>
  `https://github.com/NullVoxPopuli/limber/tree/main/apps/tutorial/public/docs${path}`;
const not = (x: unknown) => !x;

export const FooterContent = <template>
  {{#let (service "docs") as |docs|}}

    <footer class="tutorial__prose-footer">
      <div class="tutorial__prose-footer__actions">
        {{#if docs.selected.hasAnswer}}
          {{#if docs.showAnswer}}
            <UnShowMe />
          {{else}}
            <ShowMe />
          {{/if}}
        {{else}}
          <span></span>
        {{/if}}

        <Link
          data-test-next
          href={{docs.selected.next}}
          @isDisabled={{not docs.selected.next}}
        >
          <span>Next</span>
          <Icon @svg={{ChevronRight}} />
        </Link>
      </div>

      {{! If we don't have prose, it's likely the whole folder doesn't exist either }}
      {{#if docs.selected.hasProse}}
        <ExternalLink href={{editPath docs.currentPath}}>
          Edit this page
        </ExternalLink>
      {{/if}}

    </footer>

    <style>
      .tutorial__prose-footer {
        display: grid;
        gap: 1rem;
        padding: 0.5rem;
        background-color: #eee;
        font-size: 0.875rem;
        line-height: 1.25rem;
        filter: drop-shadow(0 25px 25px rgb(0 0 0 / 15%));
      }
      .tutorial__prose-footer__actions {
        display: flex;
        align-items: center;
        justify-content: space-between;
        width: 100%;
      }
    </style>
  {{/let}}
</template>;
