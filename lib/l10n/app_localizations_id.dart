// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Indonesian (`id`).
class AppLocalizationsId extends AppLocalizations {
  AppLocalizationsId([String locale = 'id']) : super(locale);

  @override
  String get appTitle => 'ExpiryGo';

  @override
  String get splashTagline => 'Pantau produk Anda sebelum kedaluwarsa';

  @override
  String get welcomeTitle => 'Selamat datang di ExpiryGo';

  @override
  String get loginSubtitle =>
      'Masuk untuk menyimpan produk dan pengingat kedaluwarsa Anda di satu tempat.';

  @override
  String get emailLabel => 'Email';

  @override
  String get passwordLabel => 'Kata sandi';

  @override
  String get confirmPasswordLabel => 'Konfirmasi kata sandi';

  @override
  String get emailRequired => 'Email wajib diisi';

  @override
  String get emailInvalid => 'Masukkan email yang valid';

  @override
  String get passwordRequired => 'Kata sandi wajib diisi';

  @override
  String get passwordTooShort => 'Kata sandi minimal 6 karakter';

  @override
  String get confirmPasswordRequired => 'Harap konfirmasi kata sandi Anda';

  @override
  String get passwordsDoNotMatch => 'Kata sandi tidak cocok';

  @override
  String get signInWithEmail => 'Masuk dengan Email';

  @override
  String get signingIn => 'Sedang masuk...';

  @override
  String get createAccountPrompt => 'Baru di sini? Buat akun';

  @override
  String get orContinueWith => 'atau lanjutkan dengan';

  @override
  String get continueWithProton => 'Lanjutkan dengan Proton';

  @override
  String get continueWithGoogle => 'Lanjutkan dengan Google';

  @override
  String get dataStoredOnDevice => 'Produk Anda disimpan di perangkat ini.';

  @override
  String get registerAppBarTitle => 'Buat Akun';

  @override
  String get registerTitle => 'Buat akun lokal Anda';

  @override
  String get registerSubtitle =>
      'Akun Anda hanya disimpan di perangkat ini. Kata sandi diberi salt dan di-hash.';

  @override
  String get createAccount => 'Buat akun';

  @override
  String get creatingAccount => 'Membuat akun...';

  @override
  String get homeWelcome => 'Selamat datang kembali';

  @override
  String get homeSubtitle => 'Berikut ringkasan produk yang Anda simpan.';

  @override
  String get statTotal => 'Total';

  @override
  String get statExpiring => 'Segera kedaluwarsa';

  @override
  String get statExpired => 'Kedaluwarsa';

