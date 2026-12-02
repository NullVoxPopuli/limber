import Component from '@glimmer/component';
import { service } from '@ember/service';

import { StatusBar } from '#pr-nvp.ui-139/status-bar.gts';

import type StatusService from '#app/services/status.ts';

const or = (a: unknown, b: unknown) => Boolean(a || b);

const FADE_MS = 1_000;

/**
 * A bar across the bottom of the output.
 *
 * An error stays until the next compile, or until it is dismissed.
 * Progress shows while there is no error, and fades.
 *
 * One bar shows both, so the message moves between its live regions,
 * and screen readers read each change.
 */
export class Status extends Component {
  @service declare status: StatusService;

  get variant() {
    return this.status.error ? 'error' : 'info';
  }

  get dismiss() {
    return this.status.error ? this.status.dismiss : undefined;
  }

  <template>
    <div class="layout__status">
      {{#if (or this.status.error this.status.last)}}
        <StatusBar
          @variant={{this.variant}}
          @fadeAfter={{FADE_MS}}
          @onDismiss={{this.dismiss}}
          @dismissLabel="Dismiss the error"
          class="layout__status__bar"
        >
          {{#let this.status.error as |error|}}
            {{#if error}}
              <div data-test-error class="layout__status__message">
                {{#if error.details}}
                  <details>
                    <summary data-test-error-summary>{{error.summary}}</summary>
                    <pre data-test-error-details>{{error.details}}</pre>
                  </details>
                {{else}}
                  <p data-test-error-summary>{{error.summary}}</p>
                {{/if}}

                {{#if error.frame}}
                  <pre data-test-error-frame>{{error.frame}}</pre>
                {{/if}}
              </div>
            {{else}}
              <p data-test-status class="layout__status__info">{{this.status.last}}</p>
            {{/if}}
          {{/let}}
        </StatusBar>
      {{/if}}
    </div>

    <style>
      .layout__status {
        position: absolute;
        inset: auto 0 0 0;
        z-index: 100;
        pointer-events: none;

        > * {
          pointer-events: auto;
        }
      }

      .layout__status__bar {
        font-size: 0.9rem;
      }

      .layout__status__info {
        margin: 0;
        font-size: 0.8rem;
      }

      .layout__status__message {
        min-width: 0;

        p,
        summary {
          margin: 0;
          overflow: hidden;
          white-space: nowrap;
          text-overflow: ellipsis;
        }

        summary {
          cursor: pointer;
        }

        details[open] summary {
          white-space: normal;
        }

        pre {
          margin: 0.25rem 0 0;
          max-height: 40dvh;
          overflow: auto;
          font-family: "Source Code Pro", ui-monospace, monospace;
          font-size: 0.8rem;
          line-height: 1.25rem;
        }
      }
    </style>
  </template>
}
