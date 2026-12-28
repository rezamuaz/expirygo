// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'ExpiryGo';

  @override
  String get splashTagline => 'Track your products before they expire';

  @override
  String get welcomeTitle => 'Welcome to ExpiryGo';

  @override
  String get loginSubtitle =>
      'Sign in to keep your products and expiry reminders in one place.';

  @override
  String get emailLabel => 'Email';

  @override
  String get passwordLabel => 'Password';

  @override
  String get confirmPasswordLabel => 'Confirm password';

  @override
  String get emailRequired => 'Email is required';

  @override
  String get emailInvalid => 'Enter a valid email';

  @override
  String get passwordRequired => 'Password is required';

  @override
  String get passwordTooShort => 'Password must be at least 6 characters';

  @override
  String get confirmPasswordRequired => 'Please confirm your password';

  @override
  String get passwordsDoNotMatch => 'Passwords do not match';

  @override
  String get signInWithEmail => 'Sign in with Email';

  @override
  String get signingIn => 'Signing in...';

  @override
  String get createAccountPrompt => 'New here? Create an account';

  @override
  String get orContinueWith => 'or continue with';

  @override
  String get continueWithProton => 'Continue with Proton';

  @override
  String get continueWithGoogle => 'Continue with Google';

  @override
  String get dataStoredOnDevice => 'Your products are stored on this device.';

  @override
  String get registerAppBarTitle => 'Create Account';

  @override
  String get registerTitle => 'Create your local account';

  @override
  String get registerSubtitle =>
      'Your account is stored only on this device. Passwords are salted and hashed.';

  @override
  String get createAccount => 'Create account';

  @override
  String get creatingAccount => 'Creating account...';

  @override
  String get homeWelcome => 'Welcome back';

  @override
  String get homeSubtitle => 'Here is a quick look at your saved products.';

  @override
  String get statTotal => 'Total';

  @override
  String get statExpiring => 'Expiring';

  @override
  String get statExpired => 'Expired';

  @override
  String safeCountMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count products are still safe to use.',
      one: '1 product is still safe to use.',
    );
    return '$_temp0';
  }

  @override
  String get quickActions => 'Quick actions';

  @override
  String get myProducts => 'My Products';

  @override
  String get myProductsSubtitle => 'Add, edit, and track your products';

  @override
  String get exportSheets => 'Export to Google Sheets';

  @override
  String get exportSheetsSubtitle => 'Create a spreadsheet and share it';

  @override
  String get tryAgain => 'Try again';

  @override
  String get addProduct => 'Add product';

  @override
  String get noProductsTitle => 'No products yet';

  @override
  String get noProductsSubtitle =>
      'Add products and their expiry dates to start tracking.';

  @override
  String get deleteProductTitle => 'Delete product?';

  @override
  String deleteProductConfirm(String name) {
    return 'Remove \"$name\" from your list?';
  }

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String get edit => 'Edit';

  @override
  String expiresOn(String date) {
    return 'Expires $date';
  }

  @override
  String expiresOnWithQty(String date, int quantity) {
    return 'Expires $date • Qty $quantity';
  }

  @override
  String get addProductTitle => 'Add Product';

  @override
  String get editProductTitle => 'Edit Product';

  @override
  String get batchLabel => 'Batch';

  @override
  String get batchRequired => 'Batch is required';

  @override
  String batchValue(String batch) {
    return 'Batch $batch';
  }

  @override
  String get productNameLabel => 'Product name';

  @override
  String get nameRequired => 'Name is required';

  @override
  String get voiceInputTooltip => 'Input with voice';

  @override
  String get voiceInputUnavailable =>
      'Speech recognition is not available on this device.';

  @override
  String get voiceInputError => 'Voice input failed. Please try again.';

  @override
  String get expiryVoiceTooltip => 'Input expiry date with voice';

  @override
  String get expiryVoiceInvalid =>
      'Could not understand the date. Try saying e.g. 20 December 2026 or today.';

  @override
  String get expiryDateLabel => 'Expiry date';

  @override
  String get expiryDateRequired => 'Expiry date is required';

  @override
  String get selectExpiryDate => 'Select expiry date';

  @override
  String get quantityLabel => 'Quantity (optional)';

  @override
  String get quantityInvalid => 'Enter a valid quantity';

  @override
  String get notesLabel => 'Notes (optional)';

  @override
  String get saveProduct => 'Save product';

  @override
  String get saving => 'Saving...';

  @override
  String get statusExpired => 'Expired';

  @override
  String get statusExpiringSoon => 'Expiring soon';

  @override
  String get statusSafe => 'Safe';

  @override
  String get exportTitle => 'Export to Google Sheets';

  @override
  String get exportHeadline => 'Share your products as a Google Spreadsheet';

  @override
  String exportCountMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count products will be exported to a new spreadsheet.',
      one: '1 product will be exported to a new spreadsheet.',
    );
    return '$_temp0';
  }

  @override
  String get shareEmailLabel => 'Share with Google email (optional)';

  @override
  String get shareEmailHelper =>
      'The spreadsheet will be shared as editor with this account.';

  @override
  String get exporting => 'Exporting...';

  @override
  String get exportButton => 'Export to Google Sheets';

  @override
  String get exportNoProducts => 'Add at least one product before exporting.';

  @override
  String get spreadsheetReady => 'Spreadsheet ready';

  @override
  String get copyLink => 'Copy link';

  @override
  String get invalidGoogleEmail => 'Enter a valid Google email address.';

  @override
  String get linkCopied => 'Spreadsheet link copied.';

  @override
  String get authErrorCancelled => 'Sign in was cancelled.';

  @override
  String get authErrorProton => 'Proton sign in failed.';

  @override
  String get authErrorGoogle => 'Google sign in failed.';

  @override
  String authErrorUserNotFound(String email) {
    return 'No account found for $email.';
  }

  @override
  String get authErrorInvalidCredentials =>
      'Incorrect password. Please try again.';

  @override
  String authErrorEmailExists(String email) {
    return 'An account with $email already exists.';
  }

  @override
  String get genericError => 'Something went wrong. Please try again.';

  @override
  String get changeLanguage => 'Change language';

  @override
  String get languageAuto => 'Auto';

  @override
  String get languageSystem => 'Follow system';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageIndonesian => 'Bahasa Indonesia';

  @override
  String get categoriesTitle => 'Categories';

  @override
  String get categoriesSubtitle => 'Create and manage categories';

  @override
  String get categoryLabel => 'Category';

  @override
  String get selectCategory => 'Select category';

  @override
  String get categoryRequired => 'Category is required';

  @override
  String get manageCategories => 'Manage categories';

  @override
  String get createCategoryTitle => 'Create category';

  @override
  String get categoryNameLabel => 'Category name';

  @override
  String get categoryNameRequired => 'Category name is required';

  @override
  String get categoryNameExists => 'Category name already exists';

  @override
  String get categoryIconLabel => 'Choose icon';

  @override
  String get categoryColorLabel => 'Choose color';

  @override
  String get categoryEmojiLabel => 'Or type your own emoji/icon';

  @override
  String get categoryEmojiHint => 'e.g. 🧴 🖌️ 🚗';

  @override
  String get categoryReminderLabel => 'Reminder before expiry';

  @override
  String get editReminderDaysTitle => 'Edit reminder days';

  @override
  String get editReminderTooltip => 'Edit reminder days';

  @override
  String get saveAction => 'Save';

  @override
  String get categoryReminderCustomLabel => 'Custom days';

  @override
  String get categoryReminderInvalid => 'Enter a valid number of days (min 1)';

  @override
  String reminderDaysValue(int days) {
    return '$days days';
  }

  @override
  String categoryReminderSummary(int days) {
    return 'Reminder $days days before expiry';
  }

  @override
  String get saveCategory => 'Save category';

  @override
  String get noCategoriesTitle => 'No categories yet';

  @override
  String get noCategoriesSubtitle =>
      'Create a category to organize your products.';

  @override
  String get addCategory => 'Add category';

  @override
  String get clearDate => 'Clear date';

  @override
  String get categoryFood => 'Food';

  @override
  String get categoryDrink => 'Drinks';

  @override
  String get categoryKitchen => 'Kitchen staples';

  @override
  String get categoryFresh => 'Fresh produce';

  @override
  String get categoryFrozen => 'Frozen food';

  @override
  String get categoryBaby => 'Baby & formula';

  @override
  String get categoryHealth => 'Medicine & vitamins';

  @override
  String get categoryCosmetic => 'Cosmetics';

  @override
  String get categoryCleaning => 'Cleaning supplies';

  @override
  String get categoryPet => 'Pet supplies';

  @override
  String get categoryEgg => 'Eggs & dairy';

  @override
  String get categoryOther => 'Other';

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String get notificationsTooltip => 'Notifications';

  @override
  String get noNotificationsTitle => 'No notifications';

  @override
  String get noNotificationsSubtitle =>
      'Reminders from expiring products will appear here.';

  @override
  String get notificationExpiringTitle => 'Expiring soon';

  @override
  String get notificationExpiredTitle => 'Expired';

  @override
  String notificationExpiringBody(String name, String batch, String date) {
    return '$name (batch $batch) expires on $date.';
  }

  @override
  String notificationExpiredBody(String name, String batch, String date) {
    return '$name (batch $batch) expired on $date.';
  }

  @override
  String get allCategories => 'All categories';

  @override
  String get sortByLabel => 'Sort by';

  @override
  String get sortExpirySoonest => 'Expiry date (soonest)';

  @override
  String get sortExpiryLatest => 'Expiry date (latest)';

  @override
  String get sortCreatedNewest => 'Created date (newest)';

  @override
  String get sortCreatedOldest => 'Created date (oldest)';

  @override
  String get sortCategory => 'Category name';

  @override
  String get noFilteredProductsTitle => 'No products match this filter';

  @override
  String get noFilteredProductsSubtitle =>
      'Try another category or change the sort.';

  @override
  String get quantityDisplayLabel => 'Quantity';

  @override
  String get categoryStatsTitle => 'By category';

  @override
  String categoryProductCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count products',
      one: '1 product',
    );
    return '$_temp0';
  }

  @override
  String get exportExcelTitle => 'Export to Excel';

  @override
  String get exportExcelHeadline => 'Export your products as an Excel file';

  @override
  String get exportExcelSubtitle => 'Create an Excel file and share it';

  @override
  String excelExportCountMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count products will be exported to an Excel file.',
      one: '1 product will be exported to an Excel file.',
    );
    return '$_temp0';
  }

  @override
  String get excelFileReady => 'Excel file ready';

  @override
  String get excelShareHint =>
      'Share or save the Excel file using the share sheet.';

  @override
  String get shareFile => 'Share file';

  @override
  String get excelDataTitle => 'Excel Export & Import';

  @override
  String get excelDataSubtitle => 'Export products or import from a template';

  @override
  String get importExcelTitle => 'Import from Excel';

  @override
  String get importExcelHint =>
      'Use the template with example data and existing categories. All data in one Products sheet.';

  @override
  String get importExcelButton => 'Import Excel';

  @override
  String get downloadTemplateButton => 'Download template';

  @override
  String importResultMessage(int imported, int skipped) {
    return 'Imported $imported products, skipped $skipped rows.';
  }

  @override
  String get onboardingTitle1 => 'Keep every product fresh';

  @override
  String get onboardingBody1 =>
      'Save products with batch, quantity, manufacture date, and expiry date. One product name can have multiple batches.';

  @override
  String get onboardingTitle2 => 'Reminders that fit each category';

  @override
  String get onboardingBody2 =>
      'Every category has its own reminder days. You can also fill product names and dates by voice.';

  @override
  String get onboardingTitle3 => 'Export and import with Excel';

  @override
  String get onboardingBody3 =>
      'Export products to an Excel file, share it, or import new products from the template.';

  @override
  String get onboardingSkip => 'Skip';

  @override
  String get onboardingBack => 'Back';

  @override
  String get onboardingNext => 'Next';

  @override
  String get onboardingGetStarted => 'Get started';

  @override
  String get accountSignedInAs => 'Signed in as';

  @override
  String get logout => 'Log out';

  @override
  String get logoutConfirmTitle => 'Log out?';

  @override
  String get logoutConfirmMessage =>
      'You will need to sign in again to access your products on the next launch.';

  @override
  String get coachTooltip => 'Show tutorial';

  @override
  String get coachNotificationsTitle => 'Notifications';

  @override
  String get coachNotificationsBody =>
      'Reminders for expiring and expired products appear here.';

  @override
  String get coachAccountTitle => 'Your account';

  @override
  String get coachAccountBody =>
      'Your signed-in email is shown here, with a Logout button.';

  @override
  String get coachHeroTitle => 'Welcome to ExpiryGo';

  @override
  String get coachHeroBody => 'This is your dashboard header.';

  @override
  String get coachStatsTitle => 'Product statistics';

  @override
  String get coachStatsBody =>
      'Tap Total, Expiring, or Expired cards to see those products.';

  @override
  String get coachTapHint => 'Tap anywhere to continue';

  @override
  String get coachProductsExportTitle => 'Export & Import Excel';

  @override
  String get coachProductsExportBody =>
      'Open Excel export, template, and import here.';

  @override
  String get coachProductsAddTitle => 'Add product';

  @override
  String get coachProductsAddBody =>
      'Tap here to add a new product with batch and expiry date.';

  @override
  String get coachProductsFilterTitle => 'Filter and sort';

  @override
  String get coachProductsFilterBody =>
      'Filter products by category, or sort by expiry date, created date, or category.';

  @override
  String get coachProductsCardTitle => 'Product card';

  @override
  String get coachProductsCardBody =>
      'Tap the card to edit, or use the menu to edit or delete.';

  @override
  String get coachCategoriesAddTitle => 'Add category';

  @override
  String get coachCategoriesAddBody =>
      'Create a custom category with icon, color, and reminder days.';

  @override
  String get coachCategoriesEditTitle => 'Edit reminder days';

  @override
  String get coachCategoriesEditBody =>
      'Tap a category or its pencil icon to change its reminder days.';

  @override
  String get coachExcelExportTitle => 'Export to Excel';

  @override
  String get coachExcelExportBody =>
      'Create an Excel file with Products and Categories sheets, then share it.';

  @override
  String get coachExcelTemplateTitle => 'Download template';

  @override
  String get coachExcelTemplateBody =>
      'Get a one-sheet Products template with sample rows and existing categories.';

  @override
  String get coachExcelImportTitle => 'Import from Excel';

  @override
  String get coachExcelImportBody =>
      'Pick an .xlsx file to add products from the template or exported file.';

  @override
  String appVersion(String version) {
    return 'Version $version';
  }

  @override
  String get rateApp => 'Rate on F-Droid';

  @override
  String get navHome => 'Home';

  @override
  String get navProducts => 'Products';

  @override
  String get navShopping => 'Shopping';

  @override
  String get navSettings => 'Settings';

  @override
  String get themeSectionTitle => 'Theme';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get languageLabel => 'Language';

  @override
  String get appLockTitle => 'Fingerprint lock';

  @override
  String get appLockSubtitle => 'Require fingerprint when opening the app';

  @override
  String get unlock => 'Unlock';

  @override
  String get searchProductsHint =>
      'Search product name, batch, barcode, or location';

  @override
  String get statusFilterLabel => 'Status';

  @override
  String get allStatuses => 'All';

  @override
  String get clearSearch => 'Clear search';

  @override
  String get useOne => 'Use 1';

  @override
  String get markUsedUp => 'Mark as used up';

  @override
  String get restock => 'Restock...';

  @override
  String get restockTitle => 'Restock product';

  @override
  String get restockAmountLabel => 'Add quantity';

  @override
  String get activityAdded => 'Added product';

  @override
  String get activityUpdated => 'Updated product';

  @override
  String get activityDeleted => 'Deleted product';

  @override
  String get activityUsed => 'Used stock';

  @override
  String get activityRestocked => 'Restocked';

  @override
  String get activityImported => 'Imported from Excel';

  @override
  String get historyTitle => 'Activity history';

  @override
  String get historyEmptyTitle => 'No activity yet';

  @override
  String get historyEmptySubtitle => 'Product changes will appear here.';

  @override
  String get clearHistory => 'Clear history';

  @override
  String get clearHistoryConfirm => 'Clear all activity history?';

  @override
  String get shoppingTitle => 'Shopping List';

  @override
  String get shoppingEmptyTitle => 'Shopping list is empty';

  @override
  String get shoppingEmptySubtitle =>
      'Add items manually or from out-of-stock products.';

  @override
  String get addShoppingItem => 'Add item';

  @override
  String get shoppingItemNameLabel => 'Item name';

  @override
  String get shoppingItemNameRequired => 'Item name is required';

  @override
  String get addLowStockButton => 'Add out-of-stock products';

  @override
  String get shareShoppingList => 'Share list';

  @override
  String get shoppingListShareTitle => 'Shopping List';

  @override
  String get shoppingListEmptyShare => 'Shopping list is empty.';

  @override
  String get upcomingExpiriesTitle => 'Upcoming expiries';

  @override
  String get editCategoryTitle => 'Edit category';

  @override
  String get deleteCategoryTitle => 'Delete category?';

  @override
  String get reassignCategoryLabel => 'Move products to';

  @override
  String get noReplacementCategory => 'Can\'t delete the only category.';

  @override
  String get importPreviewTitle => 'Import preview';

  @override
  String get importConfirm => 'Import';

  @override
  String lowStockAddedMessage(int count) {
    return '$count items added from out-of-stock products.';
  }

  @override
  String deleteCategoryMessage(String name) {
    return 'Delete \"$name\"? Products using this category will be moved to another category.';
  }

  @override
  String importPreviewMessage(int valid, int skipped) {
    return '$valid products ready to import, $skipped rows will be skipped.';
  }

  @override
  String get reminderNone => 'None';

  @override
  String get secondaryReminderLabel => 'Second reminder (optional)';

  @override
  String get secondaryReminderInvalid =>
      'Enter a number of days, or leave empty';

  @override
  String get unlockWithFingerprint => 'Unlock with fingerprint';

  @override
  String get fingerprintReason => 'Scan your fingerprint to open ExpiryGo';

  @override
  String get fingerprintUnavailable =>
      'Fingerprint is not available or not enrolled on this device';

  @override
  String get fingerprintFailed => 'Fingerprint not recognized. Try again.';

  @override
  String get feedbackTitle => 'Send feedback';

  @override
  String get feedbackSubtitle => 'Opens Google Form in your browser';

  @override
  String get feedbackFormNotConfigured =>
      'Feedback form link is not configured yet.';

  @override
  String get feedbackOpenFailed => 'Couldn\'t open the feedback form.';

  @override
  String get shoppingLinkedProduct => 'Linked to product';

  @override
  String productRestockedMessage(String name) {
    return '$name restocked';
  }

  @override
  String get disableNotifications => 'Turn off notifications';

  @override
  String get enableNotifications => 'Turn on notifications';

  @override
  String get notificationsDisabled => 'Notifications off for this product';

  @override
  String get dueToday => 'Due today';

  @override
  String get remainingDayUnit => 'days';

  @override
  String get dateFormatLabel => 'Date format';

  @override
  String get dateFormatYmd => 'yyyy/MM/dd';

  @override
  String get dateFormatMdy => 'MM/dd/yyyy';

  @override
  String get dateFormatDmy => 'dd/MM/yyyy';

  @override
  String get manufactureVoiceTooltip => 'Input manufacture date with voice';

  @override
  String get manufactureVoiceInvalid =>
      'Could not understand the date. Try saying e.g. 20 December 2026 or today.';

  @override
  String get manufactureDateLabel => 'Manufacture date (optional)';

  @override
  String get selectManufactureDate => 'Select manufacture date';

  @override
  String manufacturedOn(String date) {
    return 'Manufactured $date';
  }

  @override
  String get manufactureDateDisplayLabel => 'Manufacture date';

  @override
  String get shelfLifeLabel => 'Shelf life (days, optional)';

  @override
  String get shelfLifeHint =>
      'Fill to calculate expiry date automatically from manufacture date.';

  @override
  String get shelfLifeInvalid => 'Enter a valid number of days';

  @override
  String get shelfLifeNeedsManufacture => 'Select manufacture date first';

  @override
  String get locationLabel => 'Location (optional)';

  @override
  String get locationHint => 'e.g. Fridge, shelf A';

  @override
  String get photoLabel => 'Product photo (optional)';

  @override
  String get photoGallery => 'Gallery';

  @override
  String get photoCamera => 'Camera';

  @override
  String get photoRemove => 'Remove photo';

  @override
  String get photoCropTitle => 'Crop photo';

  @override
  String get photoError => 'Could not process the photo';

  @override
  String get barcodeLabel => 'Barcode / QR (optional)';

  @override
  String get scanBarcode => 'Scan barcode / QR';

  @override
  String get barcodeScanFailed => 'Failed to read the barcode';

  @override
  String barcodeAlreadyUsed(String name) {
    return 'Barcode is already used by $name';
  }

  @override
  String get voiceAddShoppingItem => 'Add shopping item by voice';

  @override
  String get voiceShoppingItemInvalid =>
      'Could not understand the item. Try e.g. telur 2kg.';

  @override
  String get markPurchased => 'Mark as bought';

  @override
  String get markedPurchased => 'Bought';

  @override
  String shoppingItemAddedMessage(String name) {
    return 'Added $name';
  }

  @override
  String get restockRequestLabel => 'Restock request';

  @override
  String get restockAddToShoppingHint =>
      'Restock requests go to the Shopping list for approval.';

  @override
  String get approveRestockTitle => 'Approve restock';

  @override
  String get restockSameItem => 'Add to the same product';

  @override
  String get restockNewBatch => 'Create new product with a different batch';

  @override
  String restockRequestAdded(String name) {
    return '$name restock added to the Shopping list';
  }

  @override
  String approveRestockMessage(String name, int quantity) {
    return 'Apply restock for $name ($quantity)?';
  }

  @override
  String get addAsLabel => 'Add as';

  @override
  String get newProductOption => 'New product';

  @override
  String get inheritProductHint =>
      'Product info (name, category, barcode, photo) is inherited from the selected product. Fill only the new batch details.';

  @override
  String get selectProductTitle => 'Select product';

  @override
  String get searchProductHint => 'Search product name or barcode';

  @override
  String get noMatchingProducts => 'No matching products';

  @override
  String get themeStyleLabel => 'Theme style';

  @override
  String get themeStyleCozy => 'Cozy Game';

  @override
  String get themeStyleModern => 'Modern Business';

  @override
  String get qtyShort => 'Qty';

  @override
  String daysLeftPill(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days left',
      one: '1 day left',
    );
    return '$_temp0';
  }

  @override
  String get moreOptions => 'More options';

  @override
  String get mfgShort => 'MFG';

  @override
  String get expShort => 'EXP';

  @override
  String get dateFormatDmmmYyyy => 'd MMM yyyy';

  @override
  String get dateFormatMmmDyyyy => 'MMM d, yyyy';

  @override
  String get restockSelectBatchTitle => 'Select batch';

  @override
  String restockSelectBatchMessage(String name) {
    return 'Choose which batch to restock for $name';
  }

  @override
  String get restockNewBatchOption => 'New batch';

  @override
  String get exportShoppingExcelTitle => 'Export shopping list to Excel';

  @override
  String get exportShoppingExcelHeadline =>
      'Export unmarked shopping items as an Excel file';

  @override
  String excelShoppingExportCountMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count unmarked items will be exported to an Excel file.',
      one: '1 unmarked item will be exported to an Excel file.',
      zero: 'No unmarked shopping items.',
    );
    return '$_temp0';
  }

  @override
  String get exportNoShoppingItems => 'No unmarked shopping items to export.';

  @override
  String get shoppingListEmptyExport => 'No unmarked shopping items to export.';

  @override
  String get coachProductNotificationTitle => 'Product notification';

  @override
  String get coachProductNotificationBody =>
      'Tap the bell on a product card to turn its expiry reminder on or off.';
}
