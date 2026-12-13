# Lessons from building the Hearth apps

Distilled from the Claude Code chat histories of Hearth, Hearth Auth, Whereabouts,
Wishlists and Wherewithal (Nov–Dec 2026). Each lesson cost a correction once.

## How the user works

- **Plan first, build on "go".** New apps started with "prepare to build… don't run off
  building the app yet". "Don't do it yet, just answer questions" means exactly that.
- **One branch: `master`.** Never `main`. Worktrees and temporary branches are fine for parallel
  agents, but merge them into master and delete them when done.
- **Commit (and usually push) at tested checkpoints.** Don't leave a whole feature uncommitted.
  Check that no secrets (`.env*`, `config/*.key`, `storage/`) are staged.
- **"Push" means GitHub. "Ship it" / "make it live" means commit + push + `kamal deploy` +
  verify `/up`.** Never deploy otherwise: "commit and push as you go, just DO NOT GO LIVE."
- **Stay in your repo.** Don't edit, branch or push sibling apps, hearth or hearth-auth unless that
  message asks for it ("Stop messing with other apps!"). Say what they'd need instead.
- **Releases, not bare tags**, for versioned things, each with a changelog entry. An app's changelog
  entry covers every user-facing change since the last version (read `git log`).
- **The dev database is the user's.** Never `db:reset`, demo-load or run test scripts against it.
  Use a scratch DB on another port, and stop it afterwards.
- **Fixed dev ports per app** (3100, 3200, 3300…), set in `bin/dev`, written into AGENTS.md, and
  the dev `app_url` setting kept in step. Don't stop other apps' servers.
- When asked to "relinquish" or stop a dev server, stop only your own.
- The user tests on an Android phone (412px) and from a laptop over the tailnet
  (`tailscale serve` → https, `DEV_HOSTS`). Passkeys need https or localhost.

## Rules to write into AGENTS.md

- **Keep packages to a minimum: write it yourself.** No new gem or npm package without the go-ahead,
  backed by evidence: what it does that we can't reasonably write, its dependencies, release history
  and open issues, *checked, not guessed*. ("You can have rrule, but no icalendar. Write it yourself.")
  Web Push is hand-written on OpenSSL. There's no image library and no WebAuthn gem.
- **Never make up an external API.** Find each endpoint in the provider's reference first.
- **Every input keeps its draft** through refreshes (`keep_draft` controller on `<body>`).
  Timers and morph refreshes used to wipe half-typed notes.
- **Check at phone width** (360/412px) before calling any page done.
- **Quiet buttons for rare actions** (`btn btn-quiet btn-small` with icon + label, like "+ Cash").
  Primary, bold or icon-only buttons are for everyday actions only.
- **No browser `confirm()` pop-ups or browser notifications for app events.** Use the app's own
  toasts and inline confirmations. A delete that pops a dialog and then appears to do nothing
  was reported as a bug.
- **Scope everything to the current group. Other groups' things are 404s.** Changing an id in the
  URL must never reach someone else's data (the security sweep checked this first).
- **One wide page column.** Every block (form cards, lists, tables, error boxes) fills it, and card
  grids share `--card-min`. Signed-out pages keep a compact form. The user dislikes ragged widths and
  unused desktop space.

## Product taste

- Sign-in must be as easy as possible: passkey first (Face ID on iPhone), an emailed link for
  people who find passwords hard, then a password. Hearth Auth handles all of it, so keep sign-in
  changes in the gem.
- Profiles: first name required, last name optional. Show the last name only where it's needed.
- Make whole cards clickable, not just their text. "Done" goes back where you came from.
- Mobile: no drag-and-drop where it fights scrolling. Use a tap-to-open drawer, and keep drag for desktop.
- Avoid page jumps, flicker and full reloads. Use Turbo morph with `scroll: :preserve`, and no layout shift.
- Name people kindly: never single out a family member in a placeholder or example.
- Fun is welcome when it's opt-in (Wishlists' admin-only Christmas mode).
- Email: only invitations, sign-in links, resets, email-change notices and the admin test email.
  Use inline-styled wrapper tables so the footer isn't clipped. For Resend SMTP: port 465 with TLS.
- Getting started: an admin checklist (set up SMTP before inviting family) helps first-run setup.

## Gotchas already solved

- `gem "json", "< 3"` on Ruby 4 (ActiveSupport 8.1 cookie decoding).
- Keep `app/assets/builds/.keep` in git, or the Docker build's `assets:precompile` misses the esbuild output (500).
- `entrypoint.sh` creates `storage/.secret_key_base`, and `config/application.rb` reads it too,
  so `kamal app exec --reuse` processes boot with the same secret.
- Use Kamal aliases: `setup-code`, `console`, `logs`, `backup`. Run them with `source .env.kamal` first. If
  `bin/kamal` can't find bundler, run it through `mise exec`.
- Brave caches 301s hard. If a domain once redirected elsewhere, clear that site's data only.
- Images need `image_processing`, or `config.active_storage.variant_processor = :disabled`. Hearth apps
  shrink photos in the browser instead.
- Turbo morph leaves copies of `data-turbo-permanent` elements behind (Wishlists'
  `keepPermanentElementsSingle` in application.js fixes it).
