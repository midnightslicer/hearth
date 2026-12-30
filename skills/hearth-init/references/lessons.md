# Lessons from building the Hearth apps

Distilled from the Claude Code chat histories of Hearth, Hearth Auth, Whereabouts,
Wishlists, Wherewithal and Whodunit (Nov–Dec 2026). Each lesson cost a correction once.

## How the user works

- **Plan first, build on "go".** New apps started with "prepare to build… don't run off
  building the app yet". "Don't do it yet, just answer questions" means exactly that.
- **American English** everywhere: spelling and wording, in what people read and in comments,
  names and docs (color, check off, right away).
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
- **Every app has a version number, starting at 1.0**, at the foot of the account page
  (`AppVersion::CURRENT` + `config/changelog.yml`). An update people will notice, speed included,
  bumps it and adds a "What's new" entry in plain words.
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
- **A provider's error codes and exception names go to the log, not the page.** Say what happened in
  plain words, including when the provider sends no message of its own.
- **No third-party script or data service without the owner's say-so.** If they ask for one (Plaid
  in Wherewithal), only the page that needs it runs it, under that page's own content security
  policy, entered and left by whole page loads.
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

## Speed and caching

Build these in from the first page: adding them later means checking every page again.

- **A long cache is only for files with a digest in their name.** Rails' generated
  `public_file_server.headers` gives everything in `public/` a year, including `icon.png`,
  `offline.html` and `robots.txt`, whose names never change. Behind a CDN an old copy stays put.
  Digested `/assets/` files get a year and `immutable`, everything else an hour, and a missing
  asset `no-store`: Cloudflare remembers a 404 without a Cache-Control header for three minutes, long
  enough to break pages during a deploy.
- **Assume a CDN may sit in front one day.** Rate limits go by IP, so without the
  `TRUSTED_PROXIES` block in `production.rb` everyone behind the CDN shares the CDN's address, and
  one person's failed sign-ins can lock out the rest. Set that up *before* turning a proxy on, with
  `proxy.forward_headers: true` in `deploy.yml`: kamal-proxy then adds the address that connected to
  the end of `X-Forwarded-For`, so a made-up one isn't believed. That holds over IPv4 only. Docker
  gives an IPv6 visitor a private address, which the app trusts, so `proxy.run.bind_ips: 0.0.0.0`
  goes in with it and `bin/kamal proxy reboot` comes before the deploy.
  `hearth/CLOUDFLARE.md` has the rest, in order.
- **Rate limits count a visitor, not an address.** One IPv6 connection has a whole /64 to rotate
  through; and past the limit, a right guess has to look exactly like a wrong one (status, cookies,
  language, timing).
- **Access ends everywhere at once.** Removing someone, or signing them out everywhere, also closes
  their open Action Cable connections (checked only on subscribing) and stops their notifications.
- **Job arguments are logged by default**, and `deliver_later` passes emailed sign-in links and codes.
  Set `config.active_job.log_arguments = false`, and filter request params that hold private words or
  amounts.
- **Read inside the transaction that writes.** Two people filing one transaction at once each replaced
  the slices they had loaded, and the money counted twice. Reload in the transaction, then change.
- **A secret's date can't hang on something its owner can edit.** Wishlists worked out when to reveal
  a gift from the birthday on the profile, so changing the birthday revealed it.
- **Signed-in pages are never `public`**, and never kept by a shared cache. Uploaded photos are
  `private`, but long-lived in the browser. Say so on every download too: Cloudflare goes by the end
  of the address, and `.zip`, `.csv`, `.svg` and `.jpg` are on its list.
- **A stylesheet only one page links is `data-turbo-track: "dynamic"`.** With `"reload"`, Turbo
  reloads in full going to and from that page, and the flash is lost.
- **Hearth Auth (0.4.0 on) sends `Clear-Site-Data` at sign-out** and `no-store` on its own secret
  pages. Don't add them again, and keep `yield :head` in the layout.
- **A page showing a secret** (recovery codes, a two-step key) needs `no-store` *and* Turbo's
  `turbo-cache-control: no-cache` meta. Turbo's page cache is separate from the browser's.
- **Nothing personal in a `Link` header.** Cloudflare's Early Hints may replay it to someone signed out.
- **Keep `script-src 'self'`**, and leave off the Cloudflare features that add scripts or rewrite pages.
- **A cache key names everything the content depends on**: who's looking, their role, the theme, the
  language, the time zone, today's date. If you can't show the key is complete, write a cheaper
  query instead.
- **Caching can break the one rule without showing any text.** An ETag, a count or an `updated_at`
  that changes when someone buys a gift tells the owner something happened. Test for it.
- **Masked CSRF tokens change on every render**, so Rack's automatic ETag never gives a 304 on a page
  with `csrf_meta_tags`.
- **Measure before and after**: queries, time and page weight, with a realistic amount of data
  (`bin/rails profile` in Wherewithal). Keep the gains with query-count tests on the main pages. Count
  query-cache hits too: `assert_queries_count` leaves them out, and they hide repeats.
- **Load the page's people once** and hand them to the records that point at them, rather than
  `includes(:user)` on each list (`Space#people` and `#introduce` in Wishlists).
- **Send each live update once per request.** Saving several records used to redraw the same screen
  several times, and one phone hearing more updates than the others gave away who had died
  (`LiveUpdates` in Whodunit).
- **Load rarely used JavaScript on demand**: passkeys, color picker, photo cropping, drag and drop
  (`controllers/lazy.js` and `bundles/`). Turbo and Stimulus are most of the rest, so don't expect more.
- **`turbo-rails` brings Action Cable along.** An app with no live updates can import `@hotwired/turbo`
  plus turbo-rails' `encodeMethodIntoRequestBody`, without which edit and delete forms break.
- **Comment CSS freely.** `hearth_ui` strips comments and spaces from all of an app's CSS in production.
- **Before the two-step check, use `warden.user(:user)`, not `current_user`**, which can sign someone in.

## Product taste

- Less in the way: totals first, rare choices folded, and nothing on an everyday page that comes
  and goes and moves the rest.
- Something that looks back on a year keeps the look it arrived in: freeze that year's templates
  and stylesheet, and design the next one on a current set.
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
- Build and start the Docker image after updating gems, before calling it done. Tests run on a machine that already has every header: `openssl` 4.1 passed them all, then failed the deploy until the build stage had `libssl-dev`.
- `entrypoint.sh` creates `storage/.secret_key_base`, and `config/application.rb` reads it too,
  so `kamal app exec --reuse` processes boot with the same secret.
- Use Kamal aliases: `setup-code`, `console`, `logs`, `backup`. Run them with `source .env.kamal` first. If
  `bin/kamal` can't find bundler, run it through `mise exec`.
- Brave caches 301s hard. If a domain once redirected elsewhere, clear that site's data only.
- Images need `image_processing`, or `config.active_storage.variant_processor = :disabled`. Hearth apps
  shrink photos in the browser instead.
- Turbo morph leaves copies of `data-turbo-permanent` elements behind (Wishlists'
  `keepPermanentElementsSingle` in application.js fixes it).
