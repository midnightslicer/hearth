# Rails building blocks

The Rails side of Hearth: the files every Hearth app starts from. They
come from Wishlists (`oklch.js` comes from Whereabouts), so they still
mention its models and routes (`space`, `current_space`, `AppSettings`,
`wishes_path`). Copy what you need and rename those to fit your app.

Sign-in is not here. It's in the
[Hearth Auth](https://github.com/midnightslicer/hearth-auth) gem, which
these files expect to be installed.

| Folder | Files |
| --- | --- |
| `views/layouts/` | `application` (head metas, theme tokens, nav, toasts, tab bar), `_nav` (brand, links, account menu), `_tab_bar`, `mailer` (HTML and text) |
| `helpers/` | `icons_helper` (`icon`, `icon_label`, `flash_message`), `theme_helper` (`theme_tokens_tag`, `theme_surface`), `application_helper` (`person_avatar`, `initials`, `contrast_color`, `money`, `possessive`, `nav_pages`, `birthday_hint`) |
| `models/` | `color_theme.rb` (personal color theming in OKLCH), `concerns/small_photo.rb` (one way to give a model a photo) |
| `controllers/` | `application_controller.rb` (supported browsers, the first-run gate, 404s), `setup_controller.rb` (first run: setup code, first admin, restore a backup; sign-up through `HearthAuth::Signup`) |
| `views/` | setup (with the setup-code unlock), invitations (join, invalid, already signed in), the color picker, the photo picker, form errors |
| `javascript/` | `application.js` (Turbo morph-into-preview, cache clearing on sign-out), Stimulus controllers (`menu`, `toast`, `tab_bar`, `color_picker`, `clipboard`, `photo_upload`), `lib/oklch.js`; `controllers/index.js` registers Hearth Auth's passkey controllers too |

`nav_pages` in `application_helper.rb` lists Wishlists' pages as an
example; put your own app's three or four there. `IconsHelper::ICONS` has
Wishlists' icons only. [`../brand/icons.json`](../brand/icons.json) has
all 70.
