# Hearth

**Hearth** is a design system for small, private software that a household
runs for itself. It covers how an app looks, moves and talks, how it signs
people in, and how it gets shipped. Follow it, and a new app or site feels
like it comes from the same family as the rest.

The name comes from what the apps are for: a hearth is where a household
gathers, warm and private, with nothing to sell. Hearth apps are small, run
for one family (or a few), and are friendly to use. Each person has their
own color, and the app takes it on when they sign in.

Hearth apps today, and where this guide's examples come from:

- [Whereabouts](https://github.com/midnightslicer/whereabouts): a family status board.
- [Wishlists](https://github.com/midnightslicer/wishlists): family wishlists that keep the surprise.
- [Wherewithal](https://github.com/midnightslicer/wherewithal): a private budget for a family.

> Open `specimen/index.html` in a browser to see every component live. Pick
> a color and switch light and dark there.

---

## 1. Principles

1. **Calm, not loud.** Cool gray-blue neutrals, white cards, one accent.
   Color is used for meaning: whose card it is, a status, an action.
2. **Yours.** Every person picks a color. It marks their avatar and card
   band, and once they're signed in it tints the whole app for them
   (accent and neutrals), always kept readable.
3. **Say what's true now; put the next action one tap away.** A card answers
   "what's going on" first and has one obvious button. Batch actions are
   "pick tiles, then a button that says what will happen."
4. **Plain, kind language.** Write like a helpful family member, not a
   system. Buttons say what will happen ("Take it off my list"), messages
   say what happened, by name ("Added Wool slippers to your list.").
5. **Private by default.** Invite-only, no search indexing, no tracking, no
   third-party scripts or fonts. Data stays on your own server.
6. **Small and hand-made.** Plain CSS, no framework. Few dependencies.
   Security code is our own, hand-written and tested
   ([Hearth Auth](https://github.com/midnightslicer/hearth-auth)), rather
   than pulled in from third-party gems.
   Everything here can be read and understood in an afternoon.
7. **Delight in the details.** Springy buttons, icons that do a little
   gesture on hover, cards that rise in one after another. Motion is small
   and quick, and becomes a fade for anyone who asks for reduced motion.
8. **Phone first, desktop comfortable.** 44px tap targets, a tab bar on
   phones, a top nav on desktop, safe-area insets, no zoom-on-focus.

---

## 2. Voice and language

Hearth copy is **friendly, plain and specific**. It is never corporate,
never cute for the sake of it, and never vague.

### Rules

- **Say what will happen.** Button labels are verbs plus objects, in the
  person's words: "Add to my list", "Take it off my list", "Invite someone",
  "Send again", "Create my account", "Restore backup".
- **Say what happened, by name.** Flash messages name the thing:
  "Added *Wool slippers* to your list.", "Took *Socks* off your list.",
  "*Sarah* is now an organizer." Not "Item created successfully."
- **"Never mind", not "Cancel".** To undo a choice: "Never mind" (and the
  toast replies "Never mind it is. Socks is up for grabs again.").
- **Errors explain and reassure.** Say what went wrong, what didn't change
  and what to do: "That code didn't match, so two-step verification is
  still on." / "Type RESTORE to confirm. Nothing was changed." / "Too many
  attempts. Wait a few minutes and try again."
- **Talk to "you"; name people.** "Your list", "Sarah's list", "Bought by
  Sarah and James". Use `possessive()` so it's "James'" not "James's".
- **Empty states invite.** Say why it's empty and what to do next, with a
  link: "It's just you so far. Invite your family so they can see your list
  (and you theirs)."
- **Explain once, in passing.** Hints under fields are one short sentence:
  "For signing in and password resets." / "8 characters or more."
- **Reassure about privacy where it matters.** "Pick someone to see their
  list. Whatever you buy stays secret from them."
- **Contractions, sentence case, no exclamation spam.** One "!" for real
  welcome moments ("Welcome to The Smiths!", "Birthday today!").
- **No jargon.** "Two-step verification", not "MFA". "Sign in", not "Log
  in" or "Authenticate". "Passkey" is explained the first time ("your phone
  or computer unlocks it with Face ID, a fingerprint or your device PIN").
- **Counts in words people use.** "2 of 3 still to get", "Birthday in 12
  days", "Up for grabs", "All bought".
- **Punctuation:** prefer colons and full stops to long dashes. Middle dot
  `·` separates small facts ("6 wishes · 3 up for grabs") and page titles
  ("Sign in · Wishlists").

### Phrasebook

| Situation | Hearth says | Not |
| --- | --- | --- |
| Undo / dismiss | Never mind | Cancel |
| Primary sign-in | Sign in / Sign out | Log in / Log out |
| Passkey button | Sign in with a passkey | Use WebAuthn |
| Email sign-in | Email me a sign-in link · Check your email | Magic link · Passwordless login |
| Password option | Sign in with a password · Other ways to sign in | Log in with credentials · Back |
| Remember me | Keep me signed in on this device | Remember me |
| Sign-up choice | How you'll sign in · A passkey · A link we email you · A password | Authentication method |
| Second step | Enter your code · Verify · Start over | Submit OTP |
| Lost phone | Lost your phone? Enter one of your recovery codes instead. | |
| No sign-up | New here? Accounts are by invitation; ask your family's organizer for a link. | Registration closed |
| First run | Welcome! Let's set up your … · This takes about a minute. | Installation wizard |
| Joining | Join The Smiths · Make your account below; it takes a few seconds. | Accept invitation |
| Invite link | Works once and expires in 7 days. | Token valid for 168h |
| Saved | Profile saved. / Settings saved. | Changes have been persisted |
| Delete | Take it off my list / Delete the space | Destroy |
| Danger | This can't be undone. | Are you sure? |
| Rate limit | Too many attempts. Wait a few minutes and try again. | 429 |
| Done state | All bought · Done · You're all set. | Completed successfully |

### Roles and nouns

Name things after real life: a family is a **space** (Wishlists), a
**household** (Whereabouts) or a **budget** (Wherewithal); people are **Everyone**; whoever runs the
server is the **admin**; someone who can invite into their own family is an
**organizer**. Keep one word per idea across an app.

---

## 3. Look

### Color tokens

Every color is a CSS custom property on `:root`. Light and dark differ
only in values (in `@media (prefers-color-scheme: dark)`).
**Never hard-code a hex outside the token block.**

| Token | Light | Dark | Use |
| --- | --- | --- | --- |
| `--bg` | `#f4f6f9` | `#0f141b` | Page background |
| `--surface` | `#ffffff` | `#171d26` | Cards, nav, inputs |
| `--surface-sunken` | `#f9fafb` | `#1e2531` | Hover, fieldsets, done cards |
| `--text` | `#16202c` | `#e7edf5` | Body text |
| `--text-muted` | `#667487` | `#94a3b8` | Small print, hints |
| `--border` | `#e3e8ef` | `#28313d` | Card edges, dividers |
| `--border-strong` | `#cfd6e0` | `#3b4655` | Inputs, buttons |
| `--accent` | `#4f6ef7` | `#8ba4ff` | Links, primary buttons, focus, icons |
| `--accent-hover` | `#3d5be0` | `#a3b7ff` | |
| `--accent-soft` | `#eef1fe` | accent at 16% | Current nav item, hint boxes |
| `--accent-fg` | `#ffffff` | `#0f141b` | Text on accent |
| `--danger` / `-bg` / `-border` / `-fg` | red 600 family | red 400, translucent | Delete, alerts |
| `--notice-fg` | `#14532d` | `#86efac` | Success toast text |
| `--status-planned` (+`-bg`, `-border`) | blue | | Chip: planned / bought by someone |
| `--status-in_progress` | amber | | Chip: in progress / changed |
| `--status-completed` | green | | Chip: done / yours; `btn-success` |
| `--status-undone` | slate | | Chip: skipped / removed |

Dark-mode chip backgrounds are **translucent washes** of their hue, not
light tints (which turn to mud on dark). `:root` declares
`color-scheme: light dark` so scrollbars and date pickers follow.

### Personal color

People pick from a palette of 20 (indigo `#6366f1` first) or type a hex:

```
#6366f1 #8b5cf6 #ec4899 #f43f5e #ef4444 #f97316 #f59e0b #eab308 #84cc16 #22c55e
#10b981 #14b8a6 #06b6d4 #0ea5e9 #3b82f6 #64748b #a8a29e #d97706 #9333ea #0f766e
```

New people get a color nobody in their family has yet. Their color shows
up in three ways:

1. **On things that are theirs**, through inline `--user-color` and
   `--user-fg` (white or near-black, by luminance): the avatar disc, the
   card's left band, the ring round a photo.
2. **Across the whole app while they're signed in.** `ColorTheme`
   (`rails/models/color_theme.rb`, JS twin `specimen/hearth-theme.js`)
   works in OKLCH. It keeps their hue and chroma and moves lightness until
   the accent reads at **4.6:1 or better** on the page, then tints the
   neutrals faintly with the same hue. Grays keep the default cool tint.
   The result is printed as a `<style id="theme-tokens">` block **after**
   the stylesheet. Signed-out pages keep the default indigo-blue.
3. The browser bar `theme-color` metas use their `--surface`.

### Type

- **System font stack**, no web fonts: `-apple-system, BlinkMacSystemFont,
  "Segoe UI", Roboto, Helvetica, Arial, sans-serif` + emoji fonts.
  Mono: `ui-monospace, SFMono-Regular, "SF Mono", Menlo, Consolas`.
- Base 16px, line-height 1.55, antialiased.
- Headings weight **650**, letter-spacing −0.015em, line-height 1.2.
  `h1` fluid `clamp(1.5rem, 1.2rem + 1.2vw, 1.875rem)`, `h2` 1.25rem,
  `h3` 1rem. Card headings ~1.0625rem with an accent icon before them.
- Buttons and labels 600; nav links 550; `small` 0.8125rem muted.
- Table headers and fieldset legends: 0.75–0.8125rem, uppercase,
  letter-spacing 0.06em, muted.
- Money and counts: `font-variant-numeric: tabular-nums`.
- Links: accent, no underline until hover.

### Shape, depth and space

- Radii: `--radius-sm` 8px (focus rings, code), `--radius` 12px (inputs,
  buttons, toasts), `--radius-lg` 16px (cards, tables), `--radius-pill`
  (chips, nav items, avatars).
- Shadows are soft and cool: `--shadow-sm` for list cards and buttons,
  `--shadow` for cards, `--shadow-lg` for hover, menus and toasts.
- Cards: `--surface`, 1px `--border`, 16px radius, `--shadow`, padding
  1.25rem (forms `clamp(1.25rem, 3vw, 1.75rem)`).
- Page shell: one column, max width `--shell` 1440px, to use a desktop
  screen; gutters `clamp(1rem, 4vw, 2rem)` widened by safe-area insets;
  2rem top, 4rem bottom. Form cards, lists, tables and error boxes fill
  the column, so their edges line up. Only signed-out pages (sign-in,
  setup, invitations: no tab bar) keep a compact 520px form. Short forms
  stretch on a big screen; that's intended. Don't cap single fields.
- Tap targets: `--tap` 44px for inputs and buttons (34–36px small/icon).
- Grids: `repeat(auto-fill, minmax(min(100%, var(--card-min)), 1fr))`
  for every card grid (`--card-min` 280px, so cards line up from section
  to section), `minmax(min(100%, 320px), 1fr)` for panels. Gaps 1rem; lists 0.75rem.

### Signature details

- The **color band**: a 5px strip down a person card's left edge in their
  color (widens to 8px on hover). List cards get a 4px rounded accent bar.
- **Avatars** are discs: photo, or one or two initials in their color.
  Places and things get rounded squares; discs are for faces.
- **Translucent bars**: nav and tab bar are `--surface` at 88% with
  `backdrop-filter: saturate(180%) blur(12px)`.
- **Toasts** float bottom-right, never push the page.
- **Custom checkboxes and radios** drawn from tokens (`appearance: none`),
  the tick a clip-path that springs in.
- Done things **fade back** (sunken background, muted text) so what's left
  stands out.
- Dashed border = empty state or "removed, but kept".

---

## 4. Layout and navigation

- **Top bar** (`.nav`, sticky): brand (icon + app name, links home) on the
  left, page links as pills (current one: accent text on `--accent-soft`),
  and on the right the **account menu**: your avatar opens a `<details>`
  menu (name + family, Your account, Admin if admin, Sign out). It works
  without JS; the `menu` controller closes it on outside tap or Escape.
- **Phone (< 720px)**: the page links move to a **bottom tab bar**
  (icon over label, current one with a soft pill behind the icon). It
  slides away while you scroll down and comes back when you scroll up.
  Pages with `.sticky-actions` hide it. Both lists come from one helper
  (`nav_pages`) so they never drift apart.
- **Page header**: `h1` + one muted sentence explaining the page, actions on
  the right (`header-actions`; full-width buttons on a phone).
- **Admin**: under the account menu, with underline tabs (`admin-tabs`).
  Admins see who's in each family, never their private data.
- 3–4 main pages at most. The brand is "home".

---

## 5. Components (class vocabulary)

The class names are the contract between views and CSS. Reuse them; don't
invent near-duplicates. All are in
`app/assets/stylesheets/hearth.css` and shown in the specimen.

| Area | Classes |
| --- | --- |
| Shell | `nav` > `nav-inner` > `nav-brand`, `nav-links`, `nav-user`; `user-menu` > `user-menu-button` (> `nav-avatar`) + `user-menu-panel` (> `user-menu-header`); `tab-bar` > `tab-bar-link` > `tab-bar-icon` + `tab-bar-label`; `container`; `page-header`; `page-intro`; `header-actions` |
| Messages | `overlay-stack` > `flash-stack#flash` > `flash-notice toast` / `flash-alert toast` (> icon, `toast-body`, dismiss `btn btn-quiet btn-icon`) |
| Forms | `form-card`, `form-field` (also on `fieldset` / `details`), `form-row`, `form-hint`, `form-actions`, `sticky-actions`, `inline-form`, `inline-check`, `copy-field`, `code-input`, `help-details`, `danger-zone` |
| Buttons | `btn` + `btn-primary` / `btn-success` / `btn-danger` / `btn-quiet`, sizes `btn-small` / `btn-icon` (+ `btn-icon-danger`) / `btn-block` / `btn-wide` |
| People | `dashboard-grid` > `person-card` (`is-me`, `person-card-link` or inner `card-link`) > `person-identity` > `person-avatar` + `person-meta` > `person-name`, `birthday-hint`; `person-stats`; `profile-header` > `profile-avatar` + `profile-heading` |
| Lists | `item-list` > `item-card` (`is-mine`, `is-done`) > `item-main` (`item-name`, `item-meta`, `item-status`) + `item-actions`. (Wishlists calls these `wish-*`; name yours after your thing.) |
| Status | `status-chip status-planned|in_progress|completed|undone`, `meta-line` |
| Panels | `profile-panels` > `panel`; `account-page` > `account-section`; `section-title`; `empty-state`; `empty-hint`; `invite-banner` > `banner-icon` + `invite-actions`; `secret-note`; `checklist` (> `checklist-progress` with `--progress`, `checklist-step.is-done`) |
| Tables | `table-wrap` > bare `table`, `table-actions` |
| Admin | `admin-tabs` (current: `aria-current="page"`) |
| Color & photo | `color-picker` > `palette` > `swatch` (radio inside) + `custom-color`; `avatar-picker` > `avatar-preview` + `avatar-controls`; `crop-dialog` (`crop-stage`, `crop-zoom`) |
| Auth | `devise-links`, `restore-card`, `help-details`. Hearth Auth's own stylesheet (`hearth_auth.css`, in the gem) has the rest: `sign-in-options`, `sign-in-choice`, `passkey-choice`, `passkey-hint`, `passkey-add`, `code-input`, `setup-steps`, `qr-frame` > `qr-code`, `secret-key`, `recovery-codes` |
| Utilities | `visually-hidden`, `[hidden]` forced off |

Notes:

- `button_to` (or any form wrapping one button) inside a flex row: the form
  is `display: contents` so the button lays out. Add new action rows to that
  selector list.
- A card that is one big link: make it an `<a class="person-card
  person-card-link">`, or give its main link `card-link` (stretched over the
  card; the card's own buttons sit above it).
- Flash messages are rendered by `flash_message` with an icon and a dismiss
  button; the `toast` controller removes them after 4s (alerts 10s), pausing
  while hovered or focused, at most 4 on screen.

---

## 6. Icons

- **Lucide** outlines (ISC license), inlined as SVG. No icon font, no
  sprite, no extra request. 24×24 viewBox, stroke 2, round caps and joins,
  `stroke="currentColor"` so they take the text color.
- Sized in em (1.125em), so they scale with text.
- Every icon has the classes `icon icon-<name>`, which is how CSS gives each
  one its own hover gesture: plus turns 90°, arrows nudge forward, trash and
  gift wiggle, pencil tilts, check grows, send and external-link fly up and
  right, the shopping bag hops, the undo arrow turns back.
- Decorative icons are `aria-hidden`. If an icon carries meaning on its
  own, give it a label (`icon(:bell, label: "Alerts")`), or give an
  icon-only button an `aria-label`.
- Rails: `icon(:name)` and `icon_label(:name, "Text")` (`IconsHelper`).
  Anywhere else: `brand/icons.json` (70 icons, every icon a Hearth app uses), or
  `specimen/icons.js` (`<i data-icon="gift"></i>`). New icons: copy the
  path data from lucide.dev into the map.
- An icon sits before its text in buttons, links, chips, section headings
  (accent color) and toasts.

### App icon

`brand/icon.svg`: a white Lucide glyph (stroke 1.75) centered on a
512×512 rounded square (`rx="112"`) in the default accent `#4f6ef7`.
Whereabouts uses the house glyph, Wishlists the gift, Wherewithal the wallet
(`brand/icon-*.svg`). Render the PNGs once
and commit them:

```sh
rsvg-convert -w 512 icon.svg -o icon.png
rsvg-convert -w 180 icon.svg -o apple-touch-icon.png
```

---

## 7. Motion

Tokens: `--ease-spring: cubic-bezier(0.34, 1.56, 0.64, 1)` for things that
pop, `--ease-out: cubic-bezier(0.22, 1, 0.36, 1)` for the rest;
`--fast` 140ms (color, background), `--medium` 260ms (transforms).

- **Buttons** lift 1px on hover with a bigger shadow, press down to
  `scale(0.96)` in 60ms. A primary button's hover shadow glows in its accent.
- **Cards** lift 2px on hover; avatars turn `scale(1.08) rotate(-6deg)`.
- **Entrances**: cards and list items `rise-in` (10px up, 0.98 scale,
  480ms), staggered 40ms apart up to the sixth. Menus spring in from the
  top-right; dialogs `pop`; flashes slide in.
- **Busy forms**: while Turbo submits, `aria-busy` makes the button breathe.
- Use fill-mode `backwards`, **never `both`**: a held end frame blocks hover
  transforms.
- Hover effects that move things go inside `@media (hover: hover)`, because
  on touch screens `:hover` sticks after a tap.
- **Reduced motion fades.** With `prefers-reduced-motion: reduce` nothing
  slides, grows, turns or lifts: entrances are fades, decoration keeps
  still, and color and opacity still ease. Every new thing that moves gets
  a version for it, in the reduced-motion block at the end of the
  stylesheet: a fade `@keyframes` of the same name (an empty one for
  decoration), `transform: none` for hovers and presses, a `transition`
  without the moving part. Scripts ask `matchMedia` first. Never a blanket
  `animation-duration: 0.01ms`: it makes things snap.
  `HearthUi::ReducedMotion` in each app's tests finds what's missing.
- Pages that redirect back to themselves morph rather than repaint
  (`turbo_refreshes_with method: :morph, scroll: :preserve`), so actions
  feel instant and entrance animations don't replay.

---

## 8. Accessibility and phone details

- Visible focus everywhere: 2px accent outline, 2px offset.
- Inputs get a 3px `--accent-soft` glow on focus.
- On phones every input, select and textarea is at least 1rem (iOS zooms
  on smaller ones).
- `viewport-fit=cover` + `env(safe-area-inset-*)` on gutters, the tab bar
  and toasts.
- `scrollbar-gutter: stable` so the page doesn't jump sideways.
- Real `<label>`s, `fieldset`/`legend` for groups, `role="status"` /
  `role="alert"` on toasts, `aria-current="page"` for the current nav item.
- The color swatch is a real radio in a label (keyboard and screen reader
  friendly).
- Text on a person's color is white or near-black, by luminance.

---

## 9. Accounts and sign-in

Every Hearth app signs people in the same way. The Rails code for it is
the [Hearth Auth](https://github.com/midnightslicer/hearth-auth) gem, so
new apps get it by installing the gem rather than copying files.

### Who gets an account

- **No open sign-up.** Accounts come from **invitations** only, plus the
  very first admin on the setup page (and restored backups).
- **First run → `/setup`.** One page: name your family, your name, email,
  how you'll sign in, your color. Outside development it first asks for a
  **setup code** printed in the server log at boot (`bin/rails setup:code`
  prints it again), so whoever finds a fresh server can't claim it. The same
  page can **restore a backup zip** instead.
- **Invitations**: a random token stored as a SHA-256 digest, works once,
  expires in 7 days, optional email (and a personal note). The invitation
  sets the family and role; the form never can. You can email the link
  (SMTP) or copy it and send it yourself. Someone already signed in either
  joins with one tap (where people can belong to several families) or is
  told to sign out first (where they can't).
- Roles: **member**, **organizer** (can invite into their own family),
  **admin** (runs the server; sees who is in each family, never their
  private data).

### How people sign in

The sign-in page is a choice, one tap each, in this order:

1. **"Sign in with a passkey"** goes straight to the device's passkey
   prompt. It only shows where the browser can use one (a secure context;
   on plain http on a LAN it hides). On sign-up, "How you'll sign in" offers a
   passkey (the default), a link we email you (no password or passkey at
   all, while the app sends email) or a password.
2. **"Email me a sign-in link"** asks for an email and sends a link that
   signs in with one tap, plus a six-digit code for reading the email on
   another device. Both work once, for 20 minutes. It only shows while the
   app can send email; the page says the same thing whether or not the
   address has an account, and nothing is sent to one that doesn't.
3. **"Sign in with a password"** opens the password form (Devise, 8+
   characters). "Keep me signed in on this device" is ticked by default.

Then:

- **Optional two-step verification (TOTP)**, set up from the account page:
  scan a QR code (inline SVG, generated on the server), or type the secret
  key; confirm with a code; get **recovery codes**. At sign-in: "Enter your
  code", with recovery codes accepted in the same box. Two-step must never
  be bypassable: don't sign anyone in before the code check.
- **Password reset** by email, rate limited.

### Session safety

- Rate limits on sign-in, two-step, resets, invitations and restores (per
  IP; Solid Cache in production; `TRUSTED_PROXIES` behind a proxy, with
  `forward_headers: true` for kamal-proxy).
- A per-user `session_token` is mixed into the password salt, so
  "sign out everywhere" (or an admin's "Reset sign-in") ends every session
  and remembered device.
- Signing out empties Turbo's page cache (on any page whose `<body>` lacks
  `data-signed-in`), so Back can't show the last person's pages on a shared
  device.
- Changing email asks for the current password (if there is one); while
  the app sends email, the new address gets a link to confirm it, and the
  old address is told.
- Removing your last way to sign in is refused: "That's your only way to
  sign in. Set a password or add another passkey first."

### Implementation (Rails)

Install the [Hearth Auth](https://github.com/midnightslicer/hearth-auth)
gem; its README walks through it. It holds:

- Devise for passwords, sessions and resets, with `:registerable` **off**,
  and Hearth's Devise settings (paranoid, no sign-in after a reset).
- Passkeys on OpenSSL, with no WebAuthn gem; TOTP (RFC 6238); an inline
  SVG QR code.
- The sign-in page and its passkey, email-link and password pages, the
  two-step step, password reset and the account page's passkeys, password
  and two-step sections, all in this guide's classes and words.
- First-run setup (with the setup code and the gate that sends every page
  there), the invitation pages, `HearthAuth::Invitable` and the invitation
  email.
- The `passkey-login`, `passkey-register` and `passkey-signup` Stimulus
  controllers, and a software passkey for tests.

Your app keeps what's its own: the account page, whatever people join (a
family, a household, a budget), and the fields its sign-up forms ask for.
Small subclasses of the gem's setup and invitation controllers say how the
first account and new people join; `rails/` here has Wishlists' as an
example.

---

## 10. Email

- Sent only when needed: invitations, sign-in links, password resets,
  email-change notices, the admin's test email. Sign-in links and resets
  only ever go to addresses that have an account. **Never** marketing, never anything that
  could spoil a surprise.
- Invitation emails come from Hearth Auth's `InvitationMailer`; each app
  adds a sentence about itself in a `_details` partial.
- Layout (`rails/views/layouts/mailer.html.erb`): one wrapper table with
  inline styles (many clients drop `<head>` styles and some clip the footer
  without this), system font, `#111827` text, 16px/1.5, the app name in
  20px bold at the top, a thin rule and "Sent by *App*" in 12px gray at the
  foot. Always a plain-text twin.
- Copy follows the voice: "You're invited to The Smiths' wishlists!", what
  the app is in one sentence, one link ("Join The Smiths"), the raw URL
  underneath, and "This invitation works once and expires in 7 days."
- SMTP settings live in the app (Admin > Settings, encrypted), read at send
  time so changes apply without a restart; `SMTP_*` env as a fallback.
  letter_opener in development.

---

## 11. Privacy and security defaults

- Every page but sign-in sends `noindex, nofollow`; `robots.txt` disallows
  everything.
- `<meta name="referrer" content="same-origin">`, and outbound links get
  `rel="noreferrer"`. (Not `no-referrer`: it makes form posts send
  `Origin: null`, which Rails' CSRF check rejects.)
- Scope every query to the signed-in person's family; anything in another
  family is a **404**, never a 403.
- Never interpolate user text into HTML strings; build markup with
  `tag` / `content_tag` / partials.
- Photos: shrunk, cropped and EXIF-stripped in the browser, only
  JPEG/PNG/WebP up to 2 MB (sniffed), served as signed links that also need
  sign-in. Direct uploads closed.
- Secrets in settings are encrypted (Active Record encryption, keys derived
  from `SECRET_KEY_BASE` if there are no credentials); settings pages never
  render a saved password.
- Write the app's one rule that must never break (Wishlists' "surprise
  rule": nothing the owner of a wish can see depends on its purchases)
  into AGENTS.md, and keep an integration test that checks every page for
  it.

---

## 12. Stack and shipping

| Piece | Choice |
| --- | --- |
| Framework | Rails 8.1 |
| Database | SQLite (`storage/production.sqlite3`), one app instance |
| CSS | Plain CSS through Propshaft; no framework, no build step. The `hearth_ui` gem strips comments and whitespace in production |
| JS | Turbo + Stimulus, bundled by esbuild (`jsbundling-rails`); controllers registered by hand in `controllers/index.js`, those only a page or two need in `bundles/` (fetched when used) |
| Auth | [Hearth Auth](https://github.com/midnightslicer/hearth-auth): Devise plus our own passkeys and TOTP |
| Jobs / cache | Solid Queue (inside Puma) and Solid Cache |
| Server | Puma behind Thruster; Cloudflare in front if you like ([`CLOUDFLARE.md`](CLOUDFLARE.md)) |
| Caching | Digested `/assets` for a year, `immutable`; a missing one `no-store`; icons an hour; photos `private`; signed-in pages never `public`; pages with a token, code or secret `no-store` |
| Deploy | One Docker container; Docker Compose or Kamal 2. `config/deploy.yml` reads every server-specific value from env (`.env.kamal`, ignored) |
| First boot | `entrypoint.sh` creates `storage/.secret_key_base` if neither `SECRET_KEY_BASE` nor `RAILS_MASTER_KEY` is set, then `db:prepare` |
| Backups | Admin > Backup: a zip with `manifest.json`, the SQLite database (online backup API) and every uploaded file. Restore on the setup page or over everything (typed `RESTORE`, a safety copy first) |
| Checks | `bin/ci`: rubocop (omakase), bundler-audit, npm audit, brakeman, tests |

Whereabouts adds what a live board needs (Action Cable/solid_cable live
updates, a PWA with service worker and Web Push). Wherewithal installs on
a phone and sends notifications too. Wishlists deliberately leaves all of
that out. Only add them when the app really needs them.

A static site (no accounts) still uses Hearth: link
`app/assets/stylesheets/hearth.css`, use
the icons from `icons.json`, keep the voice, and leave out sections 9–12.

---

## 13. Don'ts

- Don't add a CSS framework, a web font, an icon font or a third-party
  script.
- Don't hard-code a color outside the tokens, or style a component by a
  person's color other than through `--user-color` and the theme tokens.
- Don't put color rules (only token values) inside the dark-mode query.
- Don't open sign-up, or let a form decide someone's family or role.
- Don't write "Cancel", "Submit", "Success!", "Error occurred", "Item".
- Don't use fill-mode `both` for entrances, or hover motion outside
  `(hover: hover)`.
- Don't send email nobody asked for.
- Don't show a 403 for another family's data: it's a 404.

---

## 14. Starting a new Hearth app

The `/hearth-init` Claude Code skill (`skills/hearth-init/`) walks through
these steps, plus the lessons the first apps taught.

1. `rails new` with SQLite, Propshaft, jsbundling (esbuild); add
   turbo-rails, stimulus-rails, solid_queue, solid_cache, kamal, thruster.
2. Add the `hearth_ui` gem and load `hearth` before `:app` in the layout
   (see the README). `application.css` holds only the app's own styles.
3. Copy `rails/helpers/*`, `rails/models/color_theme.rb`, the layouts,
   `rails/javascript/*`, `rails/lib/*` and `rails/test/*`, merge the two
   excerpts in `rails/config` into the app's files, and take the build
   command from `rails/README.md`. Register the controllers in `index.js`,
   or in `bundles/` and `lazy.js`.
4. Install [Hearth Auth](https://github.com/midnightslicer/hearth-auth)
   (sign-in, passkeys, two-step, invitations) by following its README.
5. Build `/setup` (setup code, first admin, color, restore) and the
   invitation join page, starting from `rails/controllers/setup_controller.rb`
   and `rails/views/setup` and `rails/views/invitations`.
6. Make your icon from `brand/icon.svg`; set the app name.
7. Copy `AGENTS-template.md` to `AGENTS.md`, fill in the app's specifics
   and its one unbreakable rule.
8. Write every label, flash and empty state in the Hearth voice (§2).
9. Check: light and dark, a phone at 390px, reduced motion, keyboard only,
   plain-http LAN (passwords only), two-step on.
