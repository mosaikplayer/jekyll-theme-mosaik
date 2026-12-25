# jekyll-theme-mosaik

A Jekyll theme for the landing page of an app: a home page with screenshots, documentation, a support page, and plain pages such as Imprint and Privacy.

- Static: no transitions or animations. The top bar stays at the top of the window; nothing else moves or follows the scroll position.
- Light and dark mode with a toggle; the choice is kept in the `localStorage` key `theme`.
- One or several languages, each with its own pages, and a language menu in the top bar and in the footer; a choice there is kept in the `localStorage` key `language`. Nothing else is stored.
- Self-contained: system fonts, no requests to other hosts, no cookies, no framework, no Node build.
- Works without JavaScript: the site follows the system setting, and every tab and language stays reachable.
- Builds with GitHub Pages' own Jekyll (3.10, Liquid 4.0.4).

## Use it

In the site's `_config.yml`:

```yaml
remote_theme: mosaikplayer/jekyll-theme-mosaik@<commit>
plugins:
  - jekyll-remote-theme
  - jekyll-sitemap
permalink: pretty
defaults:
  - scope: { path: "" }
    values: { layout: page }
```

Pin the theme to a commit. The theme contributes `_layouts/`, `_includes/theme/` and `assets/theme/`. A file at the same path in the site replaces the theme's file. Everything else in this repository (`demo/`, `_config.yml`) is the demo site and never reaches a site that uses the theme.

## Configuration

### `_config.yml`

