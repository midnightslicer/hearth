# Changelog

Rails apps install `hearth.css` with the `hearth_ui` gem. They still copy
the files in `rails/`, so this is how they find out what to bring over.

## 0.3.0 (2026-12-23)

Smaller, better cached pages, and ready for Cloudflare.

- New: in production the gem takes the comments and spare whitespace out of
  every stylesheet Propshaft serves, the app's and Hearth Auth's included. No
  rule changes and there's nothing to set up. `hearth.css` goes from 13.5 KB
  to 8.5 KB gzipped (55 KB to 39 KB unpacked). Every stylesheet gets a new
  digest once. `config.hearth_ui.minify_css = false` turns it off.
- New: [`CLOUDFLARE.md`](CLOUDFLARE.md), how to put Cloudflare's proxy in front
  of an app.
- Bring over from `rails/`:
  - `lib/middleware/asset_cache_headers.rb` with its test, and
    `config/environments/production.rb.excerpt`: digested files are kept for
    a year, a missing one is never kept, and icons are kept an hour.
  - `config/deploy.yml.excerpt` (`forward_headers`, `bind_ips`,
    `TRUSTED_PROXIES`) and
    `test/integration/client_ip_test.rb`: behind Cloudflare, rate limits count
    each visitor rather than Cloudflare. Deploy it before turning the proxy on, and run
    `bin/kamal proxy reboot` before that deploy: it closes IPv6, which would
    otherwise be a way round the rate limits.
  - `controllers/lazy.js`, `bundles/` and `helpers/assets_helper.rb`: passkeys,
    the color picker, copy buttons and photo cropping are fetched only by pages
    that have them. It needs the build command in `rails/README.md`.

## 0.2.0 (2026-12-22)

- Reduced motion fades instead of snapping, in every app the same way (as
  Whereabouts did): entrances are fades, decoration keeps still, hovers and
  presses don't move things, the phone's tab bar fades away. No change for
  anyone who hasn't asked for less motion.
- Hearth no longer freezes an app's own animations, so an app needs a
  reduced-motion version of each. `HearthUi::ReducedMotion` (a test in each
  app; see the README) finds what's missing.
- `data-reduced-motion="own"` is gone: remove it from `<html>`.

## 0.1.0 (2026-12-22)

- Hearth is a gem, `hearth_ui`: the stylesheet moved from `css/hearth.css`
  to `app/assets/stylesheets/hearth.css`, and apps load it with
  `stylesheet_link_tag "hearth"` before `:app` instead of copying it into
  `application.css`. No rule changed.
- `<html data-reduced-motion="own">` turns off Hearth's reduced-motion
  freeze, for an app that fades or stills things itself.

## 2026-12-13

- One wide page column: `--shell` is 1440px (was 1040px), and form cards,
  lists, tables and `#error_explanation` fill it, so their edges line up.
  Only signed-out pages (no `.tab-bar` after `<main>`) keep a 520px form:
  `.container:not(:has(~ .tab-bar)) .form-card`. On phones `.form-card`
  no longer needs `max-width: none`. In your copy, delete `max-width` from
  `.form-card` and `#error_explanation`, add that rule, and remove any
  other cap on a whole form, list or section (keep them on small controls
  and text). Your layout must render the tab bar after `<main>`, only
  when signed in. Whereabouts, Wishlists and Wherewithal already have it.
- New `--card-min` (280px): every card grid uses
  `minmax(min(100%, var(--card-min)), 1fr)`, so cards line up from section
  to section (`.dashboard-grid` was 260px).
- `skills/hearth-init/`: a Claude Code skill that starts a new Hearth app,
  with the lessons from building the first three.

## 2026-12-10

- The account page: wrap its sections in `.account-page` (new, 40rem
  wide). Hearth Auth's account sections set no width of their own from
  0.3.1, so their cards line up with the text above them. They also gain
  an Email section (changing email, confirmed by a link to the new
  address); the guide says so.
- Sign-up asks "How you'll sign in": a passkey, a link we email you (no
  password or passkey at all), or a password (Hearth Auth 0.3.1). The
  guide and phrasebook say so; "Use a password instead" is gone.
- Sign-in, passkey and two-step styles moved to Hearth Auth's own
  stylesheet, which the gem ships: `.passkey-signin`, `.passkey-choice`,
  `.passkey-hint`, `.passkey-add`, `.code-input`, `.setup-steps`,
  `.qr-frame`, `.qr-code`, `.secret-key` and `.recovery-codes`. Delete them
  from the app's copy, and load the gem's after it:
  `stylesheet_link_tag "hearth_auth"`, in a tag of its own after `:app`
  (see `rails/views/layouts`).
  The `--qr-light` and `--qr-dark` colors stay here, with the theme.
- Hearth Auth 0.3.0 does first-run setup and invitation links too.
  `rails/` swaps its setup and invitation pages for Wishlists' parts of
  the gem's: `SetupController` and `InvitationsController` subclasses,
  `views/hearth_auth/` partials, and `config/` (the gem's settings and
  words). `application_controller.rb` includes `HearthAuth::SetupGate`
  instead of its own first-run gate.
- The guide's "How people sign in" describes the sign-in page as a choice:
  passkey, emailed link, password. Phrasebook: "Email me a sign-in link",
  "Sign in with a password", "Other ways to sign in". Sign-in links join
  the short list of email Hearth apps send.

## 2026-12-05

- Hearth is described as a design system in its own right, with
  Whereabouts, Wishlists and Wherewithal as the apps built with it.
- Sign-in moved to the [Hearth Auth](https://github.com/midnightslicer/hearth-auth)
  gem. The sign-in files are gone from `rails/`. `setup_controller.rb`, the
  setup and invitation views and `controllers/index.js` now use the gem.
  The invitation email template is gone too; the gem sends it.
- Icons: added Wherewithal's 10 (`wallet`, `refresh`, `chevron_left`,
  `chevron_right`, `landmark`, `receipt`, `percent`, `inbox`, `tag`,
  `transfer`), for 70 in all. Added `brand/icon-wherewithal.svg`.
- US spelling throughout ("color", "gray", "license", "centered"). In
  code, `GREY` became `GRAY` in `ColorTheme` and `hearth-theme.js`.
- Removed `sortable` and `snow` from `rails/javascript/controllers/index.js`;
  those controllers were never in the repo.

## 2026-12-04

- First version: the guide, stylesheet, specimen, brand assets and Rails
  reference files.
