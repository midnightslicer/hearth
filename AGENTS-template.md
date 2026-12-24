# AGENTS.md

Guide for AI assistants and humans working in this repo.

## What this is

**<App name>**: <one paragraph: what it does, for whom>. Built in the
**Hearth** design system (https://github.com/midnightslicer/hearth, read
`HEARTH.md` there): private, invite-only, small, plain CSS, friendly language.
Sign-in comes from the Hearth Auth gem
(https://github.com/midnightslicer/hearth-auth): change sign-in there, not
in this app, unless it's only about this app.

Stack: Rails 8.1, SQLite, propshaft (raw CSS, no framework), esbuild via
jsbundling, Turbo + Stimulus, Hearth Auth (Devise, passkeys, TOTP),
Solid Queue/Cache, Puma behind Thruster, Docker + Kamal.

## The one rule

<The thing this app must never get wrong, e.g. Wishlists' surprise rule:
"nothing the owner of a wish can see may depend on its purchases". Name
the test that guards it.>

## Hearth rules (don't break these)

- **Tokens only.** Every color comes from a custom property on `:root`;
  light and dark differ only in token values inside
  `@media (prefers-color-scheme: dark)`. Never hard-code a hex elsewhere.
  Per-person color is `--user-color` / `--user-fg` and `ColorTheme`.
- **Reuse the class vocabulary** in `hearth.css`, from the `hearth_ui` gem
  (shell, `form-card`, `btn-*`, `person-card`, `status-chip`, `empty-state`,
  …). Don't invent near-duplicates. `app/assets/stylesheets/application.css`
  holds only this app's own styles and loads after it. A change every Hearth
  app should have goes in the gem (github.com/midnightslicer/hearth).
- **Icons**: `icon(:name)` / `icon_label(:name, "Text")`; add Lucide paths to
  `IconsHelper::ICONS`.
- **Motion**: `--ease-spring`, `--ease-out`, `--fast`, `--medium`;
  entrances use fill-mode `backwards`; hover movement only inside
  `(hover: hover)`. Everything that moves has a reduced-motion version (a
  fade, or still), at the end of `application.css`; `ReducedMotionTest`
  finds what's missing.
- **Voice**: say what will happen ("Take it off my list"), say what
  happened by name ("Added Socks to your list."), "Never mind" not Cancel,
  errors say what didn't change. No jargon.
- **Accounts by invitation only** (Devise `:registerable` off). First run is
  `/setup` behind a setup code. Sign in with a passkey, an emailed link or a
  password; optional TOTP with recovery codes. Never sign anyone in before the two-step check.
- **Scope everything** to the current family; other families' things are
  404s. Never interpolate user text into HTML strings.
- **Private**: `noindex`, `robots.txt` disallows all,
  `referrer same-origin`, outbound links `rel=noreferrer`. Email only for
  invitations, sign-in links, resets and tests.
- **Caching**: signed-in pages, JSON and photos are never `public`, and a
  page with a token, code or secret is `no-store`. Only digested files under
  `/assets` are kept for good (`AssetCacheHeaders`). A cached fragment's key
  names everything it depends on, the viewer included. A controller only a
  page or two needs goes in `app/javascript/bundles`, not `index.js`.
- No CSS framework, web fonts, icon fonts or third-party scripts.
  <List anything else deliberately left out, e.g. "no PWA, push or live updates".>

## Running locally

```sh
bin/rails db:prepare
bin/dev
```

## Testing

```sh
bin/rails test
bin/ci
```
