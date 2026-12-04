# AGENTS.md

Guide for AI assistants and humans working in this repo.

## What this is

**<App name>**: <one paragraph: what it does, for whom>. Built in the
**Hearth** style (see the Hearth design system's `HEARTH.md`): private,
invite-only, small, plain CSS, friendly language.

Stack: Rails 8.1, SQLite, propshaft (raw CSS, no framework), esbuild via
jsbundling, Turbo + Stimulus, Devise + hand-rolled WebAuthn/TOTP in `lib/`,
Solid Queue/Cache, Puma behind Thruster, Docker + Kamal.

## The one rule

<The thing this app must never get wrong, e.g. Wishlists' surprise rule:
"nothing the owner of a wish can see may depend on its purchases". Name
the test that guards it.>

## Hearth rules (don't break these)

- **Tokens only.** Every colour comes from a custom property on `:root`;
  light and dark differ only in token values inside
  `@media (prefers-color-scheme: dark)`. Never hard-code a hex elsewhere.
  Per-person colour is `--user-color` / `--user-fg` and `ColorTheme`.
- **Reuse the class vocabulary** in `app/assets/stylesheets/application.css`
  (shell, `form-card`, `btn-*`, `person-card`, `status-chip`, `empty-state`,
  …). Don't invent near-duplicates.
- **Icons**: `icon(:name)` / `icon_label(:name, "Text")`; add Lucide paths to
  `IconsHelper::ICONS`.
- **Motion**: `--ease-spring`, `--ease-out`, `--fast`, `--medium`;
  entrances use fill-mode `backwards`; hover movement only inside
  `(hover: hover)`; reduced motion respected.
- **Voice**: say what will happen ("Take it off my list"), say what
  happened by name ("Added Socks to your list."), "Never mind" not Cancel,
  errors say what didn't change. No jargon.
- **Accounts by invitation only** (Devise `:registerable` off). First run is
  `/setup` behind a setup code. Passkeys first, passwords, optional TOTP
  with recovery codes. Never sign anyone in before the two-step check.
- **Scope everything** to the current family; other families' things are
  404s. Never interpolate user text into HTML strings.
- **Private**: `noindex`, `robots.txt` disallows all,
  `referrer same-origin`, outbound links `rel=noreferrer`. Email only for
  invitations, resets and tests.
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
