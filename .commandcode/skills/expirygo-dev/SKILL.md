---
name: expirygo-dev
description: Build and extend the ExpiryGo Flutter app, which stores products and notifies users when expiry dates approach. Use when adding features, scaffolding folders, implementing notifications, or working on product/expiry logic in this repo. Enforces the feature-first folder architecture.
---

# ExpiryGo App Development

This is a Flutter app for saving products and checking when their expiry date comes close so
the user can be notified. Products are stored in a local on-device database, and the product
list can be exported to a Google Spreadsheet and shared with another Google account.

## Stack

- Flutter / Dart (SDK `^3.14.4`, see `pubspec.yaml`)
- Entry point: `lib/main.dart`
- UI package currently imported as `package:material_ui/material_ui.dart`
- Lints: `flutter_lints` via `analysis_options.yaml`

Packages for this project:

| Need | Package |
|------|---------|
| Local database | `sqlite_async` + `path` / `path_provider` for the DB file path |
| Local notifications | `flutter_local_notifications` |
| Scheduled notification timezone | `timezone` |
| Runtime permissions | `permission_handler` |
| Google sign-in | `google_sign_in` |
| Proton account login (OAuth/OIDC via AppAuth) | `flutter_appauth` |
| Sheets/Drive access | `googleapis` (`sheets_v4`, `drive_v3`) |
| State management | `flutter_riverpod` (`ProviderScope` + `NotifierProvider`) |
| Bottom navigation | `persistent_bottom_nav_bar_v2` |
| Typography | `google_fonts` (`GoogleFonts.nunito().fontFamily` in `AppTheme`, 2D cozy game style) |
| Product photo picker/crop | `image_picker` + `image_cropper` |
| Barcode / QR scanner | `ai_barcode_scanner` (wraps `mobile_scanner`) |
| Local search/filter | in-memory filtering in `ProductsPage` |
| Shopping/share | `share_plus` |
| Excel import/export | `excel` + `file_picker` + `share_plus` |
| Animations | `animate_do` |
| Coach tours | `tutorial_coach_mark` |
| Version / update / review | `package_info_plus`, `upgrader`, `advanced_in_app_review` |
| Voice input | `speech_to_text` |
| External links (Google Form feedback) | `url_launcher` |
| Password hashing | `crypto` |
| Biometric / fingerprint lock | `local_auth` |

Only add a dependency to `pubspec.yaml` when the feature actually requires it. After adding,
run `flutter pub get`.

## Folder structure — feature-first

Always organize code by **feature**, not by layer. Each feature is self-contained and owns its
own data, domain, and presentation code.

```
lib/
  main.dart                     # app bootstrap, providers, notification init
  app.dart                      # MaterialApp, theme, routes
  core/
    l10n/                       # context.l10n extension + persisted locale controller (EN/ID)
    database/                   # shared AppDatabase (sqlite_async): products, users, categories, notifications, activity_log, shopping_items, app_settings
    services/                   # shared services (e.g. GoogleSignInService)
    constants/                  # app-wide constants (e.g. expiry warning thresholds)
    theme/                      # ThemeData, colors, text styles
    utils/                      # date helpers, formatters
    widgets/                    # shared reusable widgets
    errors/                     # failures / exceptions
  features/
    products/
      data/
        models/                 # DTOs with toMap/fromMap or toJson/fromJson
        datasources/            # sqflite / shared_preferences access
        repositories/           # repository implementations
      domain/
        entities/               # Product entity (immutable)
        repositories/           # abstract repository interfaces
        usecases/               # add product, list products, compute status
      presentation/
        pages/                  # screens (product list, add/edit product)
        widgets/                # feature-only widgets
        controllers/            # ChangeNotifier / state classes
    expiry/
      data/ domain/ presentation/ # expiry status calculation & warning window
    notifications/
      data/ domain/ presentation/ # local notifications table + bell/read state
    export/
      data/ domain/ presentation/ # Google Spreadsheet export & sharing
    auth/
      data/ domain/ presentation/ # Proton/Google/email login + register
    home/
      presentation/             # post-login Home dashboard and navigation
    onboarding/
      data/ presentation/       # first-launch onboarding slides (seen flag in app_settings)
    categories/
      domain/ data/ presentation/ # category entity, default seed, custom category pages
    shell/
      presentation/             # PersistentTabView shell (Home, Products, Shopping, Settings)
    settings/
      presentation/             # account, theme mode, language, fingerprint lock, navigation links
    activity/
      data/ domain/ presentation/ # activity_log table, stock/action history page
    shopping/
      data/ domain/ presentation/ # shopping_items table, checklist + share page
  core/                          # shared code only — never put feature logic here
test/
  features/                     # mirror lib/features/<feature>/ paths
```

