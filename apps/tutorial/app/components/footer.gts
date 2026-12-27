import { ExternalLink } from 'nvp.ui/external-link';
import { GitHubLogo } from 'nvp.ui/github-logo';

export const Footer = <template>
  <footer class="tutorial__footer">
    <nav>
      <ExternalLink href="https://github.com/nullvoxpopuli/limber">
        <span class="tutorial__footer__long">GitHub</span>
        <span class="tutorial__footer__short">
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

  <style>
    .tutorial__footer {
      display: grid;
      width: 100%;
      padding: 0.5rem;
      border-top-width: 1px;
      box-shadow:
        0 1px 3px 0 rgb(0 0 0 / 10%),
        0 1px 2px -1px rgb(0 0 0 / 10%);

      nav {
        display: flex;
        gap: 1rem;
        margin-inline: auto;
      }
    }

    .tutorial__footer__long {
      display: none;
    }

    @media (min-width: 640px) {
      .tutorial__footer__long {
        display: inline;
      }

      .tutorial__footer__short {
        display: none;
      }
    }
  </style>
</template>;