  @override
  String safeCountMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count produk masih aman digunakan.',
      one: '1 produk masih aman digunakan.',
    );
    return '$_temp0';
  }

  @override
  String get quickActions => 'Aksi cepat';

  @override
  String get myProducts => 'Produk Saya';

  @override
  String get myProductsSubtitle => 'Tambah, ubah, dan pantau produk Anda';

  @override
  String get exportSheets => 'Ekspor ke Google Sheets';

  @override
  String get exportSheetsSubtitle => 'Buat spreadsheet dan bagikan';

  @override
  String get tryAgain => 'Coba lagi';

  @override
  String get addProduct => 'Tambah produk';

  @override
  String get noProductsTitle => 'Belum ada produk';

  @override
  String get noProductsSubtitle =>
      'Tambahkan produk dan tanggal kedaluwarsa untuk mulai memantau.';

  @override
  String get deleteProductTitle => 'Hapus produk?';

  @override
  String deleteProductConfirm(String name) {
    return 'Hapus \"$name\" dari daftar Anda?';
  }

  @override
  String get cancel => 'Batal';

  @override
  String get delete => 'Hapus';

  @override
  String get edit => 'Ubah';

  @override
  String expiresOn(String date) {
    return 'Kedaluwarsa $date';
  }

  @override
  String expiresOnWithQty(String date, int quantity) {
    return 'Kedaluwarsa $date • Jml $quantity';
  }

  @override
  String get addProductTitle => 'Tambah Produk';

  @override
  String get editProductTitle => 'Ubah Produk';

  @override
  String get batchLabel => 'Batch';

  @override
  String get batchRequired => 'Batch wajib diisi';

  @override
  String batchValue(String batch) {
    return 'Batch $batch';
  }

  @override
  String get productNameLabel => 'Nama produk';

  @override
  String get nameRequired => 'Nama wajib diisi';

  @override
  String get voiceInputTooltip => 'Input dengan suara';

  @override
  String get voiceInputUnavailable =>
      'Pengenalan suara tidak tersedia di perangkat ini.';

  @override
  String get voiceInputError => 'Input suara gagal. Silakan coba lagi.';

  @override
  String get expiryVoiceTooltip => 'Input tanggal kedaluwarsa dengan suara';

  @override
  String get expiryVoiceInvalid =>
      'Tanggal tidak dikenali. Coba ucapkan misalnya 20 Desember 2026 atau hari ini.';

  @override
  String get expiryDateLabel => 'Tanggal kedaluwarsa';

  @override
  String get expiryDateRequired => 'Tanggal kedaluwarsa wajib diisi';

  @override
  String get selectExpiryDate => 'Pilih tanggal kedaluwarsa';

  @override
  String get quantityLabel => 'Jumlah (opsional)';

  @override
  String get quantityInvalid => 'Masukkan jumlah yang valid';

  @override
  String get notesLabel => 'Catatan (opsional)';

  @override
  String get saveProduct => 'Simpan produk';

  @override
  String get saving => 'Menyimpan...';

  @override
  String get statusExpired => 'Kedaluwarsa';

  @override
  String get statusExpiringSoon => 'Segera kedaluwarsa';

  @override
  String get statusSafe => 'Aman';

  @override
  String get exportTitle => 'Ekspor ke Google Sheets';

  @override
  String get exportHeadline => 'Bagikan produk Anda sebagai Google Spreadsheet';

  @override
  String exportCountMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count produk akan diekspor ke spreadsheet baru.',
      one: '1 produk akan diekspor ke spreadsheet baru.',
    );
    return '$_temp0';
  }

  @override
  String get shareEmailLabel => 'Bagikan ke email Google (opsional)';

  @override
  String get shareEmailHelper =>
      'Spreadsheet akan dibagikan sebagai editor ke akun ini.';

  @override
  String get exporting => 'Mengekspor...';

  @override
  String get exportButton => 'Ekspor ke Google Sheets';

  @override
  String get exportNoProducts =>
      'Tambahkan minimal satu produk sebelum mengekspor.';

  @override
  String get spreadsheetReady => 'Spreadsheet siap';

  @override
  String get copyLink => 'Salin tautan';

  @override
  String get invalidGoogleEmail => 'Masukkan alamat email Google yang valid.';

  @override
  String get linkCopied => 'Tautan spreadsheet disalin.';

  @override
  String get authErrorCancelled => 'Proses masuk dibatalkan.';

  @override
  String get authErrorProton => 'Gagal masuk dengan Proton.';

  @override
  String get authErrorGoogle => 'Gagal masuk dengan Google.';

  @override
  String authErrorUserNotFound(String email) {
    return 'Tidak ada akun untuk $email.';
  }

  @override
  String get authErrorInvalidCredentials =>
      'Kata sandi salah. Silakan coba lagi.';

  @override
  String authErrorEmailExists(String email) {
    return 'Akun dengan $email sudah ada.';
  }

  @override
  String get genericError => 'Terjadi kesalahan. Silakan coba lagi.';

  @override
  String get changeLanguage => 'Ganti bahasa';

  @override
  String get languageAuto => 'Auto';

  @override
  String get languageSystem => 'Ikuti sistem';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageIndonesian => 'Bahasa Indonesia';

  @override
  String get categoriesTitle => 'Kategori';

  @override
  String get categoriesSubtitle => 'Buat dan kelola kategori';

  @override
  String get categoryLabel => 'Kategori';

  @override
  String get selectCategory => 'Pilih kategori';

  @override
  String get categoryRequired => 'Kategori wajib dipilih';

  @override
  String get manageCategories => 'Kelola kategori';

  @override
  String get createCategoryTitle => 'Buat kategori';

  @override
  String get categoryNameLabel => 'Nama kategori';

  @override
  String get categoryNameRequired => 'Nama kategori wajib diisi';

  @override
  String get categoryNameExists => 'Nama kategori sudah ada';

  @override
  String get categoryIconLabel => 'Pilih ikon';

  @override
  String get categoryColorLabel => 'Pilih warna';

  @override
  String get categoryEmojiLabel => 'Atau ketik emoji/ikon sendiri';

  @override
  String get categoryEmojiHint => 'mis. 🧴 🖌️ 🚗';

  @override
  String get categoryReminderLabel => 'Pengingat sebelum kedaluwarsa';

  @override
  String get editReminderDaysTitle => 'Ubah hari pengingat';

  @override
  String get editReminderTooltip => 'Ubah hari pengingat';

  @override
  String get saveAction => 'Simpan';

  @override
  String get categoryReminderCustomLabel => 'Jumlah hari custom';

  @override
  String get categoryReminderInvalid =>
      'Masukkan jumlah hari yang valid (min 1)';

  @override
  String reminderDaysValue(int days) {
    return '$days hari';
  }

  @override
  String categoryReminderSummary(int days) {
    return 'Pengingat $days hari sebelum kedaluwarsa';
  }

  @override
  String get saveCategory => 'Simpan kategori';

  @override
  String get noCategoriesTitle => 'Belum ada kategori';

  @override
  String get noCategoriesSubtitle =>
      'Buat kategori untuk mengelompokkan produk Anda.';

  @override
  String get addCategory => 'Tambah kategori';

  @override
  String get clearDate => 'Hapus tanggal';

  @override
  String get categoryFood => 'Makanan';

  @override
  String get categoryDrink => 'Minuman';

  @override
  String get categoryKitchen => 'Bahan dapur';

  @override
  String get categoryFresh => 'Produk segar';

  @override
  String get categoryFrozen => 'Makanan beku';

  @override
  String get categoryBaby => 'Susu & bayi';

  @override
  String get categoryHealth => 'Obat & vitamin';

  @override
  String get categoryCosmetic => 'Kosmetik';

  @override
  String get categoryCleaning => 'Kebersihan';

  @override
  String get categoryPet => 'Peliharaan';

  @override
  String get categoryEgg => 'Telur & susu';

  @override
  String get categoryOther => 'Lainnya';

  @override
  String get notificationsTitle => 'Notifikasi';

  @override
  String get notificationsTooltip => 'Notifikasi';

  @override
  String get noNotificationsTitle => 'Belum ada notifikasi';

  @override
  String get noNotificationsSubtitle =>
      'Pengingat dari produk yang akan kedaluwarsa akan muncul di sini.';

  @override
  String get notificationExpiringTitle => 'Segera kedaluwarsa';

  @override
  String get notificationExpiredTitle => 'Kedaluwarsa';

  @override
  String notificationExpiringBody(String name, String batch, String date) {
    return '$name (batch $batch) kedaluwarsa pada $date.';
  }

  @override
  String notificationExpiredBody(String name, String batch, String date) {
    return '$name (batch $batch) telah kedaluwarsa pada $date.';
  }

  @override
  String get allCategories => 'Semua kategori';

  @override
  String get sortByLabel => 'Urutkan';

  @override
  String get sortExpirySoonest => 'Kedaluwarsa (terdekat)';

  @override
  String get sortExpiryLatest => 'Kedaluwarsa (terjauh)';

  @override
  String get sortCreatedNewest => 'Tanggal dibuat (terbaru)';

  @override
  String get sortCreatedOldest => 'Tanggal dibuat (terlama)';

  @override
  String get sortCategory => 'Nama kategori';

  @override
  String get noFilteredProductsTitle => 'Tidak ada produk yang sesuai filter';

  @override
  String get noFilteredProductsSubtitle =>
      'Coba kategori lain atau ubah urutan.';

  @override
  String get quantityDisplayLabel => 'Jumlah';

  @override
  String get categoryStatsTitle => 'Per kategori';

  @override
  String categoryProductCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count produk',
      one: '1 produk',
    );
    return '$_temp0';
  }

  @override
  String get exportExcelTitle => 'Ekspor ke Excel';

  @override
  String get exportExcelHeadline => 'Ekspor produk Anda sebagai file Excel';

  @override
  String get exportExcelSubtitle => 'Buat file Excel dan bagikan';

  @override
  String excelExportCountMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count produk akan diekspor ke file Excel.',
      one: '1 produk akan diekspor ke file Excel.',
    );
    return '$_temp0';
  }

  @override
  String get excelFileReady => 'File Excel siap';

  @override
  String get excelShareHint =>
      'Bagikan atau simpan file Excel melalui menu berbagi.';

  @override
  String get shareFile => 'Bagikan file';

  @override
  String get excelDataTitle => 'Ekspor & Impor Excel';

  @override
  String get excelDataSubtitle => 'Ekspor produk atau impor dari template';

  @override
  String get importExcelTitle => 'Impor dari Excel';

  @override
  String get importExcelHint =>
      'Gunakan template berisi contoh data dan kategori yang sudah ada. Semua data dalam satu sheet Products.';

  @override
  String get importExcelButton => 'Impor Excel';

  @override
  String get downloadTemplateButton => 'Unduh template';

  @override
  String importResultMessage(int imported, int skipped) {
    return 'Berhasil impor $imported produk, $skipped baris dilewati.';
  }

  @override
  String get onboardingTitle1 => 'Jaga semua produk tetap segar';

  @override
  String get onboardingBody1 =>
      'Simpan produk dengan batch, jumlah, tanggal produksi, dan tanggal kedaluwarsa. Satu nama produk bisa punya beberapa batch.';

  @override
  String get onboardingTitle2 => 'Pengingat sesuai kategori';

  @override
  String get onboardingBody2 =>
      'Setiap kategori punya hari pengingat sendiri. Anda juga bisa mengisi nama produk dan tanggal dengan suara.';

  @override
  String get onboardingTitle3 => 'Ekspor dan impor dengan Excel';

  @override
  String get onboardingBody3 =>
      'Ekspor produk ke file Excel, bagikan, atau impor produk baru dari template.';

  @override
  String get onboardingSkip => 'Lewati';

  @override
  String get onboardingBack => 'Kembali';

  @override
  String get onboardingNext => 'Lanjut';

  @override
  String get onboardingGetStarted => 'Mulai';

  @override
  String get accountSignedInAs => 'Masuk sebagai';

  @override
  String get logout => 'Keluar';

  @override
  String get logoutConfirmTitle => 'Keluar dari akun?';

  @override
  String get logoutConfirmMessage =>
      'Anda perlu masuk lagi untuk mengakses produk saat membuka aplikasi berikutnya.';

  @override
  String get coachTooltip => 'Tampilkan tutorial';

  @override
  String get coachNotificationsTitle => 'Notifikasi';

  @override
  String get coachNotificationsBody =>
      'Pengingat produk yang segera atau telah kedaluwarsa muncul di sini.';

  @override
  String get coachAccountTitle => 'Akun Anda';

  @override
  String get coachAccountBody =>
      'Email yang sedang masuk ditampilkan di sini, lengkap dengan tombol Keluar.';

  @override
  String get coachHeroTitle => 'Selamat datang di ExpiryGo';

  @override
  String get coachHeroBody => 'Ini header dasbor Anda.';

  @override
  String get coachStatsTitle => 'Statistik produk';

  @override
  String get coachStatsBody =>
      'Ketuk kartu Total, Segera kedaluwarsa, atau Kedaluwarsa untuk melihat produknya.';

  @override
  String get coachTapHint => 'Ketuk di mana saja untuk lanjut';

  @override
  String get coachProductsExportTitle => 'Ekspor & Impor Excel';

  @override
  String get coachProductsExportBody =>
      'Buka ekspor, template, dan impor Excel di sini.';

  @override
  String get coachProductsAddTitle => 'Tambah produk';

  @override
  String get coachProductsAddBody =>
      'Ketuk di sini untuk menambah produk baru dengan batch dan tanggal kedaluwarsa.';

  @override
  String get coachProductsFilterTitle => 'Filter dan urutkan';

  @override
  String get coachProductsFilterBody =>
      'Filter produk berdasarkan kategori, atau urutkan menurut kedaluwarsa, tanggal dibuat, atau kategori.';

  @override
  String get coachProductsCardTitle => 'Kartu produk';

  @override
  String get coachProductsCardBody =>
      'Ketuk kartu untuk mengubah, atau gunakan menu untuk ubah atau hapus.';

  @override
  String get coachCategoriesAddTitle => 'Tambah kategori';

  @override
  String get coachCategoriesAddBody =>
      'Buat kategori custom dengan ikon, warna, dan hari pengingat.';

  @override
  String get coachCategoriesEditTitle => 'Ubah hari pengingat';

  @override
  String get coachCategoriesEditBody =>
      'Ketuk kategori atau ikon pensil untuk mengubah hari pengingatnya.';

  @override
  String get coachExcelExportTitle => 'Ekspor ke Excel';

  @override
  String get coachExcelExportBody =>
      'Buat file Excel dengan sheet Products dan Categories, lalu bagikan.';

  @override
  String get coachExcelTemplateTitle => 'Unduh template';

  @override
  String get coachExcelTemplateBody =>
      'Dapatkan template satu sheet Products berisi contoh baris dan kategori yang ada.';

  @override
  String get coachExcelImportTitle => 'Impor dari Excel';

  @override
  String get coachExcelImportBody =>
      'Pilih file .xlsx untuk menambah produk dari template atau file hasil ekspor.';

  @override
  String appVersion(String version) {
    return 'Versi $version';
  }

  @override
  String get rateApp => 'Beri rating di F-Droid';

  @override
  String get navHome => 'Beranda';

  @override
  String get navProducts => 'Produk';

  @override
  String get navShopping => 'Belanja';

  @override
  String get navSettings => 'Pengaturan';

  @override
  String get themeSectionTitle => 'Tema';

  @override
  String get themeSystem => 'Sistem';

  @override
  String get themeLight => 'Terang';

  @override
  String get themeDark => 'Gelap';

  @override
  String get languageLabel => 'Bahasa';

  @override
  String get appLockTitle => 'Kunci sidik jari';

  @override
  String get appLockSubtitle => 'Minta sidik jari saat membuka aplikasi';

  @override
  String get unlock => 'Buka kunci';

  @override
  String get searchProductsHint =>
      'Cari nama produk, batch, barcode, atau lokasi';

  @override
  String get statusFilterLabel => 'Status';

  @override
  String get allStatuses => 'Semua';

  @override
  String get clearSearch => 'Hapus pencarian';

  @override
  String get useOne => 'Pakai 1';

  @override
  String get markUsedUp => 'Tandai habis';

  @override
  String get restock => 'Restok...';

  @override
  String get restockTitle => 'Restok produk';

  @override
  String get restockAmountLabel => 'Tambah jumlah';

  @override
  String get activityAdded => 'Menambah produk';

  @override
  String get activityUpdated => 'Mengubah produk';

  @override
  String get activityDeleted => 'Menghapus produk';

  @override
  String get activityUsed => 'Memakai stok';

  @override
  String get activityRestocked => 'Restok';

  @override
  String get activityImported => 'Impor dari Excel';

  @override
  String get historyTitle => 'Riwayat aktivitas';

  @override
  String get historyEmptyTitle => 'Belum ada aktivitas';

  @override
  String get historyEmptySubtitle => 'Perubahan produk akan muncul di sini.';

  @override
  String get clearHistory => 'Hapus riwayat';

  @override
  String get clearHistoryConfirm => 'Hapus semua riwayat aktivitas?';

  @override
  String get shoppingTitle => 'Daftar Belanja';

  @override
  String get shoppingEmptyTitle => 'Daftar belanja kosong';

  @override
  String get shoppingEmptySubtitle =>
      'Tambah item manual atau dari produk yang habis.';

  @override
  String get addShoppingItem => 'Tambah item';

  @override
  String get shoppingItemNameLabel => 'Nama item';

  @override
  String get shoppingItemNameRequired => 'Nama item wajib diisi';

  @override
  String get addLowStockButton => 'Tambah produk yang habis';

  @override
  String get shareShoppingList => 'Bagikan daftar';

  @override
  String get shoppingListShareTitle => 'Daftar Belanja';

  @override
  String get shoppingListEmptyShare => 'Daftar belanja kosong.';

  @override
  String get upcomingExpiriesTitle => 'Segera kedaluwarsa';

  @override
  String get editCategoryTitle => 'Ubah kategori';

  @override
  String get deleteCategoryTitle => 'Hapus kategori?';

  @override
  String get reassignCategoryLabel => 'Pindahkan produk ke';

  @override
  String get noReplacementCategory =>
      'Tidak dapat menghapus satu-satunya kategori.';

  @override
  String get importPreviewTitle => 'Pratinjau impor';

  @override
  String get importConfirm => 'Impor';

  @override
  String lowStockAddedMessage(int count) {
    return '$count item ditambahkan dari produk yang habis.';
  }

  @override
  String deleteCategoryMessage(String name) {
    return 'Hapus \"$name\"? Produk dengan kategori ini akan dipindahkan ke kategori lain.';
  }

  @override
  String importPreviewMessage(int valid, int skipped) {
    return '$valid produk siap diimpor, $skipped baris akan dilewati.';
  }

  @override
  String get reminderNone => 'Tidak ada';

  @override
  String get secondaryReminderLabel => 'Pengingat kedua (opsional)';

  @override
  String get secondaryReminderInvalid => 'Isi jumlah hari, atau kosongkan';

  @override
  String get unlockWithFingerprint => 'Buka dengan sidik jari';

  @override
  String get fingerprintReason => 'Pindai sidik jari untuk membuka ExpiryGo';

  @override
  String get fingerprintUnavailable =>
      'Sidik jari tidak tersedia atau belum terdaftar di perangkat ini';

  @override
  String get fingerprintFailed => 'Sidik jari tidak dikenali. Coba lagi.';

  @override
  String get feedbackTitle => 'Kirim masukan';

  @override
  String get feedbackSubtitle => 'Membuka Google Form di browser';

  @override
  String get feedbackFormNotConfigured => 'Link form masukan belum diatur.';

  @override
  String get feedbackOpenFailed => 'Tidak dapat membuka form masukan.';

  @override
  String get shoppingLinkedProduct => 'Terhubung ke produk';

  @override
  String productRestockedMessage(String name) {
    return '$name sudah direstok';
  }

  @override
  String get disableNotifications => 'Matikan notifikasi';

  @override
  String get enableNotifications => 'Aktifkan notifikasi';

  @override
  String get notificationsDisabled => 'Notifikasi mati untuk produk ini';

  @override
  String get dueToday => 'Hari ini';

  @override
  String get remainingDayUnit => 'hari';

  @override
  String get dateFormatLabel => 'Format tanggal';

  @override
  String get dateFormatYmd => 'yyyy/MM/dd';

  @override
  String get dateFormatMdy => 'MM/dd/yyyy';

  @override
  String get dateFormatDmy => 'dd/MM/yyyy';

  @override
  String get manufactureVoiceTooltip => 'Input tanggal produksi dengan suara';

  @override
  String get manufactureVoiceInvalid =>
      'Tanggal tidak dikenali. Coba ucapkan misalnya 20 Desember 2026 atau hari ini.';

  @override
  String get manufactureDateLabel => 'Tanggal produksi (opsional)';

  @override
  String get selectManufactureDate => 'Pilih tanggal produksi';

  @override
  String manufacturedOn(String date) {
    return 'Diproduksi $date';
  }

  @override
  String get manufactureDateDisplayLabel => 'Tanggal produksi';

  @override
  String get shelfLifeLabel => 'Masa simpan (hari, opsional)';

  @override
  String get shelfLifeHint =>
      'Isi untuk menghitung tanggal kedaluwarsa otomatis dari tanggal produksi.';

  @override
  String get shelfLifeInvalid => 'Masukkan jumlah hari yang valid';

  @override
  String get shelfLifeNeedsManufacture =>
      'Pilih tanggal produksi terlebih dahulu';

  @override
  String get locationLabel => 'Lokasi (opsional)';

  @override
  String get locationHint => 'mis. Kulkas, rak A';

  @override
  String get photoLabel => 'Foto produk (opsional)';

  @override
  String get photoGallery => 'Galeri';

  @override
  String get photoCamera => 'Kamera';

  @override
  String get photoRemove => 'Hapus foto';

  @override
  String get photoCropTitle => 'Potong foto';

  @override
  String get photoError => 'Gagal memproses foto';

  @override
  String get barcodeLabel => 'Barcode / QR (opsional)';

  @override
  String get scanBarcode => 'Scan barcode / QR';

  @override
  String get barcodeScanFailed => 'Gagal membaca barcode';

  @override
  String barcodeAlreadyUsed(String name) {
    return 'Barcode sudah dipakai oleh $name';
  }

  @override
  String get voiceAddShoppingItem => 'Tambah belanja dengan suara';

  @override
  String get voiceShoppingItemInvalid =>
      'Item tidak dikenali. Coba misalnya telur 2kg.';

  @override
  String get markPurchased => 'Tandai sudah dibeli';

  @override
  String get markedPurchased => 'Sudah dibeli';

  @override
  String shoppingItemAddedMessage(String name) {
    return '$name ditambahkan';
  }

  @override
  String get restockRequestLabel => 'Permintaan restok';

  @override
  String get restockAddToShoppingHint =>
      'Permintaan restok dikirim ke Daftar Belanja untuk disetujui.';

  @override
  String get approveRestockTitle => 'Setujui restok';

  @override
  String get restockSameItem => 'Tambahkan ke produk yang sama';

  @override
  String get restockNewBatch => 'Buat produk baru dengan batch berbeda';

  @override
  String restockRequestAdded(String name) {
    return 'Restok $name ditambahkan ke Daftar Belanja';
  }

  @override
  String approveRestockMessage(String name, int quantity) {
    return 'Terapkan restok untuk $name ($quantity)?';
  }

  @override
  String get addAsLabel => 'Tambahkan sebagai';

  @override
  String get newProductOption => 'Produk baru';

  @override
  String get inheritProductHint =>
      'Info produk (nama, kategori, barcode, foto) diwarisi dari produk terpilih. Isi hanya detail batch baru.';

  @override
  String get selectProductTitle => 'Pilih produk';

  @override
  String get searchProductHint => 'Cari nama produk atau barcode';

  @override
  String get noMatchingProducts => 'Tidak ada produk yang cocok';

  @override
  String get themeStyleLabel => 'Gaya tema';

  @override
  String get themeStyleCozy => 'Cozy Game';

  @override
  String get themeStyleModern => 'Modern Bisnis';

  @override
  String get qtyShort => 'Jml';

  @override
  String daysLeftPill(int days) {
    return '$days hari lagi';
  }

  @override
  String get moreOptions => 'Opsi lainnya';

  @override
  String get mfgShort => 'MFG';

  @override
  String get expShort => 'EXP';

  @override
  String get dateFormatDmmmYyyy => 'd MMM yyyy';

  @override
  String get dateFormatMmmDyyyy => 'MMM d, yyyy';

  @override
  String get restockSelectBatchTitle => 'Pilih batch';

  @override
  String restockSelectBatchMessage(String name) {
    return 'Pilih batch yang akan direstok untuk $name';
  }

  @override
  String get restockNewBatchOption => 'Batch baru';

  @override
  String get exportShoppingExcelTitle => 'Ekspor daftar belanja ke Excel';

  @override
  String get exportShoppingExcelHeadline =>
      'Ekspor item daftar belanja yang belum ditandai sebagai file Excel';

  @override
  String excelShoppingExportCountMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count item belum ditandai akan diekspor ke file Excel.',
      one: '1 item belum ditandai akan diekspor ke file Excel.',
      zero: 'Tidak ada item daftar belanja yang belum ditandai.',
    );
    return '$_temp0';
  }

  @override
  String get exportNoShoppingItems =>
      'Tidak ada item daftar belanja yang belum ditandai untuk diekspor.';

  @override
  String get shoppingListEmptyExport =>
      'Tidak ada item daftar belanja yang belum ditandai untuk diekspor.';

  @override
  String get coachProductNotificationTitle => 'Notifikasi produk';

  @override
  String get coachProductNotificationBody =>
      'Ketuk lonceng pada kartu produk untuk mengaktifkan atau menonaktifkan pengingat kedaluwarsa produk tersebut.';
}