Rules:

- Put a new feature under `lib/features/<feature>/` with `data/`, `domain/`, and
  `presentation/` subfolders. Create only the subfolders the feature actually needs.
- Shared code goes in `lib/core/`. Never import one feature's internals from another feature —
  go through the domain layer or move shared code to `core/`.
- Never put business rules (expiry logic) in widgets or pages; keep them in `domain/usecases/`
  or the controller.
- Files are `snake_case.dart`, one public class per file where practical.
- Do not add comments to code unless requested by the user.

## Product & expiry domain rules

- `Product` entity is a flattened view of one batch joined with its master product: `id` (batch
  id), `productId` (master product id), `name`, `batch`, `categoryId`, `expiryDate` (store as ISO
  date / epoch ms), optional `manufactureDate`, `quantity`, optional `location`, optional
  `barcode`, optional `photoPath`, optional `notes`, `createdAt`.
- **Schema (master + batches)**:
  - `products` (master): `id`, `name`, `category_id`, `barcode`, `photo_path`, `created_at`
    — shared product-level info; one row can own many batches.
  - `product_batches`: `id`, `product_id` (references `products.id`), `batch`, `quantity`,
    `expiry_date`, `manufacture_date`, `location`, `notifications_enabled`, `notes`,
    `created_at` — per-batch stock/expiry info; indexes on `product_id` and `expiry_date`.
  - `ProductLocalDatasource.getAll()` joins `product_batches b INNER JOIN products p` with
    `b.id AS id, b.product_id, p.name, p.category_id, p.barcode, p.photo_path` plus batch fields.
  - `SqliteProductRepository.save()`: when `id == null` (new batch), explicit `productId` is
    reused (restock new-batch template), otherwise it reuses a master matched by barcode or
    lower-case name+category (auto-links same product batches), updates master fields, and inserts
    a new batch; when `id != null` it updates both master and batch.
  - `ProductFormPage` (when creating, not editing) shows an **Add as / Tambahkan sebagai**
    tappable selector that opens `_ProductMasterPickerDialog` (search field filtering master
    products by name/barcode, `New product` option, list with photo thumbnail/barcode/selected
    check) instead of a scrolling dropdown. Selecting an existing product sets
    `_selectedMasterId`, fills `_nameController`, `_categoryId`, `_barcodeController`, and
    `_photoPath` from the master, locks product-level fields/photo/barcode/category (read-only /
    disabled) with `inheritProductHint`, and only batch fields stay editable; save passes
    `productId: existing?.productId ?? _selectedMasterId`. Template from restock approval starts
    with the template's `productId` selected. Switching to `New product` clears product-level
    fields/photo and selected master id. `delete(id)` deletes the
    batch and removes the master (and its photo in the controller) only when no batches remain.
  - Legacy migration in `AppDatabase._migrateProducts`: if old single-table `products` exists
    (has `expiry_date`/`batch`), it is renamed to `products_legacy` backup; new tables are created
    and each old row becomes a batch under a master grouped by lower(name)+category+barcode;
    `notifications.product_id` and `shopping_items.product_id` are remapped from old product ids
    to new batch ids (both still semantically point to the batch id; restock new batch uses
    `product.productId` master id).
- **Barcode / QR scanner**: optional `barcode` stored in `products.barcode` (nullable TEXT migration).
  `ProductFormPage` has a `Barcode / QR (optional)` field with a scanner suffix button using
  `showAiBarcodeScanner(context)`, fills `capture.firstRawValue`, and shows a localized snackbar
  if that barcode is already used by another product (duplicate batches still allowed). Product
  search matches barcode too; Excel export/template/import include a `Barcode` column (import
  also reads legacy QR aliases), and Google Sheets export is aligned. `ai_barcode_scanner` wraps
  `mobile_scanner` (camera permission declared by the plugin; iOS `NSCameraUsageDescription`
  already present for photo capture).
- **Product photo**: optional `photoPath` stored in `products.photo_path` (nullable TEXT migration).
  `ProductFormPage` shows photo preview + Gallery/Camera/Remove buttons (`image_picker`), crops
  with `ImageCropper` free rectangle (`lockAspectRatio: false`, `freeStyleCropEnabled: true`,
  `CropStyle.rectangle`), JPEG format quality 72 max 1080x1080, with picker limit 2048px.
  Cropped/cached files are persisted on save via `ProductPhotoService` to app documents
  `product_photos/product_<micros>.jpg`; old photo is deleted after successful save/replacement
  and when deleting product; newly persisted file is cleaned up if save fails. Product cards show
  a 44px rounded thumbnail (fallback category badge), and the form preview is 180px cover.
  Android manifest registers `com.yalantis.ucrop.UCropActivity` with AppCompat theme; iOS
  Info.plist has `NSCameraUsageDescription` and `NSPhotoLibraryUsageDescription`.
