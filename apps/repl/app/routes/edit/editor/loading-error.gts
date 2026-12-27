import type { TOC } from '@ember/component/template-only';

export const LoadingError: TOC<{
  Args: {
    error?: string;
  };
}> = <template>
  <div data-test-loading-error class="limber__editor__error">
    {{!
      We need this log to get the stack trace, otherwise we have no easy to
      see what happen that caused the StateMachine to error
    }}
    {{! eslint-disable-next-line ember/template-no-log }}
    {{log @error}}
    <pre>{{@error}}</pre>
  </div>
</template>;
