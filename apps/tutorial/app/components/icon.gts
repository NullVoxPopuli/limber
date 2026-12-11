import './icon.css';

import type { TOC } from '@ember/component/template-only';
import type { SvgComponent } from '@svg-jar/plugin/types/ember';

/**
 * svg-jar removes the size of the file, and Material Symbols files have no fill.
 * So an icon is as big as the text and has the text color.
 * Attributes given by the caller win.
 */
export const Icon: TOC<{
  Element: SVGSVGElement;
  Args: { svg: SvgComponent };
}> = <template>
  <@svg
    class="limber__icon"
    width="1em"
    height="1em"
    fill="currentColor"
    aria-hidden="true"
    ...attributes
  />
</template>;