| Key | Type | Example | Notes |
| --- | --- | --- | --- |
| `url` | string | `https://example.com` | needed for canonical, social image and sitemap; GitHub Pages supplies it when unset |
| `baseurl` | string | `""` or `/project` | GitHub Pages supplies it when unset |
| `permalink` | string | `pretty` | the theme assumes folder-style URLs |
| `title` | string | `Appname` | app name in the bar, titles, footer |
| `tagline` | string | `…` | home title and hero default |
| `description` | string | `…` | default meta description |
| `lang` | string | `en` | default `<html lang>` |
| `languages` | list of `code`, `name`, `prefix`, `old_anchor` | see [Several languages](#several-languages) | optional; the language menu, in this order |
| `copyright` | string | `Jane Doe` | holder in the footer; default `title` |
| `brand.logo` | path | `/assets/site/logo.png` | optional; square logo, bar and hero |
| `brand.logo_dark` | path | `/assets/site/logo-dark.png` | optional dark variant |
| `brand.favicon` | path | `/assets/site/favicon.png` | optional |
| `brand.apple_touch_icon` | path | `/assets/site/apple-touch-icon.png` | optional, 180 × 180 |
| `brand.social_image` | path | `/assets/site/social.png` | optional, 1200 × 630 |
| `app_store.url` | URL | `https://apps.apple.com/app/id…` | no badge without it |
| `app_store.badge_light` | path | `/assets/site/badge-black.svg` | shown in light mode; your own copy of the artwork |
| `app_store.badge_dark` | path | `/assets/site/badge-white.svg` | shown in dark mode; default `badge_light` |
| `app_store.badge_width`, `app_store.badge_height` | integers | `120`, `40` | pixel size of the badge file |
| `app_store.label` | string | `Download on the App Store` | alt text |
| `extra_css` | list of paths | `[/assets/site/site.css]` | loaded after the theme, to override tokens |
| `noindex` | boolean | `true` | robots noindex on every page |
| `strings.*` | strings | see below | interface texts |

Interface texts and their defaults: `strings.skip` "Skip to content", `strings.menu` "Menu", `strings.main_nav` "Main", `strings.footer_nav` "Footer", `strings.dark_mode` "Dark mode", `strings.docs_nav` "Documentation", `strings.docs_menu` "Documentation pages", `strings.pager` "Previous and next page", `strings.previous` "Previous", `strings.next` "Next", `strings.home` "Back to the home page", `strings.language` "Language". A site with several languages keeps them in `_data/strings.yml` instead.

To override a color in both modes, write the light value on `:root` and the dark value in both dark selectors:

```css
:root { --color-accent: #0A5FB4; }
@media (prefers-color-scheme: dark) {
  :root:not([data-theme="light"]) { --color-accent: #6CB4FF; }
}
:root[data-theme="dark"] { --color-accent: #6CB4FF; }
```

### `_data/navigation.yml`

```yaml
main:                                  # the tabs; also the first footer links
  - { id: features, title: Features,      url: / }
  - { id: docs,     title: Documentation, url: /docs/ }
  - { id: support,  title: Support,       url: /support/ }
footer:                                # footer only
  - { title: Imprint, url: /imprint/ }
  - { title: Privacy, url: /privacy/ }
```

### `_data/docs.yml`

```yaml
- title: Basics            # optional group heading
  items:
    - { title: Overview, url: /docs/ }
    - { title: Setup,    url: /docs/setup/ }
```

The order here is the order of the documentation navigation and of the previous and next links.

### Several languages

Every language has its own pages: one language at the root, each other one in a folder with the same file names, for example `support.md` and `de/support.md`.

```yaml
# _config.yml
lang: en
languages:                             # the order of the menu
  - { code: de, name: Deutsch, prefix: /de, old_anchor: deutsch }
  - { code: en, name: English, prefix: "" }
defaults:
  - scope: { path: "" }
    values: { layout: page }
  - scope: { path: de }
    values: { lang: de }
```

- **Links in the pages** name the folder: `/de/support/` on a German page. The navigation, the logo and the pager add it themselves.
- **Titles in `_data/navigation.yml` and `_data/docs.yml`:** `title` is the language at the root, `titles` holds the others: `{ title: Privacy, url: /privacy/, titles: { de: Datenschutz } }`. This also works for the headings of the documentation groups. Addresses are written without a folder and must be pages of the site.
- **Interface texts** are in `_data/strings.yml`, one map per language code with the keys of `strings`, and also `tagline`, `description` and `app_store_label`.
- **The menu** is an icon in the top bar and the last entry of the footer. It opens the same page in the other language, or that language's home page if there is no such page. The head links the versions of a page with `hreflang`.
- **First visit:** only the home page at the root chooses: the language picked in the menu before, else the first language of the browser that the site has. A code with a region, such as `pt-BR`, also serves browsers set to another region of that language, as long as no other entry fits better. It stays when the visitor comes from another page of the site. Every other address opens in its own language.
- **`old_anchor`** is for a site whose languages were parts of one page before: `/privacy/#deutsch` then opens `/de/privacy/`. The home page has no such links, because it chooses by itself.
- **Unknown addresses:** GitHub Pages shows `/404.html` for every folder. Below `/de/` that page opens the page of the folder with `layout: error`, for example `de/404.md` with `permalink: /de/404/` and `sitemap: false`.

### Front matter

| Key | Layouts | Type | Notes |
| --- | --- | --- | --- |
| `layout` | all | string | `home`, `docs`, `support`, `page`, `error` |
| `title` | all | string | h1, `<title>`, social title |
| `description` | all | string | meta description; lead in `docs` and `support` |
| `lang` | all | string | overrides `lang` of the site |
| `nav` | all | string | `id` of the tab to mark, for pages outside the tab's path |
| `heading` | docs, support, page | boolean | `false`: the layout writes no h1 |
| `noindex` | all | boolean | |
| `image` | all | path | social image for this page |
| `sitemap` | all | boolean | `false` keeps the page out of the sitemap |
| `hero.icon` | home | boolean | show `brand.logo` above the headline; default false |
| `hero.headline` | home | string | the page's h1; default `title` of the site |
| `hero.tagline` | home | string | default `tagline` of the site |
| `hero.badge` | home | boolean | `false` hides the App Store badge |
| `hero.cta` | home | map `label`, `url` | optional button |
| `hero.note` | home | string | small muted line |
| `hero.screenshots` | home | list of screenshots | at most 3 |
| `features` | home | list of `title`, `text` (Markdown), `screenshot` | rows of text beside a screenshot |
| `grid` | home | `title`, `lead`, `items` (list of `title`, `text`) | grid of small features |
| `faq` | home, support | list of `q`, `a` (Markdown) | |
| `faq_title` | home, support | string | heading above the questions |

A screenshot is a map: `light` (path), `dark` (path, optional), `alt`, `width` and `height` (pixel size of the file), `frame` (`false` for a picture that already shows a device).

In Markdown, a note is a paragraph followed by `{: .note}` or `{: .note .warning}`. A screenshot inside a page: `{% include theme/screenshot.html shot=page.shot %}`.

The 404 page is a page of the site with `permalink: /404.html` and `layout: error`.

## Develop

Needs Ruby 3.3.

```bash
bundle install
```

```bash
bundle exec jekyll serve
```

```bash
bundle exec jekyll serve --baseurl /jekyll-theme-mosaik
```

```bash
bundle exec jekyll build && scripts/check.sh
```

`scripts/check.sh <folder>` checks another built site. With `ALL_LANGUAGES=1` every page must exist in every language.

Templates use only what Liquid 4.0.4 and Jekyll 3.10 offer; `scripts/check.sh` rejects newer features. References: <https://jekyllrb.com/docs/liquid/>, <https://shopify.github.io/liquid/>.

## License

MIT. The demo images are placeholders drawn for this repository.
