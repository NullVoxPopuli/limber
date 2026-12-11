import { ExternalLink } from 'nvp.ui/external-link';
import { GitHubLogo } from 'nvp.ui/github-logo';

export const Footer = <template>
  <footer class="p-2 shadow grid w-full border-t">
    <nav class="gap-4 mx-auto flex">
      <ExternalLink href="https://github.com/nullvoxpopuli/limber">
        <span class="sm:inline hidden">GitHub</span>
        <span class="sm:hidden">
          <GitHubLogo />
          <span class="sr-only">GitHub</span>
        </span>
      </ExternalLink>
      <ExternalLink href="https://guides.emberjs.com/">
        Guides
      </ExternalLink>
      <ExternalLink href="https://api.emberjs.com">
        API Reference
      </ExternalLink>
      <ExternalLink href="http://new.emberjs.com">
        Blitz
      </ExternalLink>
    </nav>
  </footer>
</template>;
