# Hearth design system

The design style of **Whereabouts** and **Wishlists**, packed up so the
next app or site can follow it.

| Path | What it is |
| --- | --- |
| `HEARTH.md` | **The guide.** Principles, voice and phrasebook, colours, type, layout, components, icons, motion, sign-in model, email, privacy, stack, don'ts, and a new-app checklist. Start here. |
| `specimen/index.html` | Every component, live. Open it in a browser; pick a colour and switch light/dark. |
| `css/hearth.css` | The stylesheet: tokens, dark theme and the whole class vocabulary. Plain CSS, no build step. |
| `specimen/hearth-theme.js` | Personal colour theming in the browser (the JS twin of `ColorTheme`). |
| `specimen/icons.js`, `brand/icons.json` | The 60 Lucide icons both apps use, for non-Rails projects. |
| `brand/` | App icon template (`icon.svg` + rendered PNGs) and the two apps' own icons. |
| `AGENTS-template.md` | Drop into a new repo as `AGENTS.md` so humans and AI assistants keep to Hearth. |
| `rails/` | Reference files copied from Wishlists: layouts, helpers, `ColorTheme`, JS controllers, the sign-in system (Devise views, passkeys, two-step, setup, invitations) and its tests. See `rails/README.md`. |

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

Follow "Starting a new Hearth app" at the end of `HEARTH.md`.

MIT licence (see `LICENSE`). Icons: Lucide, ISC licence.