- `ProductFormPage` has optional **shelf life (days)** field (`_shelfLifeDaysController`):
  when manufacture date and positive days are filled, expiry is calculated as
  `manufactureDate + days` (`_computedExpiryFromShelfLife` / `_applyShelfLifeToExpiry`), on
  manufacture picker/voice or days change. Manual expiry pick/voice clears shelf life days.
  Validation requires manufacture date when shelf life is filled; editing prefills shelf days from
  `expiryDate - manufactureDate` if positive. Manufacture date is shown before shelf life, then
  expiry date in the form.
- Categories live in the `categories` table (`id` TEXT PK, `name`, `icon_key`, `color_value`,
  `reminder_days`, `created_at`). Default categories are seeded once (tracked in `app_settings`),
  and users can create custom ones. Default category ids map to localized names via
  `categoryDisplayName`.
- `reminder_days` is the warning threshold per category with distinct defaults: food 3, drinks 5,
  kitchen 14, fresh 1, frozen 21, baby 2, health 30, cosmetic 45, cleaning 60, pet 10, egg 4,
  other 7. `ProductsController.statusFor` and the export status use the product's category
  `reminderDays`, falling back to `AppConstants.expiryWarningDays` when unknown.
- Optional second milestone: `reminder_days_secondary` (nullable INTEGER column in `categories`,
  added via `ALTER TABLE` migration) can be edited per category in `CategoryFormPage` and the
  reminder-days dialog (None or a day count different from the primary). `ProductsController.secondaryWarningDaysFor`
  feeds OS scheduling. In-app `notifications` status still follows the primary threshold.
- Existing categories (including defaults) can edit `reminder_days` from `CategoryPage` via the
  edit dialog; saving reloads categories/products and resyncs in-app + OS notifications.
- Category icons are Material icon keys rendered with `CategoryIconBadge` (gradient, border,
  shadow) for a game-style look; never hardcode icon/color in pages. The 12 default icon keys
  (`food`, `drink`, `kitchen`, `fresh`, `frozen`, `baby`, `health`, `cosmetic`, `cleaning`,
  `pet`, `egg`, `other`) have illustrated cozy PNG assets in `assets/categories/` (processed from
  `category-assets/` by removing the black background, trimming, and centering on 200x200
  transparent PNGs) registered in pubspec and mapped in `ConstantKeys.categoryImageAssets`.
  `CategoryIconBadge` uses `Image.asset(..., fit: BoxFit.contain)` with image padding scale
  `AppSizes.categoryImagePaddingScale` when an asset exists; otherwise emoji or Material icon.
- Custom categories can also use any user-typed emoji as the icon (`icon_key` stored as
  `emoji:<emoji>`), rendered as text inside the same badge.
- Batch fields `location`, `barcode` (master), `photo_path` (master), `notifications_enabled`,
  `notes`, `manufacture_date`, `quantity`, `expiry_date` are stored on the appropriate master /
  batch table and exposed on the flattened `Product`. `location` is shown with a pin icon under
  batch on product cards; search matches name/batch/barcode/location; Excel export/import include
  Location and Barcode columns.
  Migration renames legacy `purchase_date` data into `manufacture_date`; `ProductModel.fromRow`
  falls back to `purchase_date` for old rows, and Excel import still accepts legacy
  `Purchase Date`/`Purchased Date` headers.
  `notifications_enabled` defaults to 1 (migration adds column), preserved on edit/stock
  actions/restock, and toggled per product from the My Products card overflow menu
  (`ProductsController.toggleNotifications`); disabled products are skipped by in-app and OS
  notification sync, and `NotificationLocalDatasource.syncNotifications` prunes stale rows.
  Products with disabled notifications show a muted bell icon beside the status chip.
- Expiry status is derived from the expiry date vs. today:
  - `expired` — expiry date is before today
  - `expiringSoon` — expiry date is within the warning threshold (default e.g. 7 days)
  - `safe` — beyond the warning threshold
- Keep thresholds in `lib/core/constants/` so they are easy to change.
- Compare dates ignoring time-of-day (normalize to midnight) to avoid off-by-one-day bugs.
- Add unit tests for expiry status boundaries (today, tomorrow, threshold, past date).

## Notifications (local DB)

- Table `notifications` (`id`, `product_id`, `notification_type`, `product_name`,
  `product_batch`, `expiry_date`, `is_read`, `created_at`, UNIQUE(product_id, notification_type))
  stores in-app notifications locally — no backend.
