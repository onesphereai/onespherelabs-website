# OneSphere Labs website

Static HTML, CSS and JavaScript with no build step. The repository root is the web root, but only the paths listed in `scripts/deploy.sh` are deployed.

- `css/site.css` holds the site styles, built on the design tokens.
- `brand/` is copied from the [design system](https://github.com/onesphereai/designsystem): `tokens.css`, `components.css` (its `components/bundle.css`), the font, logos and icons. Change those there first, then copy them here.
- The header and footer are repeated in each page, so change them in every page.

To preview locally, run `python3 -m http.server 8000` and open http://localhost:8000.

To deploy, see [docs/deploy.md](docs/deploy.md). Merging does not deploy.
