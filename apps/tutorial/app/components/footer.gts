import FaIcon from '@fortawesome/ember-fontawesome/components/fa-icon';
import { faGithub } from '@fortawesome/free-brands-svg-icons';
import { ExternalLink } from 'nvp.ui/external-link';

export const Footer = <template>
  <footer class="p-2 shadow grid w-full border-t">
    <nav class="gap-4 mx-auto flex">
      <ExternalLink
        href="https://github.com/nullvoxpopuli/limber"
        class="hover:underline"
      >
        <span class="sm:inline hidden">GitHub</span>
        <span class="sm:hidden">
          <FaIcon @icon={{faGithub}} />
          <span class="sr-only">GitHub</span>
        </span>
      </ExternalLink>
      <ExternalLink href="https://guides.emberjs.com/" class="hover:underline">
        Guides
      </ExternalLink>
      <ExternalLink href="https://api.emberjs.com" class="hover:underline">
        API Reference
      </ExternalLink>
      <ExternalLink href="http://new.emberjs.com" class="hover:underline">
        Blitz
      </ExternalLink>
    </nav>
  </footer>
</template>;
