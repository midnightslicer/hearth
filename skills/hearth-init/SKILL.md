---
name: hearth-init
description: Start a new Hearth app, a small private invite-only Rails 8.1 app for a household, in ~/Work/hearth-suite/<name>, built the way Whereabouts, Wishlists, Wherewithal and Whodunit were. It runs on the Hearth design system (hearth.css, the rails/ building blocks) and the Hearth Auth gem, with Kamal deploys. Use when the user says /hearth-init or asks to start, scaffold or begin a new Hearth app. It interviews first and builds only after the user says go.
---

# /hearth-init: start a new Hearth app

A Hearth app is a small, private, invite-only Rails app a household runs for
itself: calm, phone-first, plain words, one color per person. Its siblings
live in `~/Work/hearth-suite/`:

| Folder | What it is | Dev port |
| --- | --- | --- |
| `hearth/` | The design system: `HEARTH.md` (the guide), the `hearth_ui` gem that serves `hearth.css`, `rails/` building blocks, `brand/`, `AGENTS-template.md` | none |
| `hearth-auth/` | The sign-in gem (passkeys, emailed links, passwords, TOTP, `/setup`, invitations) | none |
| `whereabouts/` | Family status board, with a yearly Wrapped. Has PWA, Web Push and live updates | 3100 |
| `wishlists/` | Family wishlists. The leanest app: no PWA, push or live updates. **Best template** | 3200 |
| `wherewithal/` | Budgeting on the Mercury and Plaid APIs. Has PWA and push | 3300 |
| `whodunit/` | Runs Werewolf and Mafia games around a table. No PWA or push | 3400 |

`bin/suite` (in `hearth/bin/`) checks, updates, pushes and deploys all the apps at
once. It finds any app whose Gemfile pins `hearth_ui` or `hearth_auth`, so a new
one needs no registering.

Lessons from building those apps are in `references/lessons.md` next to
this file. Read it before Phase 2. If `~/Work/hearth-suite/chat-histories/`
exists, it holds the full chat histories behind those decisions.

## Phase 0: Load context (don't skip)

Read these before you talk to the user, so your questions are informed:

1. `hearth/HEARTH.md`: at least §1 Principles, §2 Voice, §9–§12, §13 Don'ts and §14 Starting a new Hearth app.
2. `hearth/rails/README.md` and `hearth/AGENTS-template.md`.
3. `hearth-auth/README.md` (Install, Configure, Setup, Invitations).
4. The newest hearth-auth release: `git -C ~/Work/hearth-suite/hearth-auth tag --sort=-v:refname | head -1`.
   Use that tag in the Gemfile.
5. `wishlists/AGENTS.md`, skimmed, to see what a finished app's guide looks like.
6. Taken dev ports: `grep -h 'PORT:-' ~/Work/hearth-suite/*/bin/dev`. The new app gets the next free
   hundred (3500, 3600…).
7. `hearth/CHANGELOG.md` and the top of `hearth-auth/CHANGELOG.md`: what the newest releases
   ask of an app, which the template app may not do yet.

## Phase 1: Interview, then wait for "go"

The user starts apps with "prepare to build… don't run off building the app
yet." So ask, propose a plan, and **build nothing until they approve it.**
Use AskUserQuestion for the multiple-choice items, and plain conversation for
the open-ended ones. The user often dictates long requests. Pull the
answers out of what they've already said, and only ask about the gaps.

Ask about:

1. **Name.** The siblings are one plain English word (Whereabouts, Wishlists,
   Wherewithal). If the user has no name, offer 3–4 in that spirit, but the user picks.
   Derive `slug` (folder, repo, Kamal service) and the module name (e.g. `WishlistsApp`).
