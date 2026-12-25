# Changelog

## 0.3.1 — 2026-12-25

UI improvements:
- Home Page: show 'start' label on created matches.
- Match Page:
  - Improve text sizes.
  - Disable text scaling.
  - Center straight pool buttons.

## 0.3.0 — 2026-12-23

New features:
- Edit setup with current match data.
- Continue created match from home page.
- Open match page for finished match.

Fix:
- Player database failure block player picker.

UI improvements:
- Smaller button size.
- Padding on player names.
- Change green color.

## 0.2.1 — 2026-12-19

UI improvement and small fix.

- Increase max font size to 200%.
- Fix player picker failure block setup.

## 0.2.0 — 2026-11-29

Rocquet rebrand.

- Renamed the app to Rocquet across the interface, web metadata, package, and
  native builds.
- Changed the app IDs and local database name, so existing installs start with
  empty local data.
- Fixed the hardcoded blue web background and theme color; the browser default
  is now used.

## 0.1.0 — 2026-11-27

Initial public web release.

- Singles, doubles, and three-player matches.
- 8-ball, 9-ball, 10-ball, and straight pool.
- Live scoring, breaker selection, undo/redo, and match duration.
- Continue matches and match history.
- Pick existing players or create new ones.
- Light and dark themes, blue and green colors, and text scaling.
- On-device storage for players, matches, and settings.
- Works offline after the first load.
