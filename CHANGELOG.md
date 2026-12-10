# Changelog

Apps copy Hearth's files rather than install them, so this is how they find
out what to bring over.

## 2026-12-10

- `.email-signin` and `.or-divider`: Hearth Auth's "Email me a sign-in
  link" under the password form, set off by a centered "or" between two
  rules. Copy the block after `.passkey-add` into the app.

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
