# Hearth

A design system for small, private software that a household runs for
itself: calm, phone-first and invitation-only, with plain words. Each
person picks a color, and the app takes it on when they sign in.

Hearth is plain CSS with no framework and no build step (the gem strips the
comments in production), plus a guide to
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
| [`app/assets/stylesheets/hearth.css`](app/assets/stylesheets/hearth.css) | The stylesheet: tokens, the dark theme and the whole class vocabulary, in one file. Rails apps get it from the `hearth_ui` gem, which is this repo. |
| [`CLOUDFLARE.md`](CLOUDFLARE.md) | Putting Cloudflare's proxy in front of an app: what to turn on, in order, with a check for each step and how to undo it. |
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

1. Install the `hearth_ui` gem (below) for the stylesheet, and copy the
   files in `rails/` into the app.
2. Install [Hearth Auth](https://github.com/midnightslicer/hearth-auth)
   for sign-in.
3. Make your icon from `brand/icon.svg`, and copy `AGENTS-template.md` to
   `AGENTS.md`.

## The gem

```ruby
gem "hearth_ui", github: "midnightslicer/hearth", tag: "v0.3.0"
```

Load it before the app's own stylesheet, in a tag of its own (Propshaft's
`:app` ignores any other names in the same tag), in every layout:

```erb
<%= stylesheet_link_tag "hearth", "data-turbo-track": "reload" %>
<%= stylesheet_link_tag :app, "data-turbo-track": "reload" %>
<%= stylesheet_link_tag "hearth_auth", "data-turbo-track": "reload" %>
```

The app's `application.css` holds only what's its own. It loads later, so
it wins over a Hearth rule of the same specificity, Hearth's phone and
dark-theme rules included: overriding a light token means setting the dark
one again too.

With reduced motion asked for, things fade instead of moving. Hearth does
its own; an app does the same for whatever it adds, in a block at the end
of its `application.css`. This test finds what's missing:

```ruby
require "test_helper"
require "hearth_ui/reduced_motion"

class ReducedMotionTest < ActiveSupport::TestCase
  test "everything that moves has a reduced-motion version" do
    problems = HearthUi::ReducedMotion.problems(Rails.root)
    assert_empty problems, problems.join("\n")
  end
end
```

### Smaller stylesheets in production

In production the gem takes the comments and spare whitespace out of every
stylesheet Propshaft serves: Hearth's, the app's and Hearth Auth's. There's
nothing to install or turn on, and no rule changes. It happens once, in
`assets:precompile`; development serves the files as they're written. To turn
it off, or on somewhere else:

```ruby
config.hearth_ui.minify_css = false
```

A stylesheet it can't read (an unclosed string or bracket) is served as it is.
`HearthUi::CssMinifier` does the work. Raise its `VERSION` whenever its output
changes: Propshaft names a file after its source, so without that a browser
would keep the old one for a year.

### Tests

```sh
for t in test/*_test.rb; do ruby -Ilib $t; done
```

`css_minifier_test.rb` also reads the stylesheets of the apps next to this
repo, where it finds them, and compares them before and after with esbuild.

To release a change: bump `lib/hearth_ui/version.rb`, note it in the
changelog, commit, tag `vX.Y.Z` and push both. Then update the apps with
`bin/suite`.

## Updating every app

`bin/suite` looks after all the Hearth apps in the folder that holds this
repo. Link it there once:

```sh
mkdir -p bin && ln -s ../hearth/bin/suite bin/suite
```

| Command | What it does |
|---|---|
| `bin/suite status` | Shows which `hearth_ui` and `hearth_auth` each app is on, and work not committed or pushed |
| `bin/suite update` | Moves every app to the newest releases, runs its tests and commits if they pass. Name a gem to update only that one |
| `bin/suite push` | Pushes each app's `master` |
| `bin/suite deploy` | Asks first, then deploys one app at a time with Kamal, using the app's own `.env.kamal`, and stops if one fails |

Add app names to do only those. An app with uncommitted work, or on another
branch, is skipped; one whose tests fail is put back as it was. If a
release needs more than a new version (a migration, or a changed test), run
`bin/suite update --keep`: a failed update stays in place for you to finish
and commit. Its tests: `ruby test/suite_test.rb`.

## Changing Hearth

Hearth is defined by four things kept in step: the guide, the stylesheet,
the specimen and the icons. A change to one usually touches the others:

- **A new component or class:** add it to `app/assets/stylesheets/hearth.css`, list it in
  §5 of `HEARTH.md`, and show it in `specimen/index.html`.
- **A new icon:** add the Lucide paths to `brand/icons.json` and
  `specimen/icons.js` (and to the app's `IconsHelper`), plus a hover
  gesture in the stylesheet if it deserves one.
- **A rule** (voice, privacy, sign-in): change the guide, and
  `AGENTS-template.md` if it's one of the rules listed there.

Then note it in [`CHANGELOG.md`](CHANGELOG.md) and release it (see "The
gem"). The files in `rails/` are still copied, so for those the changelog
is how apps find out what to bring over.

## License

MIT (see [`LICENSE`](LICENSE)). Icons are from [Lucide](https://lucide.dev)
and are under the ISC license.
