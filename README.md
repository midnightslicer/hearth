# Hearth

A design system for small, private software that a household runs for
itself: calm, phone-first and invitation-only, with plain words. Each
person picks a color, and the app takes it on when they sign in.

Hearth is plain CSS with no framework and no build step, plus a guide to
the parts CSS can't hold: how the apps talk, sign people in, send email,
keep data private and get shipped.

<p>
  <img src="brand/icon-whereabouts.svg" width="56" alt="Whereabouts">&nbsp;
  <img src="brand/icon-wishlists.svg" width="56" alt="Wishlists">&nbsp;
  <img src="brand/icon-wherewithal.svg" width="56" alt="Wherewithal">
</p>

## Built with Hearth

| App | What it is |
| --- | --- |
| [Whereabouts](https://github.com/midnightslicer/whereabouts) | A family status board: who's where, what needs doing, who fed the cat. |
| [Wishlists](https://github.com/midnightslicer/wishlists) | Family wishlists that keep the surprise. |
| [Wherewithal](https://github.com/midnightslicer/wherewithal) | A private budget for a family, from their Mercury accounts. |

## What's here

| Path | What it is |
| --- | --- |
| [`HEARTH.md`](HEARTH.md) | **The guide.** Principles, voice and phrasebook, color, type, layout, components, icons, motion, accessibility, accounts and sign-in, email, privacy, stack, don'ts, and a checklist for starting a new app. Start here. |
| [`css/hearth.css`](css/hearth.css) | The stylesheet: tokens, the dark theme and the whole class vocabulary, in one file. |
| [`specimen/index.html`](specimen/index.html) | Every component, live. Open it in a browser, pick a color and switch between light and dark. |
| [`specimen/hearth-theme.js`](specimen/hearth-theme.js) | Personal color theming in the browser (the JS twin of `ColorTheme`). |
| [`brand/icons.json`](brand/icons.json), [`specimen/icons.js`](specimen/icons.js) | The 70 Lucide icons Hearth apps use, for any project. |
| [`brand/`](brand) | The app icon template (`icon.svg` and rendered PNGs) and each app's icon. |
| [`rails/`](rails) | Rails building blocks: layouts, helpers, `ColorTheme`, Stimulus controllers, and an app's own parts of the setup and invitation pages. See [`rails/README.md`](rails/README.md). |
| [`AGENTS-template.md`](AGENTS-template.md) | Copy it into a new repo as `AGENTS.md`, so people and AI assistants keep to Hearth. |
| [`skills/hearth-init/`](skills/hearth-init) | A Claude Code skill, `/hearth-init`, that starts a new Hearth app: it interviews you, then scaffolds the app the way the others were built. [`references/lessons.md`](skills/hearth-init/references/lessons.md) holds what building them taught. |

Sign-in has its own repo:
**[Hearth Auth](https://github.com/midnightslicer/hearth-auth)**, a Rails
engine with the sign-in page (passkey, emailed link or password),
two-step verification, first-run setup and invitations, styled and worded
the Hearth way. Apps install it as a gem, so a fix there reaches every
app. Its pages use this stylesheet plus a small one of its own.

## Quick start: a static page

```html
<link rel="stylesheet" href="hearth.css">
<nav class="nav"><div class="nav-inner">
  <a class="nav-brand" href="/"><i data-icon="house"></i><span>My app</span></a>
</div></nav>
<main class="container">
  <div class="page-header"><div><h1>Hello</h1><p>One sentence on what this page is for.</p></div></div>
  <div class="form-card">…</div>
</main>
<script src="icons.js"></script>
```

## Quick start: a Rails app

With Claude Code, link the skill and run it from the folder that holds
`hearth` and `hearth-auth`:

```sh
ln -s "$PWD/hearth/skills/hearth-init" ~/.claude/skills/hearth-init
```

Then type `/hearth-init`. By hand:

Follow §14 of `HEARTH.md`, "Starting a new Hearth app". In short:

1. Copy `css/hearth.css` and the files in `rails/` into the app.
2. Install [Hearth Auth](https://github.com/midnightslicer/hearth-auth)
   for sign-in.
3. Make your icon from `brand/icon.svg`, and copy `AGENTS-template.md` to
   `AGENTS.md`.

## Changing Hearth

Hearth is defined by four things kept in step: the guide, the stylesheet,
the specimen and the icons. A change to one usually touches the others:

- **A new component or class:** add it to `css/hearth.css`, list it in
  §5 of `HEARTH.md`, and show it in `specimen/index.html`.
- **A new icon:** add the Lucide paths to `brand/icons.json` and
  `specimen/icons.js` (and to the app's `IconsHelper`), plus a hover
  gesture in the stylesheet if it deserves one.
- **A rule** (voice, privacy, sign-in): change the guide, and
  `AGENTS-template.md` if it's one of the rules listed there.

Then note it in [`CHANGELOG.md`](CHANGELOG.md). Apps copy the stylesheet,
so the changelog is how they find out what to bring over.

## License

MIT (see [`LICENSE`](LICENSE)). Icons are from [Lucide](https://lucide.dev)
and are under the ISC license.