- Home syncs notifications from products that are `expiringSoon`/`expired` (using each
  category's `reminderDays`) and `notificationsEnabled == true` via
  `NotificationsController.syncFromProducts`; changed product data reopens the item
  (`is_read = 0`) and notifications for disabled/deleted products are removed by
  `syncNotifications`.
- The bell icon on Home shows an unread `Badge`; opening `NotificationsPage` calls
  `markAllAsRead()` and reloads.
- OS scheduling uses `OsNotificationService` (`flutter_local_notifications` + `timezone` +
  `flutter_timezone`): `syncOsNotifications` cancels pending requests and reschedules each
  product at `expiryDate - reminderDays` 09:00 (expired reminder at expiry+1 day 09:00), plus an
  optional second milestone at `expiryDate - secondaryReminderDays` 09:00 if configured; stable
  ids are `productId * 3` (primary expiring soon), `productId * 3 + 1` (expired), and
  `productId * 3 + 2` (secondary milestone). Existing in-flight schedule calls pass
  `secondaryWarningDaysFor: productsController.secondaryWarningDaysFor` from Home, ProductsPage,
  and CategoryPage. Android manifest needs boot permission + plugin receivers;
  schedule mode is `inexactAllowWhileIdle`. Call sync from Home/Products after product changes.

## Notification flow (OS scheduling)

1. On app start, initialize the local notification plugin and request permission.
2. When a product is added or its expiry date changes, cancel any prior notification for that
   product and schedule a new one for the warning date (`expiryDate - threshold`).
3. When a product is deleted, cancel its notification.
4. Reschedule all notifications on app launch so date changes and timezone changes are handled.
5. Use a stable notification id derived from the product id.

## Local database flow

- All product data is persisted locally with `sqlite_async` — no backend server.
- Keep the database schema and CRUD in `features/products/data/`: a `product_datasource.dart`
  opens a `SqliteDatabase(path: dbPath)` (`await db.initialize()`), creates the `products` table,
  and exposes insert/update/delete/query operations.
- Run multi-statement writes inside `writeTransaction`; use parameterized queries
  (`execute`/`get`/`getAll` with `?` placeholders) instead of string interpolation.
- `ProductRepository` implementation in `features/products/data/repositories/` maps between DB
  rows and the `Product` domain entity.
- Store expiry dates consistently (ISO-8601 string or epoch milliseconds) and normalize when
  comparing dates.
- Track schema version with `PRAGMA user_version` and run migrations in order inside
  `writeTransaction` on startup; never drop user data.
- Keep a single shared `SqliteDatabase` and close it on app shutdown.

## Branding & version info

- `package_info_plus` is exposed via `packageInfoProvider`/`formatAppVersion` in
  `core/services/package_info_service.dart`; version+build is shown in the Settings and Login
  footers (not in the AppBar, to keep it clean).
- `upgrader` wraps the app in `MaterialApp.builder` on Android/iOS only (`UpgradeAlert` with
  `navigatorKey`, alert at most every 3 days); desktop/web skip it.
- `advanced_in_app_review` is configured in `core/services/in_app_review_service.dart`
  (`inAppReviewServiceProvider`, min 7 days/5 launches/3 events, 90-day remind); monitoring starts
  in `ExpiryGoApp.initState`, manual `Rate app` button is on the Settings page, and
  `requestInAppReview(ref)` is called after export/import success.

- Android launcher icons live in `android/app/src/main/res/mipmap-*` plus adaptive icon XML in
  `mipmap-anydpi-v26/` and color in `values/ic_launcher_background.xml` (source: `icon_launcher/android`).
- Native Android launch screen is a plain `#00252A` background matching `AppColors.splashStart`
  (`drawable/launch_background.xml`, `drawable-v21/launch_background.xml`,
  `values/colors.xml`); Android 12+ (`values-v31` & `values-night-v31`) uses transparent
  `windowSplashScreenAnimatedIcon` so no built-in icon splash shows — only the Flutter
  `SplashPage` logo animation is displayed.
- Android notification small icon is monochrome `drawable-*/ic_stat_expirygo.png` (generated from
  `expirego-icon.webp`), referenced by `OsNotificationService` initialization and
  `AndroidNotificationDetails.icon`.
- Android home screen widget lives in `android/app/src/main/res/layout/expirygo_widget.xml`,
  `res/xml/expirygo_widget_info.xml`, `res/drawable/widget_background.xml`, and
  `ExpiryGoWidgetProvider.kt`; its Quick add button launches `MainActivity` with
  `quick_add=true`. `MainActivity` exposes method channel `expirygo/widget` (`getInitialAction`,
  and invokes `quickAdd` on `onNewIntent`); `HomePage` listens and opens `ProductFormPage` via the
  root navigator. Cold-start intent extras are consumed once by `HomePage`.
- Logo assets live in `assets/images/`: `expirego-icon.webp` (square icon mark) and
  `expirygo-text.webp` (wordmark, ~4:1). Paths are constants in `ConstantKeys`
  (`logoIconAsset`, `logoTextAsset`); sizes are in `AppSizes`.
- Use icon asset in Splash, Login, and Home hero (on white tile) and wordmark image in Splash
  and Home AppBar; keep icon and text separate in UI for crispness/localization.

## Export flow

- Active export/import: `ExcelExportRepositoryImpl` builds an `.xlsx` file via `excel` package
  with two sheets — **Products** (`Name, Batch, Category ID, Category, Expiry Date, Manufacture Date,
  Status, Quantity, Barcode, Location, Notes` with VLOOKUP into Categories) and **Categories** (`Category ID,
  Category Name, Icon Key, Reminder Days, Color`) — saves it in app documents, and `ExportPage`
  shares it with `share_plus`.
- Import: `ExcelImportRepositoryImpl.createTemplate()` builds a single-sheet **Products** template
  (`Name, Batch, Category, Expiry Date, Manufacture Date, Quantity, Barcode, Location, Notes`) with sample rows using
  existing categories. `previewProducts(bytes)` parses the sheet and returns `ImportPreview`
  (valid/skipped counts) without saving; `ExportPage` shows a preview dialog before confirming.
  `importProducts(bytes)` parses the Products sheet (or first sheet), matches Category by ID or
  stored name, auto-creates unknown categories with default icon/color/reminder days, validates
  name/expiry/category, saves products via `ProductRepository`, logs an `imported` activity, and
  returns `ImportResult(imported, skipped)`. After import reload products + categories.
- Google Sheets export (`GoogleSheetsRepository`) is currently disabled/commented for later; when
  re-enabled it creates one spreadsheet with Products + Categories tabs and shares via Drive.
- Keep auth, spreadsheet/file creation, row mapping, and sharing in
  `features/export/{data,domain,presentation}`; never put export logic in widgets.
- Map domain `Product` entities to a spreadsheet row in a domain/data mapper so export columns
  stay consistent.
- Handle auth failure, offline state, and API errors gracefully; show progress/results in the
  export page.

## Voice input

- Product name, expiry date, and manufacture date support voice input via `speech_to_text` using
  the phone's built-in speech recognition (no bundled AI model). Mic buttons live in those
  fields.
- Expiry and manufacture date speech is parsed by `ParseSpokenDate` (supports `dd/MM/yyyy`, ISO,
  `20 Desember 2026`, `December 20 2026`, and relative `today`/`hari ini`); show a localized
  error if parsing fails.
- Android requires `RECORD_AUDIO`/`INTERNET` permissions and the
  `android.speech.RecognitionService` query; iOS requires `NSMicrophoneUsageDescription` and
  `NSSpeechRecognitionUsageDescription` in `Info.plist`.
- Stop the `SpeechToText` session in `dispose` and show localized fallback errors.
- Pass `SpeechListenOptions(localeId: ...)` matching the effective app locale (from
  `_speech.locales()`), otherwise recognition defaults to the device/Google language. Changing
  the app language therefore also changes the microphone recognition language.

## UI sizing & design tokens

- Brand colors live in `AppColors` for the **2D cozy game** theme: `primary = #C96F4A`
  (terracotta seed), `fresh = #7BAE7F` (sage), `accent = #F2B35D` (honey), `background = #FFF6E6`
  (cream), `surfaceLight = #FFFCF5`, `darkBackground = #251C17`, `splashStart = #2B211B`,
  `splashEnd = #4B382C`, `cozyCocoa = #4A3428`. Theme derives its palette via
  `ColorScheme.fromSeed(..., dynamicSchemeVariant: DynamicSchemeVariant.vibrant)`, uses Nunito
  rounded typography, sticker-like cards with `outline` 2px border + soft shadow, pill
  buttons/chips/FAB, filled rounded inputs (`AppRadii.input = 18`), colorful switch/checkbox
  states, chunky outlined dialogs, floating rounded snackbars, and a warm cocoa bottom nav strip.
  Android native splash color matches `#2B211B`. All form inputs use `AppShapes.inputBorder`
  (radius `AppRadii.input` = 18) with theme filled/border states; custom cards (Home quick
  actions/category stats/StatCard, Settings account card, My Products card with photo frame and
  corner badge) use cozy thick outline `AppSizes.cardBorderWidth` + rounded corners + soft shadow.
  All sizes use AppSizes/AppRadii.
- **Theme style switcher**: `AppThemeStyle { cozy, modern }` + `AppPalette`/`AppPalettes`
  (`core/theme/theme_style.dart`), persisted via `ThemeStyleController`
  (`themeStyleControllerProvider`, key `theme_style`) and loaded in `ExpiryGoApp.initState`.
  Settings shows `Theme style` ChoiceChips `Cozy Game`/`Modern Business`; `MaterialApp` uses
  `AppTheme.forStyle(style, Brightness.light/dark)` with `themeMode` from `ThemeController`.
  Cozy = terracotta/sage/honey cream palette, vibrant scheme, Nunito, pill buttons/inputs radius
  18, thick 2px outlined cards/dialogs/nav strip, elevation 3; Modern = teal/white tonalSpot
  scheme, Inter, rectangular rounded buttons (radius 14), inputs radius 14, thin 1px borders,
  flat cards (elevation 0), subtle dialog/FAB elevation. `AppThemeTokens` ThemeExtension exposes
  style/palette/cardBorderWidth/cardBorderColor/cardRadius/photoRadius/cardElevation/inputRadius
  so custom cards (Home quick/category stats/StatCard, Settings account, My Products card/badge/
  photo), bottom nav, splash palette, crop UI, and coach tour follow the selected style.

- Never hardcode widget widths/heights, spacing/padding, border radii, icon/spinner sizes,
  durations, or colors inside pages/widgets.
- Use the constants in `lib/core/constants/app_constants.dart`:
  `AppSpacing.s2…s56`/`listBottom`, `AppSizes`, `AppRadii`, `AppColors`, `AppDurations`.
- Add a new constant there if a size/spacing value is genuinely new, then reference it.

## Localization (i18n)

- Supported languages: English (`lib/l10n/app_en.arb`) and Indonesian (`lib/l10n/app_id.arb`).
- Add every new user-facing string to both ARB files, then run `flutter gen-l10n`.
- In widgets use `context.l10n.someKey` (from `lib/core/l10n/l10n.dart`) — never hardcode UI
  text. `AppLocalizations.localizationsDelegates` and `supportedLocales` are wired in `app.dart`.
- Locale state lives in `localeControllerProvider` (`null` = follow system, `Locale('en')`,
  `Locale('id')`) and persists via `app_settings` (`locale` key), loaded by `ExpiryGoApp`. `LanguageToggle` is a menu with Follow system / English / Bahasa Indonesia,
  shown on Login, Register, Home, and Product Form.
- For controller errors expose an error enum/type and translate in the widget layer.

## Login flow

- Users currently sign in with email/password on `LoginPage`. Proton (`flutter_appauth`) and
  Google (`google_sign_in`) buttons are currently commented out (code retained for later).
- Email/password login checks the local `users` table (`users`: `id`, `email` UNIQUE,
  `password_hash`, `password_salt`, `created_at`). Passwords must always be stored salted and
  hashed via `PasswordHasher` (PBKDF2-HMAC-SHA256) — never plain text.
- If the email is not found on login, route to `RegisterPage` to create the local account.
- After a successful login or registration, redirect to `AppShellPage` (bottom navigation shell; Home is the first tab).
- On first launch (no valid session and `onboarding_seen` not set in `app_settings`), Splash
  routes to `OnboardingPage` (3 PageView slides with `animate_do` transitions, Skip/Next/Get
  started); finishing/skipping marks `onboarding_seen` and goes to `LoginPage`. Existing or
  logged-in users skip onboarding.
- Email login persists the session in `app_settings` (`auth_email`, `auth_last_active`).
  `SplashPage` calls `restoreSession()`: a valid session goes to `LockPage` when fingerprint app lock is enabled, otherwise `AppShellPage`; no session goes to `LoginPage`/`OnboardingPage`. Home touches `auth_last_active`; sessions inactive for more than
  `AppConstants.sessionInactivityDays` (30 days) are cleared automatically.
- Keep discovery/issuer, client id, redirect scheme, and token handling in
  `features/auth/{data,domain,presentation}`; never put auth logic in widgets.
- Initialize `google_sign_in` once through the shared `GoogleSignInService` in
  `lib/core/services/` (used by both login and export).
- Store tokens securely, refresh as needed, and handle cancellation/failure cleanly.

## New feature notes (stock, shopping, settings, categories, widget)

- **Settings persistence**: `AppSettingsLocalDatasource` (`core/services/app_settings_local_datasource.dart`)
  is the shared key/value access to the `app_settings` table. `ThemeController`
  (`core/theme/theme_controller.dart`) persists `ThemeMode.system/light/dark` under `theme_mode`;
  `LocaleController` persists `locale`; `ExpiryGoApp.initState` loads both without awaiting so
  startup/splash is not blocked.
- **Fingerprint app lock**: `AppLockService` (`core/services/app_lock_service.dart`) uses
  `local_auth` via a `BiometricAuthenticator` abstraction (provider
  `biometricAuthenticatorProvider`), and persists the enabled flag under
  `app_lock_fingerprint_enabled` in `app_settings`. Settings enables it only after
  availability check + successful authentication; disabling just clears the flag. Splash routes
  signed-in sessions to `LockPage` when enabled; LockPage automatically prompts for fingerprint
  (`biometricOnly: true`) and opens `AppShellPage` on success, showing localized unavailable/fail
  messages otherwise. Android setup: `MainActivity` extends `FlutterFragmentActivity`,
  `USE_BIOMETRIC` permission in manifest, AppCompat DayNight theme parents; iOS needs
  `NSFaceIDUsageDescription` in `Info.plist`. Tests inject `_FakeAuthenticator`.
- **Feedback form**: Settings has a "Send feedback" tile opening the matching Google Form with
  `url_launcher` (`LaunchMode.externalApplication`). The page picks
  `AppConstants.feedbackFormUrlId` when the active locale is Indonesian, otherwise
  `AppConstants.feedbackFormUrlEn`; both come from `--dart-define=FEEDBACK_FORM_URL_ID=...` /
  `FEEDBACK_FORM_URL_EN=...` or the constant defaults. Until replaced (contains
  `REPLACE_WITH_YOUR`) the page shows a localized "not configured" snackbar. Android manifest
  queries include the https VIEW intent so external browsing resolves.
- **Date format**: `DateFormatStyle` (`DateFormatter` in `core/utils/date_formatter.dart`:
  `ymd` = `yyyy/MM/dd`, `mdy` = `MM/dd/yyyy`, `dmy` = `dd/MM/yyyy`) is persisted under
  `date_format` via `DateFormatController` (`core/utils/date_format_controller.dart`), loaded in
  `ExpiryGoApp.initState`, chosen with ChoiceChips in Settings, and read with
  `ref.watch(dateFormatControllerProvider)` wherever dates are shown (Home upcoming list,
  Products card, ProductForm, Notifications, Activity history, OS notification bodies via
  `syncOsNotifications(dateFormat: ...)`). Excel export/template keep ISO dates via
  `DateFormatter.formatIsoDate`.
- **Settings tab**: `SettingsPage` holds account card + logout, theme `SegmentedButton`, language
  `LanguageToggle`, fingerprint lock switch, links to Categories, Excel Export & Import, Activity history, and
  Rate app + version footer. Home no longer contains the account card/logout, Rate app button, or
  version footer.
- **Products search/filter/actions**: `ProductsPage` has a search field (name/batch), status
  ChoiceChips (all/safe/expiring soon/expired initialized from `initialStatus`), category/sort
  filters, and a card overflow menu for Use 1 / Mark as used up / Restock / Edit / Delete.
  `ProductsController` records activity via `activityRepositoryProvider` on save/delete/use/restock
  and updates quantity (null quantity treated as 0 for use/restock; Use 1 only enabled when qty > 0).
- **Activity history**: `activity_log` table (`type`, `product_name`, `quantity_change`,
  `created_at`) + `ActivityController` + `ActivityHistoryPage` (newest first, clear with confirm).
  `ActivityType`: added, updated, deleted, used, restocked, imported.
- **Shopping list**: `shopping_items` table (`name`, `quantity`, `product_id`, `unit`, `mark`,
  `is_restock`, `created_at`; migrations add `product_id`/`unit`/`mark`/`is_restock` and copy
  legacy `is_checked` into `mark`). `shopping_items.product_id` stores the **batch id**
  (`Product.id`); restock new-batch template carries `product.productId` (master id). `mark` is the canonical bought flag (model falls back to `is_checked` for old rows);
  UI checkbox has tooltips `Mark as bought`/`Bought`. + `ShoppingController` + `ShoppingPage` (tab). Manual
  add dialog (unlinked), checklist toggle/delete, "Add out-of-stock products" pulls products with
  `quantity <= 0` and stores their `product.id` (dedup by product id/name), linked items show
  "Linked to product" and a restock icon that opens a quantity dialog, calls
  `ProductsController.restock`, marks the shopping item checked and shows a snackbar.
  Restocking a product from My Products does not immediately change stock: `_restock` adds a
  pending request via `ShoppingController.addRestockRequest(product, amount)` (`is_restock = 1`),
  shown as "Restock request" with an approve icon on ShoppingPage. Approving opens
  `_approveRestock` choices: "Add to the same product" calls `ProductsController.restock` then
  marks the request done; "Create new product with a different batch" opens `ProductFormPage`
  with `template:` (name/category/quantity/location/barcode/photo/notes prefilled, batch/expiry
  blank for a new batch), marks the request done after successful save. Regular linked out-of-stock
  items keep the direct restock action. Share as text via `share_plus`.
  Voice add uses the mic button in the shopping AppBar (`speech_to_text`, locale matched to the
  active app language) and `ParseSpokenShoppingItem` (`domain/usecases/`): parses trailing or
  leading quantity/unit (`telur 2kg`, `susu 1 liter`, `dua kg telur`, or name only), stores
  `quantity` + `unit`, and shows a localized added/invalid snackbar.
- **Second reminder milestone**: `CategoryFormPage` and the category reminder dialog accept an
  optional second reminder days value (`secondaryReminderDays`); validation rejects non-positive
  values or values equal to the primary threshold. Stored in `categories.reminder_days_secondary`.
- **Categories edit/delete**: `CategoryFormPage(category: ...)` supports editing existing
  categories (prefill name, reminder days, icon or emoji, color; duplicate check excludes itself)
  via `CategoryRepository.updateCategory`. `CategoryPage` tap opens edit; timer icon edits
  reminder days; overflow menu deletes with a replacement-category dropdown, reassigning products
  (`DELETE` category + `UPDATE products SET category_id` in one transaction). Refresh products +
  in-app/OS notifications after any category change.
- **Home**: upcoming list shows next 5 products whose status != safe sorted by expiry date
  (category badge + status chip, tap opens filtered products), plus category breakdown and quick
  actions. Account card/logout moved to Settings; Home coach tour no longer highlights account.
- **Bottom nav shell**: `AppShellPage` uses `PersistentTabView` with `Style1BottomNavBar` and
  four tabs Home, Products, Shopping, Settings; `backgroundColor` and `NavBarDecoration` follow
  the active theme. Login/Register/Splash route to `AppShellPage`; logout uses
  `rootNavigator: true` pushAndRemoveUntil to `LoginPage`.
- **ProductsPage as tab**: it is used both as a shell tab and pushed filtered page; `_selectedStatus`
  initializes from `widget.initialStatus` and can be changed via status chips.

## Common workflows

- **Add a feature**: create `lib/features/<feature>/{data,domain,presentation}`, add entity +
  repository interface in `domain`, implementation in `data`, page/controller in `presentation`,
  define Riverpod providers beside the controller/repository and consume them with
  `ConsumerWidget`/`ConsumerStatefulWidget` + `ref.watch`/`ref.read`.
- **State management**: use `flutter_riverpod` — `Notifier` + `NotifierProvider` for feature
  state, `Provider` for dependencies; never use `provider`/`ChangeNotifier`.
- **Add a widget**: feature-specific → `features/<feature>/presentation/widgets/`; reusable →
  `lib/core/widgets/`.
- **Write tests**: mirror the feature tree under `test/features/<feature>/` (shared services under
  `test/core/`). Add widget tests for pages, unit tests for domain/usecases/models/services
  (e.g. `app_lock_service_test.dart`, `activity_model_test.dart`, `shopping_item_model_test.dart`,
  `excel_import_repository_impl_test.dart`).
- **Home**: gradient hero header, clickable gradient stat cards (total opens all products;
  expiring/expired open `ProductsPage(initialStatus: ...)`), expiry distribution bar, upcoming
  expiry list (next 5), horizontal category breakdown (`categoryProductCount`), and colorful
  quick actions to Products, Categories, and Export. Account/logout lives in Settings tab.
- **Coach marks**: `tutorial_coach_mark` highlights Home (bell, hero, stats) and
  manual tours are triggered from AppBar help icons on My Products (export icon, FAB, filter bar,
  first card), Categories (FAB, first category edit reminder), and Excel Export & Import (export,
  template, import buttons). Shared helpers live in `core/widgets/coach_content.dart` and
  `core/utils/coach_tour.dart`. Home's tour auto-shows once (`home_coach_seen` flag via
  `HomeCoachLocalDatasource`); the others are manual only. Targets use `GlobalKey`s; pages with
  potentially offscreen targets scroll to top first and keep targets in the tree
  (`SingleChildScrollView` where needed).
- **Product list**: supports search (name/batch), category filter, status filter chips, and sorting by expiry date (soonest/latest), created date (newest/oldest), and category name; keep filter/sort state in `ProductsPage`.

## Validation

Before finishing any change, run:

```bash
flutter analyze
flutter test
```

Fix all errors and warnings before considering the task done. Use `flutter run` to manually
verify UI/notification behavior.
