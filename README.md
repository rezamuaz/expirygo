# ExpiryGo

A Flutter app to save products and track their expiry dates, notifying the user when a product
is about to expire.

## Features

- Save products with a name, batch, barcode/QR (scan with `ai_barcode_scanner`), location, quantity, expiry date, optional product photo (camera/gallery with free rectangle crop + JPEG compression, saved locally), optional manufacture date with optional **shelf life (days)** that auto-calculates expiry from manufacture date, and optional notes; one product name can have multiple batches
- First-launch onboarding (3 slides with smooth transitions; shown once), splash animation, and animated Home dashboard
- Bottom navigation shell (`persistent_bottom_nav_bar_v2`) with Home, Products, Shopping, and Settings tabs
- Colorful Home dashboard with gradient hero, statistics (total/expiring/expired + distribution bar), upcoming expiry list (next 5 expiring/expired products), per-category breakdown, and quick actions
- Product categories with cozy game-style illustrated image badges for the 12 default categories (`assets/categories/*.png`, mapped via `ConstantKeys.categoryImageAssets`), custom category creation (name, icon, color), many built-in icon choices (food, paint, tools, electronics, etc.), and user-typed emoji icons
- Category management: edit name/icon/color/reminder days/emoji, or delete a category and reassign its products to another category
- Per-category expiry reminder threshold (`reminder_days`) with an optional second milestone reminder (`reminder_days_secondary`, e.g. 7 days and 1 day before expiry) — built-in defaults vary by category (e.g. dairy/fresh 1 day, medicine 30 days) and custom categories can choose 1/3/7/14/30/60 days or custom days
- Voice input for product name, expiry date, manufacture date, and location using the device's built-in speech recognition (`speech_to_text`)
- Search products by name, batch, barcode, or location, filter by category/status (safe, expiring soon, expired), and sort by expiry date, created date, or category
- Stock actions on each product: Use 1, Mark as used up, and Restock (with quantity changes recorded in activity history)
- Shopping list with manual items, voice add (e.g. say `telur 2kg` to add name + quantity + unit), one-tap import of out-of-stock products (linked via `product_id`), restock requests from My Products go to the shopping list for approval (apply to same product or create a new product with a different batch), restock action for linked items, automatic check-off when approved/restocked, bought mark (`mark` column / checkbox), and sharing as text via the system share sheet
- Activity history page logging product add/update/delete, stock usage, restock, and Excel import events
- Local notifications when expiry dates come close, scheduled through the OS (`flutter_local_notifications` + timezone) so they still appear when the app is closed; Home bell icon + unread badge backed by the local `notifications` table; per-product toggle to turn notifications on/off from the My Products card menu (disabled products are skipped and stale notifications removed)
- Offline, on-device storage using a local database (`sqlite_async`); products use master `products` + `product_batches` tables so one product can have multiple batches (Add Product has an "Add as" searchable product picker to inherit an existing product and add only a new batch) (different expiry/quantity/location), with automatic migration from the legacy single table; product photos are stored in app documents under `product_photos/`
- Export products to an Excel file (.xlsx) containing **Products** (including barcode & location) and **Categories** lookup sheets, and import products from a single-sheet Excel template (with sample data & existing categories) via `.xlsx` file picker; import shows a preview first, skips invalid rows, auto-creates unknown categories, and both files are shareable via the system share sheet (Google Sheets export kept disabled for later)
- Send feedback from Settings opens a Google Form in the system browser via `url_launcher`, choosing the Indonesian or English form based on the active app language (configure `AppConstants.feedbackFormUrlId`/`feedbackFormUrlEn` or pass `--dart-define=FEEDBACK_FORM_URL_ID=...` and `--dart-define=FEEDBACK_FORM_URL_EN=...`)
- App version and build number (from `package_info_plus`) shown in the Settings and Login footers
- Update prompt via `upgrader` on Android/iOS (disabled in F-Droid builds); Rate app in Settings opens the F-Droid listing
- Light, dark, and system theme with the choice persisted; theme selector and language selector in Settings; Two selectable Material 3 theme styles persisted in Settings: **Cozy Game** (2D cozy game-inspired styling (warm cream/terracotta/sage/honey palette, Nunito rounded font bundled in `assets/fonts`, pill buttons/chips, sticker-like outlined cards with soft shadow on Home/Settings/My Products/all Card widgets, filled rounded inputs with AppShapes.inputBorder, colorful switches/checkboxes/dialogs/snackbars/FAB, warm cocoa splash) and **Modern Business** (clean teal/white Material 3 with Inter bundled in `assets/fonts`, subtle borders, rectangular rounded buttons, flat cards); date format selectable in Settings (`dd/MM/yyyy`, `MM/dd/yyyy`, `yyyy/MM/dd`) and persisted
- Localization in English and Indonesian with a language menu (Follow system / English / Bahasa Indonesia) that persists and also controls voice input language (ARB files in `lib/l10n/`)
- Local email/password accounts in the SQLite `users` table with salted hashed passwords, register page, persistent session, and optional fingerprint app lock via `local_auth` (biometric prompt on next launch). Optional Proton OAuth can be configured via `PROTON_CLIENT_ID`/`PROTON_DISCOVERY_URL`; no Google Play Services dependency is present
- Account card with signed-in email and Logout (confirmation + redirect to login) is on the Settings tab
- Coach mark tours (`tutorial_coach_mark`): auto-shown once on first Home visit, and manual help-button tours on My Products, Categories, and Excel Export & Import
- Android home screen widget with an ExpiryGo quick-add button that opens the Add Product form directly (deep link via `expirygo/widget` method channel)

## Architecture

The project uses a **feature-first** folder structure. Each feature owns its own `data`,
`domain`, and `presentation` layers.

```
lib/
  main.dart
  app.dart
  core/
    constants/      # thresholds, sizes, spacing, radii, colors, durations, keys
    database/       # shared sqlite_async database + tables/migrations
    l10n/           # localization + persisted locale controller
    services/       # app settings, biometric app lock, notifications, review, version
    theme/          # light/dark themes + persisted theme controller
    utils/          # date helpers, formatters, coach tour
    widgets/        # shared widgets (language toggle, coach content)
  features/
    auth/           # data/ domain/ presentation/ (login, register, onboarding, splash, fingerprint lock)
    categories/     # data/ domain/ presentation/
    products/       # data/ domain/ presentation/
    expiry/         # data/ domain/ presentation/
    notifications/  # data/ domain/ presentation/
    export/         # data/ domain/ presentation/
    home/           # presentation/ (dashboard)
    shell/          # presentation/ (persistent bottom nav shell)
    settings/       # presentation/ (account, theme, language, fingerprint lock, links)
    activity/       # data/ domain/ presentation/ (activity history)
    shopping/       # data/ domain/ presentation/ (shopping list)
    onboarding/     # data/ presentation/
test/
  core/             # service/model tests
  features/         # mirrors lib/features
```

## Getting Started

```bash
flutter pub get
flutter run
```

## Development

```bash
flutter analyze
flutter test
flutter build apk --debug
```

Coding guidance for this project lives in
[`.commandcode/skills/expirygo-dev/SKILL.md`](.commandcode/skills/expirygo-dev/SKILL.md).


## F-Droid submission

This repository keeps Google Play and F-Droid builds on separate branches:
- `main` / `play`: Google Play build (Google Sign-In, in-app review, Play update prompt)
- `fdroid`: F-Droid build (no Google Play Services / Play Core dependencies, `--dart-define=FDROID=true`, metadata in `fdroid/metadata/`)

Both branches use package id `com.rezamuaz.expirygo` and GPL-3.0-or-later. Fonts (Nunito & Inter, SIL OFL) are bundled in `assets/fonts` so no runtime Google Fonts network fetch occurs. Fonts (Nunito & Inter, SIL OFL) are bundled in `assets/fonts` so no runtime Google Fonts network fetch occurs.

- Localized store metadata: `fastlane/metadata/android/en-US/` and `fastlane/metadata/android/id-ID/` (title, short/full description, changelog, icon, feature graphic).
- Ready-to-copy fdroiddata recipe: `fdroid/metadata/com.rezamuaz.expirygo.yml`.
- F-Droid build lives on the `fdroid` branch; it uses `--dart-define=FDROID=true` to disable the Play Store update prompt and contains no Google Play Services / Play Core dependencies.
- Before submitting: bump/tag a release, replace `REPLACE_WITH_RELEASE_COMMIT_HASH` in the fdroiddata YAML with the full release commit hash, optionally add real phone screenshots under `fastlane/metadata/android/<locale>/images/phoneScreenshots/`, then fork `https://gitlab.com/fdroid/fdroiddata`, copy `fdroid/metadata/com.rezamuaz.expirygo.yml` to `metadata/`, and open a merge request on GitLab.
- License: `LICENSE` (GNU GPL v3.0 or later). Confirm this license choice before submitting if a different FLOSS license is preferred.
