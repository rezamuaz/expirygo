import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_id.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('id'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'ExpiryGo'**
  String get appTitle;

  /// No description provided for @splashTagline.
  ///
  /// In en, this message translates to:
  /// **'Track your products before they expire'**
  String get splashTagline;

  /// No description provided for @welcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome to ExpiryGo'**
  String get welcomeTitle;

  /// No description provided for @loginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to keep your products and expiry reminders in one place.'**
  String get loginSubtitle;

  /// No description provided for @emailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get emailLabel;

  /// No description provided for @passwordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get passwordLabel;

  /// No description provided for @confirmPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get confirmPasswordLabel;

  /// No description provided for @emailRequired.
  ///
  /// In en, this message translates to:
  /// **'Email is required'**
  String get emailRequired;

  /// No description provided for @emailInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email'**
  String get emailInvalid;

  /// No description provided for @passwordRequired.
  ///
  /// In en, this message translates to:
  /// **'Password is required'**
  String get passwordRequired;

  /// No description provided for @passwordTooShort.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 6 characters'**
  String get passwordTooShort;

  /// No description provided for @confirmPasswordRequired.
  ///
  /// In en, this message translates to:
  /// **'Please confirm your password'**
  String get confirmPasswordRequired;

  /// No description provided for @passwordsDoNotMatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get passwordsDoNotMatch;

  /// No description provided for @signInWithEmail.
  ///
  /// In en, this message translates to:
  /// **'Sign in with Email'**
  String get signInWithEmail;

  /// No description provided for @signingIn.
  ///
  /// In en, this message translates to:
  /// **'Signing in...'**
  String get signingIn;

  /// No description provided for @createAccountPrompt.
  ///
  /// In en, this message translates to:
  /// **'New here? Create an account'**
  String get createAccountPrompt;

  /// No description provided for @orContinueWith.
  ///
  /// In en, this message translates to:
  /// **'or continue with'**
  String get orContinueWith;

  /// No description provided for @continueWithProton.
  ///
  /// In en, this message translates to:
  /// **'Continue with Proton'**
  String get continueWithProton;

  /// No description provided for @continueWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get continueWithGoogle;

  /// No description provided for @dataStoredOnDevice.
  ///
  /// In en, this message translates to:
  /// **'Your products are stored on this device.'**
  String get dataStoredOnDevice;

  /// No description provided for @registerAppBarTitle.
  ///
  /// In en, this message translates to:
  /// **'Create Account'**
  String get registerAppBarTitle;

  /// No description provided for @registerTitle.
  ///
  /// In en, this message translates to:
  /// **'Create your local account'**
  String get registerTitle;

  /// No description provided for @registerSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your account is stored only on this device. Passwords are salted and hashed.'**
  String get registerSubtitle;

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get createAccount;

  /// No description provided for @creatingAccount.
  ///
  /// In en, this message translates to:
  /// **'Creating account...'**
  String get creatingAccount;

  /// No description provided for @homeWelcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get homeWelcome;

  /// No description provided for @homeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Here is a quick look at your saved products.'**
  String get homeSubtitle;

  /// No description provided for @statTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get statTotal;

  /// No description provided for @statExpiring.
  ///
  /// In en, this message translates to:
  /// **'Expiring'**
  String get statExpiring;

  /// No description provided for @statExpired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get statExpired;

  /// No description provided for @safeCountMessage.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 product is still safe to use.} other{{count} products are still safe to use.}}'**
  String safeCountMessage(int count);

  /// No description provided for @quickActions.
  ///
  /// In en, this message translates to:
  /// **'Quick actions'**
  String get quickActions;

  /// No description provided for @myProducts.
  ///
  /// In en, this message translates to:
  /// **'My Products'**
  String get myProducts;

  /// No description provided for @myProductsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Add, edit, and track your products'**
  String get myProductsSubtitle;

  /// No description provided for @exportSheets.
  ///
  /// In en, this message translates to:
  /// **'Export to Google Sheets'**
  String get exportSheets;

  /// No description provided for @exportSheetsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Create a spreadsheet and share it'**
  String get exportSheetsSubtitle;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// No description provided for @addProduct.
  ///
  /// In en, this message translates to:
  /// **'Add product'**
  String get addProduct;

  /// No description provided for @noProductsTitle.
  ///
  /// In en, this message translates to:
  /// **'No products yet'**
  String get noProductsTitle;

  /// No description provided for @noProductsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Add products and their expiry dates to start tracking.'**
  String get noProductsSubtitle;

  /// No description provided for @deleteProductTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete product?'**
  String get deleteProductTitle;

  /// No description provided for @deleteProductConfirm.
  ///
  /// In en, this message translates to:
  /// **'Remove \"{name}\" from your list?'**
  String deleteProductConfirm(String name);

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @expiresOn.
  ///
  /// In en, this message translates to:
  /// **'Expires {date}'**
  String expiresOn(String date);

  /// No description provided for @expiresOnWithQty.
  ///
  /// In en, this message translates to:
  /// **'Expires {date} • Qty {quantity}'**
  String expiresOnWithQty(String date, int quantity);

  /// No description provided for @addProductTitle.
  ///
  /// In en, this message translates to:
  /// **'Add Product'**
  String get addProductTitle;

  /// No description provided for @editProductTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Product'**
  String get editProductTitle;

  /// No description provided for @batchLabel.
  ///
  /// In en, this message translates to:
  /// **'Batch'**
  String get batchLabel;

  /// No description provided for @batchRequired.
  ///
  /// In en, this message translates to:
  /// **'Batch is required'**
  String get batchRequired;

  /// No description provided for @batchValue.
  ///
  /// In en, this message translates to:
  /// **'Batch {batch}'**
  String batchValue(String batch);

  /// No description provided for @productNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Product name'**
  String get productNameLabel;

  /// No description provided for @nameRequired.
  ///
  /// In en, this message translates to:
  /// **'Name is required'**
  String get nameRequired;

  /// No description provided for @voiceInputTooltip.
  ///
  /// In en, this message translates to:
  /// **'Input with voice'**
  String get voiceInputTooltip;

  /// No description provided for @voiceInputUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Speech recognition is not available on this device.'**
  String get voiceInputUnavailable;

  /// No description provided for @voiceInputError.
  ///
  /// In en, this message translates to:
  /// **'Voice input failed. Please try again.'**
  String get voiceInputError;

  /// No description provided for @expiryVoiceTooltip.
  ///
  /// In en, this message translates to:
  /// **'Input expiry date with voice'**
  String get expiryVoiceTooltip;

  /// No description provided for @expiryVoiceInvalid.
  ///
  /// In en, this message translates to:
  /// **'Could not understand the date. Try saying e.g. 20 December 2026 or today.'**
  String get expiryVoiceInvalid;

  /// No description provided for @expiryDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Expiry date'**
  String get expiryDateLabel;

  /// No description provided for @expiryDateRequired.
  ///
  /// In en, this message translates to:
  /// **'Expiry date is required'**
  String get expiryDateRequired;

  /// No description provided for @selectExpiryDate.
  ///
  /// In en, this message translates to:
  /// **'Select expiry date'**
  String get selectExpiryDate;

  /// No description provided for @quantityLabel.
  ///
  /// In en, this message translates to:
  /// **'Quantity (optional)'**
  String get quantityLabel;

  /// No description provided for @quantityInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid quantity'**
  String get quantityInvalid;

  /// No description provided for @notesLabel.
  ///
  /// In en, this message translates to:
  /// **'Notes (optional)'**
  String get notesLabel;

  /// No description provided for @saveProduct.
  ///
  /// In en, this message translates to:
  /// **'Save product'**
  String get saveProduct;

  /// No description provided for @saving.
  ///
  /// In en, this message translates to:
  /// **'Saving...'**
  String get saving;

  /// No description provided for @statusExpired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get statusExpired;

  /// No description provided for @statusExpiringSoon.
  ///
  /// In en, this message translates to:
  /// **'Expiring soon'**
  String get statusExpiringSoon;

  /// No description provided for @statusSafe.
  ///
  /// In en, this message translates to:
  /// **'Safe'**
  String get statusSafe;

  /// No description provided for @exportTitle.
  ///
  /// In en, this message translates to:
  /// **'Export to Google Sheets'**
  String get exportTitle;

  /// No description provided for @exportHeadline.
  ///
  /// In en, this message translates to:
  /// **'Share your products as a Google Spreadsheet'**
  String get exportHeadline;

  /// No description provided for @exportCountMessage.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 product will be exported to a new spreadsheet.} other{{count} products will be exported to a new spreadsheet.}}'**
  String exportCountMessage(int count);

  /// No description provided for @shareEmailLabel.
  ///
  /// In en, this message translates to:
  /// **'Share with Google email (optional)'**
  String get shareEmailLabel;

  /// No description provided for @shareEmailHelper.
  ///
  /// In en, this message translates to:
  /// **'The spreadsheet will be shared as editor with this account.'**
  String get shareEmailHelper;

  /// No description provided for @exporting.
  ///
  /// In en, this message translates to:
  /// **'Exporting...'**
  String get exporting;

  /// No description provided for @exportButton.
  ///
  /// In en, this message translates to:
  /// **'Export to Google Sheets'**
  String get exportButton;

  /// No description provided for @exportNoProducts.
  ///
  /// In en, this message translates to:
  /// **'Add at least one product before exporting.'**
  String get exportNoProducts;

  /// No description provided for @spreadsheetReady.
  ///
  /// In en, this message translates to:
  /// **'Spreadsheet ready'**
  String get spreadsheetReady;

  /// No description provided for @copyLink.
  ///
  /// In en, this message translates to:
  /// **'Copy link'**
  String get copyLink;

  /// No description provided for @invalidGoogleEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid Google email address.'**
  String get invalidGoogleEmail;

  /// No description provided for @linkCopied.
  ///
  /// In en, this message translates to:
  /// **'Spreadsheet link copied.'**
  String get linkCopied;

  /// No description provided for @authErrorCancelled.
  ///
  /// In en, this message translates to:
  /// **'Sign in was cancelled.'**
  String get authErrorCancelled;

  /// No description provided for @authErrorProton.
  ///
  /// In en, this message translates to:
  /// **'Proton sign in failed.'**
  String get authErrorProton;

  /// No description provided for @authErrorGoogle.
  ///
  /// In en, this message translates to:
  /// **'Google sign in failed.'**
  String get authErrorGoogle;

  /// No description provided for @authErrorUserNotFound.
  ///
  /// In en, this message translates to:
  /// **'No account found for {email}.'**
  String authErrorUserNotFound(String email);

  /// No description provided for @authErrorInvalidCredentials.
  ///
  /// In en, this message translates to:
  /// **'Incorrect password. Please try again.'**
  String get authErrorInvalidCredentials;

  /// No description provided for @authErrorEmailExists.
  ///
  /// In en, this message translates to:
  /// **'An account with {email} already exists.'**
  String authErrorEmailExists(String email);

  /// No description provided for @genericError.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get genericError;

  /// No description provided for @changeLanguage.
  ///
  /// In en, this message translates to:
  /// **'Change language'**
  String get changeLanguage;

  /// No description provided for @languageAuto.
  ///
  /// In en, this message translates to:
  /// **'Auto'**
  String get languageAuto;

  /// No description provided for @languageSystem.
  ///
  /// In en, this message translates to:
  /// **'Follow system'**
  String get languageSystem;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageIndonesian.
  ///
  /// In en, this message translates to:
  /// **'Bahasa Indonesia'**
  String get languageIndonesian;

  /// No description provided for @categoriesTitle.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get categoriesTitle;

  /// No description provided for @categoriesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Create and manage categories'**
  String get categoriesSubtitle;

  /// No description provided for @categoryLabel.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get categoryLabel;

  /// No description provided for @selectCategory.
  ///
  /// In en, this message translates to:
  /// **'Select category'**
  String get selectCategory;

  /// No description provided for @categoryRequired.
  ///
  /// In en, this message translates to:
  /// **'Category is required'**
  String get categoryRequired;

  /// No description provided for @manageCategories.
  ///
  /// In en, this message translates to:
  /// **'Manage categories'**
  String get manageCategories;

  /// No description provided for @createCategoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Create category'**
  String get createCategoryTitle;

  /// No description provided for @categoryNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Category name'**
  String get categoryNameLabel;

  /// No description provided for @categoryNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Category name is required'**
  String get categoryNameRequired;

  /// No description provided for @categoryNameExists.
  ///
  /// In en, this message translates to:
  /// **'Category name already exists'**
  String get categoryNameExists;

  /// No description provided for @categoryIconLabel.
  ///
  /// In en, this message translates to:
  /// **'Choose icon'**
  String get categoryIconLabel;

  /// No description provided for @categoryColorLabel.
  ///
  /// In en, this message translates to:
  /// **'Choose color'**
  String get categoryColorLabel;

  /// No description provided for @categoryEmojiLabel.
  ///
  /// In en, this message translates to:
  /// **'Or type your own emoji/icon'**
  String get categoryEmojiLabel;

  /// No description provided for @categoryEmojiHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. 🧴 🖌️ 🚗'**
  String get categoryEmojiHint;

  /// No description provided for @categoryReminderLabel.
  ///
  /// In en, this message translates to:
  /// **'Reminder before expiry'**
  String get categoryReminderLabel;

  /// No description provided for @editReminderDaysTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit reminder days'**
  String get editReminderDaysTitle;

  /// No description provided for @editReminderTooltip.
  ///
  /// In en, this message translates to:
  /// **'Edit reminder days'**
  String get editReminderTooltip;

  /// No description provided for @saveAction.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get saveAction;

  /// No description provided for @categoryReminderCustomLabel.
  ///
  /// In en, this message translates to:
  /// **'Custom days'**
  String get categoryReminderCustomLabel;

  /// No description provided for @categoryReminderInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid number of days (min 1)'**
  String get categoryReminderInvalid;

  /// No description provided for @reminderDaysValue.
  ///
  /// In en, this message translates to:
  /// **'{days} days'**
  String reminderDaysValue(int days);

  /// No description provided for @categoryReminderSummary.
  ///
  /// In en, this message translates to:
  /// **'Reminder {days} days before expiry'**
  String categoryReminderSummary(int days);

  /// No description provided for @saveCategory.
  ///
  /// In en, this message translates to:
  /// **'Save category'**
  String get saveCategory;

  /// No description provided for @noCategoriesTitle.
  ///
  /// In en, this message translates to:
  /// **'No categories yet'**
  String get noCategoriesTitle;

  /// No description provided for @noCategoriesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Create a category to organize your products.'**
  String get noCategoriesSubtitle;

  /// No description provided for @addCategory.
  ///
  /// In en, this message translates to:
  /// **'Add category'**
  String get addCategory;

  /// No description provided for @clearDate.
  ///
  /// In en, this message translates to:
  /// **'Clear date'**
  String get clearDate;

  /// No description provided for @categoryFood.
  ///
  /// In en, this message translates to:
  /// **'Food'**
  String get categoryFood;

  /// No description provided for @categoryDrink.
  ///
  /// In en, this message translates to:
  /// **'Drinks'**
  String get categoryDrink;

  /// No description provided for @categoryKitchen.
  ///
  /// In en, this message translates to:
  /// **'Kitchen staples'**
  String get categoryKitchen;

  /// No description provided for @categoryFresh.
  ///
  /// In en, this message translates to:
  /// **'Fresh produce'**
  String get categoryFresh;

  /// No description provided for @categoryFrozen.
  ///
  /// In en, this message translates to:
  /// **'Frozen food'**
  String get categoryFrozen;

  /// No description provided for @categoryBaby.
  ///
  /// In en, this message translates to:
  /// **'Baby & formula'**
  String get categoryBaby;

  /// No description provided for @categoryHealth.
  ///
  /// In en, this message translates to:
  /// **'Medicine & vitamins'**
  String get categoryHealth;

  /// No description provided for @categoryCosmetic.
  ///
  /// In en, this message translates to:
  /// **'Cosmetics'**
  String get categoryCosmetic;

  /// No description provided for @categoryCleaning.
  ///
  /// In en, this message translates to:
  /// **'Cleaning supplies'**
  String get categoryCleaning;

  /// No description provided for @categoryPet.
  ///
  /// In en, this message translates to:
  /// **'Pet supplies'**
  String get categoryPet;

  /// No description provided for @categoryEgg.
  ///
  /// In en, this message translates to:
  /// **'Eggs & dairy'**
  String get categoryEgg;

  /// No description provided for @categoryOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get categoryOther;

  /// No description provided for @notificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationsTitle;

  /// No description provided for @notificationsTooltip.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationsTooltip;

  /// No description provided for @noNotificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'No notifications'**
  String get noNotificationsTitle;

  /// No description provided for @noNotificationsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Reminders from expiring products will appear here.'**
  String get noNotificationsSubtitle;

  /// No description provided for @notificationExpiringTitle.
  ///
  /// In en, this message translates to:
  /// **'Expiring soon'**
  String get notificationExpiringTitle;

  /// No description provided for @notificationExpiredTitle.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get notificationExpiredTitle;

  /// No description provided for @notificationExpiringBody.
  ///
  /// In en, this message translates to:
  /// **'{name} (batch {batch}) expires on {date}.'**
  String notificationExpiringBody(String name, String batch, String date);

  /// No description provided for @notificationExpiredBody.
  ///
  /// In en, this message translates to:
  /// **'{name} (batch {batch}) expired on {date}.'**
  String notificationExpiredBody(String name, String batch, String date);

  /// No description provided for @allCategories.
  ///
  /// In en, this message translates to:
  /// **'All categories'**
  String get allCategories;

  /// No description provided for @sortByLabel.
  ///
  /// In en, this message translates to:
  /// **'Sort by'**
  String get sortByLabel;

  /// No description provided for @sortExpirySoonest.
  ///
  /// In en, this message translates to:
  /// **'Expiry date (soonest)'**
  String get sortExpirySoonest;

  /// No description provided for @sortExpiryLatest.
  ///
  /// In en, this message translates to:
  /// **'Expiry date (latest)'**
  String get sortExpiryLatest;

  /// No description provided for @sortCreatedNewest.
  ///
  /// In en, this message translates to:
  /// **'Created date (newest)'**
  String get sortCreatedNewest;

  /// No description provided for @sortCreatedOldest.
  ///
  /// In en, this message translates to:
  /// **'Created date (oldest)'**
  String get sortCreatedOldest;

  /// No description provided for @sortCategory.
  ///
  /// In en, this message translates to:
  /// **'Category name'**
  String get sortCategory;

  /// No description provided for @noFilteredProductsTitle.
  ///
  /// In en, this message translates to:
  /// **'No products match this filter'**
  String get noFilteredProductsTitle;

  /// No description provided for @noFilteredProductsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Try another category or change the sort.'**
  String get noFilteredProductsSubtitle;

  /// No description provided for @quantityDisplayLabel.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get quantityDisplayLabel;

  /// No description provided for @categoryStatsTitle.
  ///
  /// In en, this message translates to:
  /// **'By category'**
  String get categoryStatsTitle;

  /// No description provided for @categoryProductCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 product} other{{count} products}}'**
  String categoryProductCount(int count);

  /// No description provided for @exportExcelTitle.
  ///
  /// In en, this message translates to:
  /// **'Export to Excel'**
  String get exportExcelTitle;

  /// No description provided for @exportExcelHeadline.
  ///
  /// In en, this message translates to:
  /// **'Export your products as an Excel file'**
  String get exportExcelHeadline;

  /// No description provided for @exportExcelSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Create an Excel file and share it'**
  String get exportExcelSubtitle;

  /// No description provided for @excelExportCountMessage.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 product will be exported to an Excel file.} other{{count} products will be exported to an Excel file.}}'**
  String excelExportCountMessage(int count);

  /// No description provided for @excelFileReady.
  ///
  /// In en, this message translates to:
  /// **'Excel file ready'**
  String get excelFileReady;

  /// No description provided for @excelShareHint.
  ///
  /// In en, this message translates to:
  /// **'Share or save the Excel file using the share sheet.'**
  String get excelShareHint;

  /// No description provided for @shareFile.
  ///
  /// In en, this message translates to:
  /// **'Share file'**
  String get shareFile;

  /// No description provided for @excelDataTitle.
  ///
  /// In en, this message translates to:
  /// **'Excel Export & Import'**
  String get excelDataTitle;

  /// No description provided for @excelDataSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Export products or import from a template'**
  String get excelDataSubtitle;

  /// No description provided for @importExcelTitle.
  ///
  /// In en, this message translates to:
  /// **'Import from Excel'**
  String get importExcelTitle;

  /// No description provided for @importExcelHint.
  ///
  /// In en, this message translates to:
  /// **'Use the template with example data and existing categories. All data in one Products sheet.'**
  String get importExcelHint;

  /// No description provided for @importExcelButton.
  ///
  /// In en, this message translates to:
  /// **'Import Excel'**
  String get importExcelButton;

  /// No description provided for @downloadTemplateButton.
  ///
  /// In en, this message translates to:
  /// **'Download template'**
  String get downloadTemplateButton;

  /// No description provided for @importResultMessage.
  ///
  /// In en, this message translates to:
  /// **'Imported {imported} products, skipped {skipped} rows.'**
  String importResultMessage(int imported, int skipped);

  /// No description provided for @onboardingTitle1.
  ///
  /// In en, this message translates to:
  /// **'Keep every product fresh'**
  String get onboardingTitle1;

  /// No description provided for @onboardingBody1.
  ///
  /// In en, this message translates to:
  /// **'Save products with batch, quantity, manufacture date, and expiry date. One product name can have multiple batches.'**
  String get onboardingBody1;

  /// No description provided for @onboardingTitle2.
  ///
  /// In en, this message translates to:
  /// **'Reminders that fit each category'**
  String get onboardingTitle2;

  /// No description provided for @onboardingBody2.
  ///
  /// In en, this message translates to:
  /// **'Every category has its own reminder days. You can also fill product names and dates by voice.'**
  String get onboardingBody2;

  /// No description provided for @onboardingTitle3.
  ///
  /// In en, this message translates to:
  /// **'Export and import with Excel'**
  String get onboardingTitle3;

  /// No description provided for @onboardingBody3.
  ///
  /// In en, this message translates to:
  /// **'Export products to an Excel file, share it, or import new products from the template.'**
  String get onboardingBody3;

  /// No description provided for @onboardingSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get onboardingSkip;

  /// No description provided for @onboardingBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get onboardingBack;

  /// No description provided for @onboardingNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get onboardingNext;

  /// No description provided for @onboardingGetStarted.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get onboardingGetStarted;

  /// No description provided for @accountSignedInAs.
  ///
  /// In en, this message translates to:
  /// **'Signed in as'**
  String get accountSignedInAs;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get logout;

  /// No description provided for @logoutConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Log out?'**
  String get logoutConfirmTitle;

  /// No description provided for @logoutConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'You will need to sign in again to access your products on the next launch.'**
  String get logoutConfirmMessage;

  /// No description provided for @coachTooltip.
  ///
  /// In en, this message translates to:
  /// **'Show tutorial'**
  String get coachTooltip;

  /// No description provided for @coachNotificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get coachNotificationsTitle;

  /// No description provided for @coachNotificationsBody.
  ///
  /// In en, this message translates to:
  /// **'Reminders for expiring and expired products appear here.'**
  String get coachNotificationsBody;

  /// No description provided for @coachAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Your account'**
  String get coachAccountTitle;

  /// No description provided for @coachAccountBody.
  ///
  /// In en, this message translates to:
  /// **'Your signed-in email is shown here, with a Logout button.'**
  String get coachAccountBody;

  /// No description provided for @coachHeroTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome to ExpiryGo'**
  String get coachHeroTitle;

  /// No description provided for @coachHeroBody.
  ///
  /// In en, this message translates to:
  /// **'This is your dashboard header.'**
  String get coachHeroBody;

  /// No description provided for @coachStatsTitle.
  ///
  /// In en, this message translates to:
  /// **'Product statistics'**
  String get coachStatsTitle;

  /// No description provided for @coachStatsBody.
  ///
  /// In en, this message translates to:
  /// **'Tap Total, Expiring, or Expired cards to see those products.'**
  String get coachStatsBody;

  /// No description provided for @coachTapHint.
  ///
  /// In en, this message translates to:
  /// **'Tap anywhere to continue'**
  String get coachTapHint;

  /// No description provided for @coachProductsExportTitle.
  ///
  /// In en, this message translates to:
  /// **'Export & Import Excel'**
  String get coachProductsExportTitle;

  /// No description provided for @coachProductsExportBody.
  ///
  /// In en, this message translates to:
  /// **'Open Excel export, template, and import here.'**
  String get coachProductsExportBody;

  /// No description provided for @coachProductsAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add product'**
  String get coachProductsAddTitle;

  /// No description provided for @coachProductsAddBody.
  ///
  /// In en, this message translates to:
  /// **'Tap here to add a new product with batch and expiry date.'**
  String get coachProductsAddBody;

  /// No description provided for @coachProductsFilterTitle.
  ///
  /// In en, this message translates to:
  /// **'Filter and sort'**
  String get coachProductsFilterTitle;

  /// No description provided for @coachProductsFilterBody.
  ///
  /// In en, this message translates to:
  /// **'Filter products by category, or sort by expiry date, created date, or category.'**
  String get coachProductsFilterBody;

  /// No description provided for @coachProductsCardTitle.
  ///
  /// In en, this message translates to:
  /// **'Product card'**
  String get coachProductsCardTitle;

  /// No description provided for @coachProductsCardBody.
  ///
  /// In en, this message translates to:
  /// **'Tap the card to edit, or use the menu to edit or delete.'**
  String get coachProductsCardBody;

  /// No description provided for @coachCategoriesAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add category'**
  String get coachCategoriesAddTitle;

  /// No description provided for @coachCategoriesAddBody.
  ///
  /// In en, this message translates to:
  /// **'Create a custom category with icon, color, and reminder days.'**
  String get coachCategoriesAddBody;

  /// No description provided for @coachCategoriesEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit reminder days'**
  String get coachCategoriesEditTitle;

  /// No description provided for @coachCategoriesEditBody.
  ///
  /// In en, this message translates to:
  /// **'Tap a category or its pencil icon to change its reminder days.'**
  String get coachCategoriesEditBody;

  /// No description provided for @coachExcelExportTitle.
  ///
  /// In en, this message translates to:
  /// **'Export to Excel'**
  String get coachExcelExportTitle;

  /// No description provided for @coachExcelExportBody.
  ///
  /// In en, this message translates to:
  /// **'Create an Excel file with Products and Categories sheets, then share it.'**
  String get coachExcelExportBody;

  /// No description provided for @coachExcelTemplateTitle.
  ///
  /// In en, this message translates to:
  /// **'Download template'**
  String get coachExcelTemplateTitle;

  /// No description provided for @coachExcelTemplateBody.
  ///
  /// In en, this message translates to:
  /// **'Get a one-sheet Products template with sample rows and existing categories.'**
  String get coachExcelTemplateBody;

  /// No description provided for @coachExcelImportTitle.
  ///
  /// In en, this message translates to:
  /// **'Import from Excel'**
  String get coachExcelImportTitle;

  /// No description provided for @coachExcelImportBody.
  ///
  /// In en, this message translates to:
  /// **'Pick an .xlsx file to add products from the template or exported file.'**
  String get coachExcelImportBody;

  /// No description provided for @appVersion.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String appVersion(String version);

  /// No description provided for @rateApp.
  ///
  /// In en, this message translates to:
  /// **'Rate on F-Droid'**
  String get rateApp;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navProducts.
  ///
  /// In en, this message translates to:
  /// **'Products'**
  String get navProducts;

  /// No description provided for @navShopping.
  ///
  /// In en, this message translates to:
  /// **'Shopping'**
  String get navShopping;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// No description provided for @themeSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get themeSectionTitle;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @languageLabel.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageLabel;

  /// No description provided for @appLockTitle.
  ///
  /// In en, this message translates to:
  /// **'Fingerprint lock'**
  String get appLockTitle;

  /// No description provided for @appLockSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Require fingerprint when opening the app'**
  String get appLockSubtitle;

  /// No description provided for @unlock.
  ///
  /// In en, this message translates to:
  /// **'Unlock'**
  String get unlock;

  /// No description provided for @searchProductsHint.
  ///
  /// In en, this message translates to:
  /// **'Search product name, batch, barcode, or location'**
  String get searchProductsHint;

  /// No description provided for @statusFilterLabel.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get statusFilterLabel;

  /// No description provided for @allStatuses.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get allStatuses;

  /// No description provided for @clearSearch.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get clearSearch;

  /// No description provided for @useOne.
  ///
  /// In en, this message translates to:
  /// **'Use 1'**
  String get useOne;

  /// No description provided for @markUsedUp.
  ///
  /// In en, this message translates to:
  /// **'Mark as used up'**
  String get markUsedUp;

  /// No description provided for @restock.
  ///
  /// In en, this message translates to:
  /// **'Restock...'**
  String get restock;

  /// No description provided for @restockTitle.
  ///
  /// In en, this message translates to:
  /// **'Restock product'**
  String get restockTitle;

  /// No description provided for @restockAmountLabel.
  ///
  /// In en, this message translates to:
  /// **'Add quantity'**
  String get restockAmountLabel;

  /// No description provided for @activityAdded.
  ///
  /// In en, this message translates to:
  /// **'Added product'**
  String get activityAdded;

  /// No description provided for @activityUpdated.
  ///
  /// In en, this message translates to:
  /// **'Updated product'**
  String get activityUpdated;

  /// No description provided for @activityDeleted.
  ///
  /// In en, this message translates to:
  /// **'Deleted product'**
  String get activityDeleted;

  /// No description provided for @activityUsed.
  ///
  /// In en, this message translates to:
  /// **'Used stock'**
  String get activityUsed;

  /// No description provided for @activityRestocked.
  ///
  /// In en, this message translates to:
  /// **'Restocked'**
  String get activityRestocked;

  /// No description provided for @activityImported.
  ///
  /// In en, this message translates to:
  /// **'Imported from Excel'**
  String get activityImported;

  /// No description provided for @historyTitle.
  ///
  /// In en, this message translates to:
  /// **'Activity history'**
  String get historyTitle;

  /// No description provided for @historyEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No activity yet'**
  String get historyEmptyTitle;

  /// No description provided for @historyEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Product changes will appear here.'**
  String get historyEmptySubtitle;

  /// No description provided for @clearHistory.
  ///
  /// In en, this message translates to:
  /// **'Clear history'**
  String get clearHistory;

  /// No description provided for @clearHistoryConfirm.
  ///
  /// In en, this message translates to:
  /// **'Clear all activity history?'**
  String get clearHistoryConfirm;

  /// No description provided for @shoppingTitle.
  ///
  /// In en, this message translates to:
  /// **'Shopping List'**
  String get shoppingTitle;

  /// No description provided for @shoppingEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Shopping list is empty'**
  String get shoppingEmptyTitle;

  /// No description provided for @shoppingEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Add items manually or from out-of-stock products.'**
  String get shoppingEmptySubtitle;

  /// No description provided for @addShoppingItem.
  ///
  /// In en, this message translates to:
  /// **'Add item'**
  String get addShoppingItem;

  /// No description provided for @shoppingItemNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Item name'**
  String get shoppingItemNameLabel;

  /// No description provided for @shoppingItemNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Item name is required'**
  String get shoppingItemNameRequired;

  /// No description provided for @addLowStockButton.
  ///
  /// In en, this message translates to:
  /// **'Add out-of-stock products'**
  String get addLowStockButton;

  /// No description provided for @shareShoppingList.
  ///
  /// In en, this message translates to:
  /// **'Share list'**
  String get shareShoppingList;

  /// No description provided for @shoppingListShareTitle.
  ///
  /// In en, this message translates to:
  /// **'Shopping List'**
  String get shoppingListShareTitle;

  /// No description provided for @shoppingListEmptyShare.
  ///
  /// In en, this message translates to:
  /// **'Shopping list is empty.'**
  String get shoppingListEmptyShare;

  /// No description provided for @upcomingExpiriesTitle.
  ///
  /// In en, this message translates to:
  /// **'Upcoming expiries'**
  String get upcomingExpiriesTitle;

  /// No description provided for @editCategoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit category'**
  String get editCategoryTitle;

  /// No description provided for @deleteCategoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete category?'**
  String get deleteCategoryTitle;

  /// No description provided for @reassignCategoryLabel.
  ///
  /// In en, this message translates to:
  /// **'Move products to'**
  String get reassignCategoryLabel;

  /// No description provided for @noReplacementCategory.
  ///
  /// In en, this message translates to:
  /// **'Can\'t delete the only category.'**
  String get noReplacementCategory;

  /// No description provided for @importPreviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Import preview'**
  String get importPreviewTitle;

  /// No description provided for @importConfirm.
  ///
  /// In en, this message translates to:
  /// **'Import'**
  String get importConfirm;

  /// No description provided for @lowStockAddedMessage.
  ///
  /// In en, this message translates to:
  /// **'{count} items added from out-of-stock products.'**
  String lowStockAddedMessage(int count);

  /// No description provided for @deleteCategoryMessage.
  ///
  /// In en, this message translates to:
  /// **'Delete \"{name}\"? Products using this category will be moved to another category.'**
  String deleteCategoryMessage(String name);

  /// No description provided for @importPreviewMessage.
  ///
  /// In en, this message translates to:
  /// **'{valid} products ready to import, {skipped} rows will be skipped.'**
  String importPreviewMessage(int valid, int skipped);

  /// No description provided for @reminderNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get reminderNone;

  /// No description provided for @secondaryReminderLabel.
  ///
  /// In en, this message translates to:
  /// **'Second reminder (optional)'**
  String get secondaryReminderLabel;

  /// No description provided for @secondaryReminderInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a number of days, or leave empty'**
  String get secondaryReminderInvalid;

  /// No description provided for @unlockWithFingerprint.
  ///
  /// In en, this message translates to:
  /// **'Unlock with fingerprint'**
  String get unlockWithFingerprint;

  /// No description provided for @fingerprintReason.
  ///
  /// In en, this message translates to:
  /// **'Scan your fingerprint to open ExpiryGo'**
  String get fingerprintReason;

  /// No description provided for @fingerprintUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Fingerprint is not available or not enrolled on this device'**
  String get fingerprintUnavailable;

  /// No description provided for @fingerprintFailed.
  ///
  /// In en, this message translates to:
  /// **'Fingerprint not recognized. Try again.'**
  String get fingerprintFailed;

  /// No description provided for @feedbackTitle.
  ///
  /// In en, this message translates to:
  /// **'Send feedback'**
  String get feedbackTitle;

  /// No description provided for @feedbackSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Opens Google Form in your browser'**
  String get feedbackSubtitle;

  /// No description provided for @feedbackFormNotConfigured.
  ///
  /// In en, this message translates to:
  /// **'Feedback form link is not configured yet.'**
  String get feedbackFormNotConfigured;

  /// No description provided for @feedbackOpenFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open the feedback form.'**
  String get feedbackOpenFailed;

  /// No description provided for @shoppingLinkedProduct.
  ///
  /// In en, this message translates to:
  /// **'Linked to product'**
  String get shoppingLinkedProduct;

  /// No description provided for @productRestockedMessage.
  ///
  /// In en, this message translates to:
  /// **'{name} restocked'**
  String productRestockedMessage(String name);

  /// No description provided for @disableNotifications.
  ///
  /// In en, this message translates to:
  /// **'Turn off notifications'**
  String get disableNotifications;

  /// No description provided for @enableNotifications.
  ///
  /// In en, this message translates to:
  /// **'Turn on notifications'**
  String get enableNotifications;

  /// No description provided for @notificationsDisabled.
  ///
  /// In en, this message translates to:
  /// **'Notifications off for this product'**
  String get notificationsDisabled;

  /// No description provided for @dueToday.
  ///
  /// In en, this message translates to:
  /// **'Due today'**
  String get dueToday;

  /// No description provided for @remainingDayUnit.
  ///
  /// In en, this message translates to:
  /// **'days'**
  String get remainingDayUnit;

  /// No description provided for @dateFormatLabel.
  ///
  /// In en, this message translates to:
  /// **'Date format'**
  String get dateFormatLabel;

  /// No description provided for @dateFormatYmd.
  ///
  /// In en, this message translates to:
  /// **'yyyy/MM/dd'**
  String get dateFormatYmd;

  /// No description provided for @dateFormatMdy.
  ///
  /// In en, this message translates to:
  /// **'MM/dd/yyyy'**
  String get dateFormatMdy;

  /// No description provided for @dateFormatDmy.
  ///
  /// In en, this message translates to:
  /// **'dd/MM/yyyy'**
  String get dateFormatDmy;

  /// No description provided for @manufactureVoiceTooltip.
  ///
  /// In en, this message translates to:
  /// **'Input manufacture date with voice'**
  String get manufactureVoiceTooltip;

  /// No description provided for @manufactureVoiceInvalid.
  ///
  /// In en, this message translates to:
  /// **'Could not understand the date. Try saying e.g. 20 December 2026 or today.'**
  String get manufactureVoiceInvalid;

  /// No description provided for @manufactureDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Manufacture date (optional)'**
  String get manufactureDateLabel;

  /// No description provided for @selectManufactureDate.
  ///
  /// In en, this message translates to:
  /// **'Select manufacture date'**
  String get selectManufactureDate;

  /// No description provided for @manufacturedOn.
  ///
  /// In en, this message translates to:
  /// **'Manufactured {date}'**
  String manufacturedOn(String date);

  /// No description provided for @manufactureDateDisplayLabel.
  ///
  /// In en, this message translates to:
  /// **'Manufacture date'**
  String get manufactureDateDisplayLabel;

  /// No description provided for @shelfLifeLabel.
  ///
  /// In en, this message translates to:
  /// **'Shelf life (days, optional)'**
  String get shelfLifeLabel;

  /// No description provided for @shelfLifeHint.
  ///
  /// In en, this message translates to:
  /// **'Fill to calculate expiry date automatically from manufacture date.'**
  String get shelfLifeHint;

  /// No description provided for @shelfLifeInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid number of days'**
  String get shelfLifeInvalid;

  /// No description provided for @shelfLifeNeedsManufacture.
  ///
  /// In en, this message translates to:
  /// **'Select manufacture date first'**
  String get shelfLifeNeedsManufacture;

  /// No description provided for @locationLabel.
  ///
  /// In en, this message translates to:
  /// **'Location (optional)'**
  String get locationLabel;

  /// No description provided for @locationHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Fridge, shelf A'**
  String get locationHint;

  /// No description provided for @photoLabel.
  ///
  /// In en, this message translates to:
  /// **'Product photo (optional)'**
  String get photoLabel;

  /// No description provided for @photoGallery.
  ///
  /// In en, this message translates to:
  /// **'Gallery'**
  String get photoGallery;

  /// No description provided for @photoCamera.
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get photoCamera;

  /// No description provided for @photoRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove photo'**
  String get photoRemove;

  /// No description provided for @photoCropTitle.
  ///
  /// In en, this message translates to:
  /// **'Crop photo'**
  String get photoCropTitle;

  /// No description provided for @photoError.
  ///
  /// In en, this message translates to:
  /// **'Could not process the photo'**
  String get photoError;

  /// No description provided for @barcodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Barcode / QR (optional)'**
  String get barcodeLabel;

  /// No description provided for @scanBarcode.
  ///
  /// In en, this message translates to:
  /// **'Scan barcode / QR'**
  String get scanBarcode;

  /// No description provided for @barcodeScanFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to read the barcode'**
  String get barcodeScanFailed;

  /// No description provided for @barcodeAlreadyUsed.
  ///
  /// In en, this message translates to:
  /// **'Barcode is already used by {name}'**
  String barcodeAlreadyUsed(String name);

  /// No description provided for @voiceAddShoppingItem.
  ///
  /// In en, this message translates to:
  /// **'Add shopping item by voice'**
  String get voiceAddShoppingItem;

  /// No description provided for @voiceShoppingItemInvalid.
  ///
  /// In en, this message translates to:
  /// **'Could not understand the item. Try e.g. telur 2kg.'**
  String get voiceShoppingItemInvalid;

  /// No description provided for @markPurchased.
  ///
  /// In en, this message translates to:
  /// **'Mark as bought'**
  String get markPurchased;

  /// No description provided for @markedPurchased.
  ///
  /// In en, this message translates to:
  /// **'Bought'**
  String get markedPurchased;

  /// No description provided for @shoppingItemAddedMessage.
  ///
  /// In en, this message translates to:
  /// **'Added {name}'**
  String shoppingItemAddedMessage(String name);

  /// No description provided for @restockRequestLabel.
  ///
  /// In en, this message translates to:
  /// **'Restock request'**
  String get restockRequestLabel;

  /// No description provided for @restockAddToShoppingHint.
  ///
  /// In en, this message translates to:
  /// **'Restock requests go to the Shopping list for approval.'**
  String get restockAddToShoppingHint;

  /// No description provided for @approveRestockTitle.
  ///
  /// In en, this message translates to:
  /// **'Approve restock'**
  String get approveRestockTitle;

  /// No description provided for @restockSameItem.
  ///
  /// In en, this message translates to:
  /// **'Add to the same product'**
  String get restockSameItem;

  /// No description provided for @restockNewBatch.
  ///
  /// In en, this message translates to:
  /// **'Create new product with a different batch'**
  String get restockNewBatch;

  /// No description provided for @restockRequestAdded.
  ///
  /// In en, this message translates to:
  /// **'{name} restock added to the Shopping list'**
  String restockRequestAdded(String name);

  /// No description provided for @approveRestockMessage.
  ///
  /// In en, this message translates to:
  /// **'Apply restock for {name} ({quantity})?'**
  String approveRestockMessage(String name, int quantity);

  /// No description provided for @addAsLabel.
  ///
  /// In en, this message translates to:
  /// **'Add as'**
  String get addAsLabel;

  /// No description provided for @newProductOption.
  ///
  /// In en, this message translates to:
  /// **'New product'**
  String get newProductOption;

  /// No description provided for @inheritProductHint.
  ///
  /// In en, this message translates to:
  /// **'Product info (name, category, barcode, photo) is inherited from the selected product. Fill only the new batch details.'**
  String get inheritProductHint;

  /// No description provided for @selectProductTitle.
  ///
  /// In en, this message translates to:
  /// **'Select product'**
  String get selectProductTitle;

  /// No description provided for @searchProductHint.
  ///
  /// In en, this message translates to:
  /// **'Search product name or barcode'**
  String get searchProductHint;

  /// No description provided for @noMatchingProducts.
  ///
  /// In en, this message translates to:
  /// **'No matching products'**
  String get noMatchingProducts;

  /// No description provided for @themeStyleLabel.
  ///
  /// In en, this message translates to:
  /// **'Theme style'**
  String get themeStyleLabel;

  /// No description provided for @themeStyleCozy.
  ///
  /// In en, this message translates to:
  /// **'Cozy Game'**
  String get themeStyleCozy;

  /// No description provided for @themeStyleModern.
  ///
  /// In en, this message translates to:
  /// **'Modern Business'**
  String get themeStyleModern;

  /// No description provided for @qtyShort.
  ///
  /// In en, this message translates to:
  /// **'Qty'**
  String get qtyShort;

  /// No description provided for @daysLeftPill.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{1 day left} other{{days} days left}}'**
  String daysLeftPill(int days);

  /// No description provided for @moreOptions.
  ///
  /// In en, this message translates to:
  /// **'More options'**
  String get moreOptions;

  /// No description provided for @mfgShort.
  ///
  /// In en, this message translates to:
  /// **'MFG'**
  String get mfgShort;

  /// No description provided for @expShort.
  ///
  /// In en, this message translates to:
  /// **'EXP'**
  String get expShort;

  /// No description provided for @dateFormatDmmmYyyy.
  ///
  /// In en, this message translates to:
  /// **'d MMM yyyy'**
  String get dateFormatDmmmYyyy;

  /// No description provided for @dateFormatMmmDyyyy.
  ///
  /// In en, this message translates to:
  /// **'MMM d, yyyy'**
  String get dateFormatMmmDyyyy;

  /// No description provided for @restockSelectBatchTitle.
  ///
  /// In en, this message translates to:
  /// **'Select batch'**
  String get restockSelectBatchTitle;

  /// No description provided for @restockSelectBatchMessage.
  ///
  /// In en, this message translates to:
  /// **'Choose which batch to restock for {name}'**
  String restockSelectBatchMessage(String name);

  /// No description provided for @restockNewBatchOption.
  ///
  /// In en, this message translates to:
  /// **'New batch'**
  String get restockNewBatchOption;

  /// No description provided for @exportShoppingExcelTitle.
  ///
  /// In en, this message translates to:
  /// **'Export shopping list to Excel'**
  String get exportShoppingExcelTitle;

  /// No description provided for @exportShoppingExcelHeadline.
  ///
  /// In en, this message translates to:
  /// **'Export unmarked shopping items as an Excel file'**
  String get exportShoppingExcelHeadline;

  /// No description provided for @excelShoppingExportCountMessage.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No unmarked shopping items.} =1{1 unmarked item will be exported to an Excel file.} other{{count} unmarked items will be exported to an Excel file.}}'**
  String excelShoppingExportCountMessage(int count);

  /// No description provided for @exportNoShoppingItems.
  ///
  /// In en, this message translates to:
  /// **'No unmarked shopping items to export.'**
  String get exportNoShoppingItems;

  /// No description provided for @shoppingListEmptyExport.
  ///
  /// In en, this message translates to:
  /// **'No unmarked shopping items to export.'**
  String get shoppingListEmptyExport;

  /// No description provided for @coachProductNotificationTitle.
  ///
  /// In en, this message translates to:
  /// **'Product notification'**
  String get coachProductNotificationTitle;

  /// No description provided for @coachProductNotificationBody.
  ///
  /// In en, this message translates to:
  /// **'Tap the bell on a product card to turn its expiry reminder on or off.'**
  String get coachProductNotificationBody;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'id'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'id':
      return AppLocalizationsId();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