2. **What it does, and the problem it solves.** Ask for a real story ("every year it's
   'Where is her list again?'"), and who uses it (ages, phones vs desktop).
3. **The group people join.** In Wishlists it's a space, in Whereabouts a household, in Wherewithal a budget.
   Can a person belong to one group or several? Who can invite (organizer/admin)?
   Are there limits that stop runaway invites (Wherewithal: 5 budgets per invited person, 20 people per budget)?
4. **The one rule.** The thing this app must never get wrong. In Wishlists it's "the owner of a
   wish never sees its purchases". Each app has a test that guards its rule.
5. **Extras. Default is none.** PWA install? Web Push? Live updates
   (Action Cable/solid_cable)? Photos? Only add what the app really needs.
6. **Outside services.** E.g. Mercury in Wherewithal. Never make up an API: fetch the provider's
   docs and cite endpoints. Tests use a fake transport, never the network.
7. **Deploy target** (can wait until later): domain and server. Kamal reads both from
   `.env.kamal` and never hard-codes them. The sibling apps' `.env.kamal` (ignored by git) shows
   where they went. Confirm before assuming the same server.

Then give a short plan: the models, the 3–4 pages in the tab bar
(`nav_pages`), what's left out, the one rule and its test, and the dev port.
**Wait for approval.**

## Phase 2: Scaffold

Work in `~/Work/hearth-suite/<slug>`. Ruby comes from mise (system Ruby is older):
prefix Ruby commands with `mise exec ruby@4.0.10 --` unless `.ruby-version`
already makes `mise` pick it up. Match the siblings' `.ruby-version`
(`ruby-4.0.10`) and `.node-version` (`26.12.0`). Check those files, and use what
the newest sibling has if it differs.

1. **rails new**
   ```sh
   cd ~/Work/hearth-suite
   mise exec ruby@4.0.10 -- rails new <slug> -d sqlite3 -a propshaft -j esbuild \
     --skip-action-text --skip-action-mailbox --skip-git
   cd <slug> && git init -b master
   ```
   Then trim `config/application.rb` to explicit railties the way Wishlists does
   (drop `action_cable/engine` unless live updates were chosen), and add the
   `storage/.secret_key_base` reader under `Bundler.require` (copy it from Wishlists).

2. **Gemfile.** Start from `wishlists/Gemfile`, and keep it that small:
   - `gem "json", "< 3"` (Ruby 4's json 3 breaks ActiveSupport 8.1 cookie decoding)
   - `gem "hearth_ui", github: "midnightslicer/hearth", tag: "<newest tag>"`
   - `gem "hearth_auth", github: "midnightslicer/hearth-auth", tag: "<newest tag>"`
   - solid_cache, solid_queue, kamal, thruster, rubyzip (backups), letter_opener (dev)
   - **No other gems without the user's go-ahead** (see lessons: minimize dependencies).
   - Leave out solid_cable/web-push etc. unless the user chose those extras.

3. **Stylesheet.** `hearth.css` comes from the `hearth_ui` gem: the layout loads
   `stylesheet_link_tag "hearth"` before `:app`, and `application.css` starts out
   empty but for a comment. Put only this app's own styles there. If a sibling's
   `application.css` has a rule every app should have, tell the user it belongs
   in the gem. Don't edit the hearth repo unless asked. Copy a sibling's
   `test/reduced_motion_test.rb`: anything new that moves needs a fade.

4. **Rails building blocks** (`hearth/rails/` → the app; see its README):
   helpers, `models/color_theme.rb`, layouts (application, `_nav`, `_tab_bar`, mailer html+txt),
   shared views (color picker, form errors, and the photo picker only if photos),
   `javascript/` (application.js, controllers, `lib/oklch.js`), `controllers/application_controller.rb`,
   `setup_controller.rb`, `invitations_controller.rb`, `views/hearth_auth/**`, the hearth_auth
   initializer and locale. **Rename Wishlists' nouns** (`space`, `current_space`,
   `wishes_path`, `AppSettings`…) to this app's. `grep -rn -i 'wish\|space' app config` after.
   Register every Stimulus controller by hand: the ones every page needs in `controllers/index.js`,
   the rest in `bundles/` through `controllers/lazy.js`. Hearth Auth's `registerHearthAuth` is already
   called in `bundles/account.js`, so don't call it from `index.js` too, whatever the template app does.
   Drop `bundles/photo.js` and its `lazy.js` group if there are no photos.

5. **keep_draft controller.** Copy `whereabouts/app/javascript/controllers/keep_draft_controller.js`
   and wire it on `<body>` the way Whereabouts' layout does. Morph refreshes otherwise wipe
   half-typed fields. Every user input must keep its draft.

6. **Hearth Auth.** Follow its README: `devise:install`, `hearth_auth:install`,
   `db:encryption:init`, `include HearthAuth::Authenticatable` on User,
   `include HearthAuth::SetupGate` in ApplicationController, `hearth_auth_routes controllers: { setup: "setup", invitations: "invitations" }`,
   the `package.json` build script and `Procfile.dev` line from `hearth/rails/README.md` → "JavaScript in pieces"
   (code splitting; its `NODE_PATH` finds the gem's JavaScript),
   and `stylesheet_link_tag "hearth_auth"` after `:app`. Profile fields: optional first name
   and last name (users fill names in inconsistently; show the last name only where needed),
   plus `color`. List the filters that call `current_user` in `skip_before_password_sign_in`.
   Count email as enabled in development (letter_opener).

7. **App basics, copied from Wishlists and renamed:**
   - Admin: settings (app name, `app_url`, SMTP encrypted), users, invitations, backups.
   - Backups: `lib/tasks/backup.rake`, Admin > Backup, restore on `/setup` and over everything (typed `RESTORE`).
   - A version number from day one: `AppVersion::CURRENT = "1.0"` and `config/changelog.yml`, with the
     version shown at the foot of the account page and "What's new" opening once after an update, as in Whereabouts.
     Every later update that people will notice bumps it.
   - Privacy defaults: `noindex` meta, `robots.txt` disallow all, `referrer same-origin`,
     404 (never 403) for other groups' records.

8. **Run and deploy files, copied from Wishlists and renamed:** `bin/dev` (with `export PORT="${PORT:-<port>}"`),
   `Procfile.dev`, `config/puma.rb`, `entrypoint.sh`, `Dockerfile`, `compose.yml`,
   `config/deploy.yml` (env only: `DEPLOY_SERVER`, `DEPLOY_DOMAIN`, `KAMAL_REGISTRY_*`),
   `.env.kamal.example`, `.gitignore` (ignores `/.env*` and `.env.kamal`; keeps
   `app/assets/builds/.keep`, or production 500s on a missing JS bundle), `bin/ci`, `config/ci.rb`.
   `DEV_HOSTS` support in `config/environments/development.rb`, for a phone or laptop on the LAN or tailnet.

   Follow "Speed and caching" in `references/lessons.md`. The pieces are in `hearth/rails/`: the
   `AssetCacheHeaders` middleware, the `production.rb` and `deploy.yml` excerpts, and their tests.
   Going behind Cloudflare is `hearth/CLOUDFLARE.md`; don't turn anything on there without the user.

9. **Docs.**
   - `AGENTS.md` from `hearth/AGENTS-template.md`, filled in: what it is, **the one rule + its test**,
     Hearth rules, what's deliberately left out, the dev port ("always runs on http://localhost:<port>"),
     and a Conventions section with the rules in `references/lessons.md` → "Rules to write into AGENTS.md".
   - `CLAUDE.md` with only: `See AGENTS.md for guidance on working in this repo.`
   - `README.md` (what it is, run it, deploy with Compose or Kamal, the setup code) and an MIT `LICENSE`.
   - App icon: copy `hearth/brand/icon.svg`, give it the app's glyph, render the PNGs,
     and add `icon-<slug>.svg` to the list of changes to suggest for hearth's `brand/`. Don't edit hearth unasked.

10. **First feature pages.** Build the planned pages using only Hearth's class vocabulary
    (HEARTH.md §5) and its voice (§2: "Never mind" not Cancel, flashes name the thing,
    empty states say what to do). Write the one-rule integration test before calling it done.

## Phase 3: Check it works

- `bin/rails db:prepare && bin/rails test && bin/ci`. All green.
- Start `bin/dev` in the background on the app's port. Open **http://localhost:<port>**
  (not 127.0.0.1, or passkeys fail). Walk `/setup` with Claude in Chrome: setup code,
  first admin with a password, the color, landing on the home page, making an invitation
  and joining from it.
- Check light and dark, reduced motion, keyboard only, and **phone width**. `resize_window` can't
  go narrow enough: open a same-origin page, replace its body with a 360px and a 412px iframe
  of the page, and check that `scrollWidth` equals the width and nothing overflows.
- Count each main page's queries with realistic data, fix any N+1, and add a query-count test.
- No console errors. For throwaway test data, use a scratch DB
  (`DATABASE_URL=sqlite3:<scratchpad>/x.sqlite3`) on another port. The dev DB becomes the
  user's own, so never reset it once they've signed in.

## Phase 4: Hand over

- Commit on `master` (the only branch), with the attribution line the system gives you. Commit at
  each tested checkpoint along the way too, so there's something to roll back to, and push those
  once the GitHub repo exists.
- **Ask** before creating the GitHub repo. Earlier apps were public under `midnightslicer`
  with an MIT license: `gh repo create midnightslicer/<slug> --public --source . --push`.
  Then make sure GitHub's default branch is `master`.
- Do **not** deploy. Going live (`source .env.kamal && bin/kamal setup`/`deploy`) happens only
  when the user says "ship it" / "make it live", and it means Kamal deploying the current `master`.
- Leave the dev server running and tell the user the URL, the setup code
  (`bin/rails setup:code`), and how to reach it from the tailnet if they want that.
- Offer to save a project memory for the new app (port, one rule, extras left out).
