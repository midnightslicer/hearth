# Rails building blocks

The Rails side of Hearth: the files every Hearth app starts from. They
come from Wishlists (`oklch.js` comes from Whereabouts), so they still
mention its models and routes (`space`, `current_space`, `AppSettings`,
`wishes_path`). Copy what you need and rename those to fit your app.

Sign-in, first-run setup and invitations are not here. They're in the
[Hearth Auth](https://github.com/midnightslicer/hearth-auth) gem, which
these files expect to be installed; the files here are only the app's own
parts of them.

| Folder | Files |
| --- | --- |
| `views/layouts/` | `application` (head metas, theme tokens, nav, toasts, tab bar), `_nav` (brand, links, account menu), `_tab_bar`, `mailer` (HTML and text) |
| `helpers/` | `icons_helper` (`icon`, `icon_label`, `flash_message`), `theme_helper` (`theme_tokens_tag`, `theme_surface`), `application_helper` (`person_avatar`, `initials`, `contrast_color`, `money`, `possessive`, `nav_pages`, `birthday_hint`), `assets_helper` (`app_script_tags`, `script_preload_tag`: the script tags for a split bundle) |
| `models/` | `color_theme.rb` (personal color theming in OKLCH), `concerns/small_photo.rb` (one way to give a model a photo) |
| `controllers/` | `application_controller.rb` (supported browsers, Hearth Auth's first-run gate, 404s), `setup_controller.rb` and `invitations_controller.rb` (subclasses of Hearth Auth's: the family's space the first account makes and new people join, and restoring a backup) |
| `views/` | the color picker, the photo picker, form errors; `hearth_auth/`, the app's parts of Hearth Auth's pages (the family name and backup restore on setup, the color on sign-up, the invitation intro, the "already signed in" page and the invitation email) |
| `lib/middleware/`, `test/` | `asset_cache_headers.rb` (digested files are kept for good, a missing one never is), and tests of that and of whose address the rate limits see (`client_ip_test.rb`) |
| `config/` | `environments/production.rb.excerpt` and `deploy.yml.excerpt` (caching and Cloudflare: merge them into the app's own files), `initializers/hearth_auth.rb` (Hearth Auth's settings: app name, email, sign-up fields) and `locales/hearth_auth.en.yml` (its words, where the app says them differently) |
| `javascript/` | `application.js` (Turbo morph-into-preview, cache clearing on sign-out), Stimulus controllers (`menu`, `toast`, `tab_bar`, `color_picker`, `clipboard`, `photo_upload`), `lib/oklch.js`; `controllers/index.js` registers the ones every page needs, `controllers/lazy.js` fetches the rest (`bundles/account.js`, with Hearth Auth's passkey controllers, and `bundles/photo.js`) when a page has one |

### JavaScript in pieces

`lazy.js` needs esbuild to split the bundle, and Propshaft to leave the
pieces' names alone (that's what `.digested` is for). In `package.json`:

```json
"build": "rm -f app/assets/builds/*.js app/assets/builds/*.map && NODE_PATH=\"$(bundle info --path hearth_auth)/app/javascript:$PWD/node_modules\" esbuild app/javascript/*.* --bundle --splitting --chunk-names=[name]-[hash].digested --minify --format=esm --outdir=app/assets/builds --public-path=/assets"
```

and in `Procfile.dev`, `js: npm run build -- --sourcemap --watch=forever`, so
source maps are only made in development.

### Caching

`lib/middleware` is loaded by `production.rb` itself, before autoloading, so
leave it out of `autoload_lib`:
`config.autoload_lib(ignore: %w[assets tasks middleware])`. What to turn on at
Cloudflare is in [`../CLOUDFLARE.md`](../CLOUDFLARE.md).

`nav_pages` in `application_helper.rb` lists Wishlists' pages as an
example; put your own app's three or four there. `IconsHelper::ICONS` has
Wishlists' icons only. [`../brand/icons.json`](../brand/icons.json) has
all 70.
