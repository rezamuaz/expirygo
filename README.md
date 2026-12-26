# ExpiryGo

A Flutter app to save products and track their expiry dates, notifying the user when a product
is about to expire.

## Features

- Save products with a name, batch, barcode/QR (scan with `ai_barcode_scanner`), location, quantity, expiry date, optional product photo (camera/gallery with free rectangle crop + JPEG compression, saved locally), optional manufacture date with optional **shelf life (days)** that auto-calculates expiry from manufacture date, and optional notes; one product name can have multiple batches
- First-launch onboarding (3 slides with smooth transitions; shown once), splash animation, and animated Home dashboard
- Bottom navigation shell (`persistent_bottom_nav_bar_v2`) with Home, Products, Shopping, and Settings tabs
- Colorful Home dashboard with gradient hero, statistics (total/expiring/expired + distribution bar), upcoming expiry list (next 5 expiring/expired products), per-category breakdown, and quick actions
- Product categories with game-style icon badges, built-in defaults, custom category creation (name, icon, color), many built-in icon choices (food, paint, tools, electronics, etc.), and user-typed emoji icons
- Category management: edit name/icon/color/reminder days/emoji, or delete a category and reassign its products to another category
- Per-category expiry reminder threshold (`reminder_days`) with an optional second milestone reminder (`reminder_days_secondary`, e.g. 7 days and 1 day before expiry) — built-in defaults vary by category (e.g. dairy/fresh 1 day, medicine 30 days) and custom categories can choose 1/3/7/14/30/60 days or custom days
- Voice input for product name, expiry date, and manufacture date using the device's built-in speech recognition (`speech_to_text`)
- Search products by name, batch, barcode, or location, filter by category/status (safe, expiring soon, expired), and sort by expiry date, created date, or category
- Stock actions on each product: Use 1, Mark as used up, and Restock (with quantity changes recorded in activity history)
- Shopping list with manual items, one-tap import of out-of-stock products (linked via `product_id`), restock action that updates the linked product quantity, automatic check-off when restocked from My Products, checklist state, and sharing as text via the system share sheet
- Activity history page logging product add/update/delete, stock usage, restock, and Excel import events
- Local notifications when expiry dates come close, scheduled through the OS (`flutter_local_notifications` + timezone) so they still appear when the app is closed; Home bell icon + unread badge backed by the local `notifications` table; per-product toggle to turn notifications on/off from the My Products card menu (disabled products are skipped and stale notifications removed)
- Offline, on-device storage using a local database (`sqlite_async`); product photos are stored in app documents under `product_photos/` and referenced by `products.photo_path`
- Export products to an Excel file (.xlsx) containing **Products** (including barcode & location) and **Categories** lookup sheets, and import products from a single-sheet Excel template (with sample data & existing categories) via `.xlsx` file picker; import shows a preview first, skips invalid rows, auto-creates unknown categories, and both files are shareable via the system share sheet (Google Sheets export kept disabled for later)
- Send feedback from Settings opens a Google Form in the system browser via `url_launcher`, choosing the Indonesian or English form based on the active app language (configure `AppConstants.feedbackFormUrlId`/`feedbackFormUrlEn` or pass `--dart-define=FEEDBACK_FORM_URL_ID=...` and `--dart-define=FEEDBACK_FORM_URL_EN=...`)
- App version and build number (from `package_info_plus`) shown in the Settings and Login footers
- Update prompt via `upgrader` on Android/iOS, plus in-app review via `advanced_in_app_review` (Settings Rate app button and after export/import success)
- Light, dark, and system theme with the choice persisted; theme selector and language selector in Settings; typography uses the Inter font via `google_fonts` (`GoogleFonts.inter().fontFamily`); date format selectable in Settings (`dd/MM/yyyy`, `MM/dd/yyyy`, `yyyy/MM/dd`) and persisted
- Localization in English and Indonesian with a language menu (Follow system / English / Bahasa Indonesia) that persists and also controls voice input language (ARB files in `lib/l10n/`)
- Local email/password accounts in the SQLite `users` table with salted hashed passwords, register page, persistent session, and optional fingerprint app lock via `local_auth` (biometric prompt on next launch)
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
