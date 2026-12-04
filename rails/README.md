# Rails reference files

Copied as they are from Wishlists (`~/Work/wishlists`, Dec 2026), plus
`javascript/lib/oklch.js` from Whereabouts. They are **reference, not a
drop-in gem**: they mention Wishlists' routes and models (`space`, `wishes`,
`AppSettings`, `current_space`). Copy what you need and rename those to fit.

| Folder | Files |
| --- | --- |
| `views/layouts/` | `application` (head metas, theme tokens, nav, toasts, tab bar), `_nav` (brand, links, account menu), `_tab_bar`, `mailer` (html + text) |
| `helpers/` | `icons_helper` (`icon`, `icon_label`, `flash_message`), `theme_helper` (`theme_tokens_tag`, `theme_surface`), `application_helper` (`person_avatar`, `initials`, `contrast_color`, `money`, `possessive`, `nav_pages`, `birthday_hint`) |
| `models/` | `color_theme.rb` (OKLCH personal theming), `concerns/small_photo.rb` (one way to give a model a photo) |
| `lib/` | `totp.rb` (RFC 6238), `qr_code.rb` (inline SVG QR), `web_authn/` (passkeys on OpenSSL); tests in `test/lib/`, a software passkey in `test/fake_authenticator.rb` |
| `controllers/` | `users/*` (sessions with the two-step check, passkey sign-in, passwords, two-factor), `account/*` (passkeys, password, two-step, recovery codes), `concerns/account_signup.rb`, `setup_controller.rb`, `application_controller.rb` (first-run gate, passkey ceremony helpers) |
| `views/` | sign-in card, two-step, password reset, setup (+ unlock with setup code), invitations, sign-up credentials (passkey or password), colour picker, photo picker, form errors, invitation email |
| `javascript/` | `application.js` (Turbo morph-into-preview, cache clearing on sign-out), Stimulus controllers (`menu`, `toast`, `tab_bar`, `color_picker`, `clipboard`, `photo_upload`, `passkey_*`), `lib/webauthn.js`, `lib/oklch.js` |

`IconsHelper::ICONS` here has Wishlists' icons only; `../brand/icons.json`
has both apps' (60).
