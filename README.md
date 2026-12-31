<p align="center">
  <img src="screenshots/hero-banner.svg" alt="Relay — Flutter Messaging UI Practice Clone" width="100%" />
</p>

# Relay (`Dummy.Whatsapp`)

An independent Flutter practice messaging UI clone with split-pane desktop layout, live demo chat threads, search/filtering, and local persistence.

**Type:** Practice clone (Flutter / Dart)

> **Disclaimer:** Relay is a practice UI project inspired by messaging apps. It is **not affiliated with, endorsed by, or connected to WhatsApp or Meta**. All contacts, status updates, calls, and messages are fictional local demo data. No credentials, phone numbers, or messages are transmitted anywhere.

![Relay desktop split-pane Chats view](screenshots/after-chats-1440.png)

<details>
<summary>More screenshots (dark mode, mobile, and original before/error states)</summary>

| Before: original chat list | Before: search crash bug | After: dark mode (1440px) | After: mobile list (375px) |
| --- | --- | --- | --- |
| ![Before chats](screenshots/before-chats-1440.png) | ![Before search error](screenshots/before-search-error-1440.png) | ![Dark mode](screenshots/after-chats-dark-1440.png) | ![Mobile](screenshots/after-chats-375.png) |

</details>

## What it does

Relay rebuilds a basic WhatsApp UI mockup into a complete, rebranded, interactive messaging demo. It keeps the tabbed multi-section idea while fixing the original build-phase search crash, replacing real public-figure photos with original initials avatars, and making every screen and control work locally in the browser or on device.

## Features

- **Rebranded original identity**: Slate-and-ocean palette (`#0E7490`) with clear `DEMO UI` badge, practice disclaimer footer, and fictional demo contacts/groups with initials avatars.
- **Working search & filters**: Inline search across contacts, roles, and message text with `All`, `Unread`, and `Pinned` filter chips and a clear empty state (replaces the crashing `SearchDelegate`).
- **Interactive chat threads & composer**: Split-pane desktop layout (`≥ 840px`) and full-screen mobile navigation (`< 840px`). Send messages with Enter or the Send button, toggle optional simulated **demo auto-replies**, see delivery/read indicators, pin/mute chats, star individual messages, and clear threads with confirmation.
- **New demo group dialog**: Create local groups with inline validation for empty and duplicate names.
- **Starred Messages view**: Aggregates every starred message across chats with one-click jump back to the thread.
- **Updates, Calls & Media tabs**: View demo status cards (marking them seen), filter missed calls with simulated call dialogs, and browse a demo shared-media gallery (replacing the old coming-soon stubs).
- **Settings & persistence**: Dark/light theme toggle, demo auto-reply toggle, reset demo data button, and automatic local storage via `shared_preferences`.

## Tech used

- Flutter 3 / Dart 3 (`Material 3`, zero backend or external APIs)
- `shared_preferences` for local state persistence

## Project structure

```text
lib/
  main.dart                    App entry point, Material 3 themes, responsive shell, New Group dialog
  models/chat_models.dart      Message, Conversation, StatusUpdate, CallEntry, and Media models
  data/demo_data.dart          Fictional demo contacts, messages, statuses, calls, and media cards
  state/relay_controller.dart  ChangeNotifier managing search, filters, sends, stars, pins, and storage
  widgets/avatar_badge.dart    Reusable initials avatar with optional online dot and status ring
  screens/chats_view.dart      Responsive split-pane list, inline search, thread view, and composer
  screens/secondary_views.dart Updates, Calls, Starred, Media, and Settings & Disclaimer views
test/widget_test.dart          Widget and unit tests for search, sending, filtering, and group creation
web/                           Flutter web entry page, manifest, and custom SVG favicon
assets/                        Removed from main in this upgrade (legacy images remain recoverable via tag `original-before-upgrade`)
screenshots/                   Real before and after screenshots at 1440px and 375px
```

## How to run it

Prerequisites: Flutter SDK (`>= 3.4.0` Dart SDK) and Chrome (for web).

```bash
git clone https://github.com/SnvvSuchandraEtti/Dummy.Whatsapp.git
cd Dummy.Whatsapp
flutter pub get
flutter run -d chrome
```

Static analysis:

```bash
flutter analyze
```

Web debug build (used for local inspection):

```bash
flutter build web --debug --no-wasm-dry-run
```

## What was improved

| Area | Original (`original-before-upgrade`) | Upgraded (`Relay`) |
| --- | --- | --- |
| Branding & safety | Used real "WhatsApp" name, palette, and public-figure photos with no UI disclaimer | Original **Relay** identity, fictional contacts with initials avatars, explicit practice disclaimer in UI and README |
| Search bug | Clicking Search threw `setState() or markNeedsBuild() called during build` red error overlay | Inline reactive search + filter chips; **0 console errors** |
| Interactivity | Tapping a chat only showed a `SnackBar`; Camera, Status, Calls, and menu items were stubs | Working threads, composer, demo auto-replies, groups, pinning, muting, starring, Updates, Calls, Media, and Settings |
| Responsiveness & themes | Single unstyled list, poor dark-on-teal header contrast | Split-pane desktop + bottom-nav mobile (`375px` & `1440px`), accessible light and dark themes |
| Persistence & metadata | Hardcoded in-memory list; README had encoding artifacts (`Â·`) | `shared_preferences` persistence, custom SVG favicon, clean title/meta description, full README |

The original snapshot remains preserved at Git tag `original-before-upgrade`.

## Known limitations

- On the Windows verification machine used for this upgrade, Windows Application Control blocked `impellerc.exe` (release web shader compilation) and `flutter_tester.exe` (`flutter test`). Windows desktop plugin builds also require Windows Developer Mode symlink support. `flutter analyze` passed with zero issues, `flutter build web --debug --no-wasm-dry-run` succeeded, and every screen, dialog, search flow, theme switch, and mobile viewport was verified in Chrome with zero console errors.
- All messaging, status, and call interactions are simulated locally; no real network calls or media capture occur.
- Legacy public-figure photo files in `assets/` were removed from `main` (and `upgrade`) so they are no longer included in the repository head. They remain recoverable via the `original-before-upgrade` Git tag.
