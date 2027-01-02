import 'app_language.dart';

/// Text that can be shown again after the language changes.
typedef LocalizedText = String Function(AppStrings strings);

/// All text the app shows or announces, with English first and Khmer second.
///
/// Keep both languages side by side so wording can be reviewed in one place.
/// Spoken sentences use plain digits, which screen readers pronounce as numbers.
class AppStrings {
  const AppStrings(this.language);

  static const english = AppStrings(AppLanguage.english);

  final AppLanguage language;

  String _t(String english, String khmer) => switch (language) {
    AppLanguage.english => english,
    AppLanguage.khmer => khmer,
  };

  /// Extra letter spacing pulls Khmer vowels and subscripts apart.
  double letterSpacing(double english) =>
      language == AppLanguage.khmer ? 0 : english;

  String get fullStop => _t('.', '។');

  // Language switch. The label uses both languages so that it can be found by
  // someone who does not understand the current one.
  String get otherLanguageName => _t('ខ្មែរ', 'English');
  String get switchLanguageLabel => _t(
    'Switch to Khmer. ប្តូរទៅភាសាខ្មែរ',
    'ប្តូរទៅភាសាអង់គ្លេស។ Switch to English',
  );
  String get languageChanged =>
      _t('English selected.', 'បានជ្រើសរើសភាសាខ្មែរ។');

  // Navigation
  String get currency => _t('Currency', 'លុយ');
  String get medicine => _t('Medicine', 'ថ្នាំ');
  String get history => _t('History', 'ប្រវត្តិ');
  String get currencyMode => _t(
    'Currency mode. Khmer riel and US dollars active.',
    'មុខងារលុយ។ សម្រាប់ប្រាក់រៀល និងដុល្លារអាមេរិក។',
  );
  String get medicineMode => _t(
    'Medicine mode. Assistive reading tool only. Always verify critical '
        'prescriptions with a pharmacist.',
    'មុខងារថ្នាំ។ នេះគ្រាន់តែជាឧបករណ៍ជំនួយក្នុងការអានប៉ុណ្ណោះ។ '
        'សូមផ្ទៀងផ្ទាត់វេជ្ជបញ្ជាសំខាន់ៗជាមួយឱសថការីជានិច្ច។',
  );
  String get historyMode => _t(
    'History mode. Saved scans and offline packs.',
    'មុខងារប្រវត្តិ។ លទ្ធផលស្កេនដែលបានរក្សាទុក និងកញ្ចប់ទិន្នន័យក្រៅបណ្តាញ។',
  );

  // Discreet mode
  String get discreetOn =>
      _t('Discreet haptic-only mode on.', 'បានបើកមុខងារស្ងាត់ ប្រើតែរំញ័រ។');
  String get discreetOff =>
      _t('Discreet haptic-only mode off.', 'បានបិទមុខងារស្ងាត់។');
  String get discreetOnLabel => _t(
    'Discreet haptic-only mode on. Double tap to turn off.',
    'មុខងារស្ងាត់ ប្រើតែរំញ័រ កំពុងបើក។ ប៉ះពីរដងដើម្បីបិទ។',
  );
  String get discreetOffLabel => _t(
    'Discreet haptic-only mode off. Double tap to turn on.',
    'មុខងារស្ងាត់ ប្រើតែរំញ័រ កំពុងបិទ។ ប៉ះពីរដងដើម្បីបើក។',
  );
  String get discreetOnTooltip =>
      _t('Discreet haptic mode on', 'មុខងារស្ងាត់កំពុងបើក');
  String get discreetOffTooltip =>
      _t('Discreet haptic mode off', 'មុខងារស្ងាត់កំពុងបិទ');

  // Currency: screen
  String get currencyEyebrow => _t('CURRENCY', 'លុយ');
  String get currencyTitle =>
      _t('Scan Cambodian riel or US dollars', 'ស្កេនប្រាក់រៀល ឬដុល្លារអាមេរិក');
  String get currencyHint => _t(
    'Keep the whole banknote inside the frame.',
    'សូមដាក់ក្រដាសប្រាក់ទាំងមូលឱ្យនៅក្នុងស៊ុម។',
  );
  String get checkBanknote => _t('Check banknote', 'ពិនិត្យក្រដាសប្រាក់');
  String get checking => _t('Checking…', 'កំពុងពិនិត្យ…');
  String get liveScanningOn => _t(
    'Live scanning is on. Images stay on this device and are not saved.',
    'ការស្កេនផ្ទាល់កំពុងដំណើរការ។ រូបភាពស្ថិតនៅក្នុងទូរស័ព្ទនេះ '
        'ហើយមិនត្រូវបានរក្សាទុកទេ។',
  );
  String get photoStaysOnDevice => _t(
    'The captured photo stays on this device and is discarded after the check.',
    'រូបថតស្ថិតនៅក្នុងទូរស័ព្ទនេះ ហើយត្រូវលុបចោលក្រោយពេលពិនិត្យរួច។',
  );
  String get cameraPreview => _t(
    'Live camera preview. Images stay on this device.',
    'រូបភាពផ្ទាល់ពីកាមេរ៉ា។ រូបភាពស្ថិតនៅក្នុងទូរស័ព្ទនេះ។',
  );
  String get preparingCamera => _t('Preparing camera…', 'កំពុងរៀបចំកាមេរ៉ា…');
  String get cameraPaused => _t('Camera is paused.', 'កាមេរ៉ាបានផ្អាក។');
  String get scanningPaused =>
      _t('Scanning paused to save battery.', 'បានផ្អាកការស្កេនដើម្បីសន្សំថ្ម។');
  String get scanningPausedAnnouncement => _t(
    'Scanning paused to save battery. Tap the screen to resume.',
    'បានផ្អាកការស្កេនដើម្បីសន្សំថ្ម។ សូមប៉ះអេក្រង់ដើម្បីបន្ត។',
  );
  String get resumeScanning => _t('Resume scanning', 'បន្តការស្កេន');
  String get tryCameraAgain =>
      _t('Try camera again', 'សាកល្បងបើកកាមេរ៉ាម្តងទៀត');

  // Currency: flashlight
  String get flashlightOn => _t('Flashlight on.', 'បានបើកពិល។');
  String get flashlightOff => _t('Flashlight off.', 'បានបិទពិល។');
  String get flashlightOnLabel => _t(
    'Flashlight on. Double tap to turn off.',
    'ពិលកំពុងបើក។ ប៉ះពីរដងដើម្បីបិទ។',
  );
  String get flashlightOffLabel => _t(
    'Flashlight off. Double tap to turn on.',
    'ពិលកំពុងបិទ។ ប៉ះពីរដងដើម្បីបើក។',
  );
  String get turnOffFlashlight => _t('Turn off flashlight', 'បិទពិល');
  String get turnOnFlashlight => _t('Turn on flashlight', 'បើកពិល');

  // Currency: camera problems
  String get noCamera => _t(
    'This device does not have an available camera.',
    'ទូរស័ព្ទនេះមិនមានកាមេរ៉ាដែលអាចប្រើបានទេ។',
  );
  String get cameraDenied => _t(
    'Camera access was denied. Allow camera access in device settings to scan '
        'a banknote.',
    'មិនបានអនុញ្ញាតឱ្យប្រើកាមេរ៉ាទេ។ '
        'សូមអនុញ្ញាតនៅក្នុងការកំណត់ទូរស័ព្ទ ដើម្បីស្កេនក្រដាសប្រាក់។',
  );
  String get cameraPreviouslyDenied => _t(
    'Camera access is off. Allow it in device settings to scan a banknote.',
    'ការអនុញ្ញាតឱ្យប្រើកាមេរ៉ាត្រូវបានបិទ។ '
        'សូមបើកនៅក្នុងការកំណត់ទូរស័ព្ទ ដើម្បីស្កេនក្រដាសប្រាក់។',
  );
  String get cameraRestricted => _t(
    'Camera access is restricted on this device.',
    'ការប្រើកាមេរ៉ាត្រូវបានដាក់កម្រិតនៅលើទូរស័ព្ទនេះ។',
  );
  String get cameraUnavailable => _t(
    'The camera could not be started. Check camera access and try again.',
    'មិនអាចបើកកាមេរ៉ាបានទេ។ '
        'សូមពិនិត្យការអនុញ្ញាតឱ្យប្រើកាមេរ៉ា រួចសាកល្បងម្តងទៀត។',
  );

  // Currency: results
  String riel(int amount) => _t('$amount Cambodian riel', '$amount រៀល');
  String usDollars(int amount) => _t(
    amount == 1 ? '1 US dollar' : '$amount US dollars',
    '$amount ដុល្លារអាមេរិក',
  );
  String get rielBadge => _t('KHR', 'ប្រាក់រៀល');
  String get usDollarBadge => _t('USD', 'ដុល្លារអាមេរិក');
  String confidenceSpoken(int percent) =>
      _t('Confidence $percent percent.', 'ភាពជាក់លាក់ $percent ភាគរយ។');
  String confidenceShown(int percent) =>
      _t('$percent% confidence', 'ភាពជាក់លាក់ $percent%');
  String get repeat => _t('Repeat', 'ម្តងទៀត');
  String get capturing => _t(
    'Capturing a frame for local recognition.',
    'កំពុងថតរូបដើម្បីពិនិត្យនៅក្នុងទូរស័ព្ទនេះ។',
  );
  String get imageUnreadable => _t(
    'The image could not be read. Please try again.',
    'មិនអាចអានរូបភាពបានទេ។ សូមសាកល្បងម្តងទៀត។',
  );
  String get noBanknote => _t(
    'No banknote was recognized. Place the full note in the frame and try '
        'again.',
    'រកមិនឃើញក្រដាសប្រាក់ទេ។ '
        'សូមដាក់ក្រដាសប្រាក់ទាំងមូលក្នុងស៊ុម រួចសាកល្បងម្តងទៀត។',
  );
  String get currencyModelMissing => _t(
    'The photo was captured, but the on-device currency model is not installed '
        'yet. No denomination was guessed.',
    'បានថតរូបរួចហើយ ប៉ុន្តែម៉ូដែលស្គាល់លុយមិនទាន់បានដំឡើងនៅឡើយទេ។ '
        'កម្មវិធីមិនបានទស្សន៍ទាយតម្លៃលុយទេ។',
  );
  String get liveScanningOff => _t(
    'Live scanning is off because the on-device currency model is not '
        'installed yet.',
    'ការស្កេនផ្ទាល់ត្រូវបានបិទ ព្រោះម៉ូដែលស្គាល់លុយមិនទាន់បានដំឡើងនៅឡើយទេ។',
  );

  // Medicine: screen
  String get medicineEyebrow => _t('MEDICINE', 'ថ្នាំ');
  String get medicineTitle =>
      _t('Read medicine and product labels', 'អានស្លាកថ្នាំ និងស្លាកផលិតផល');
  String get medicineHint => _t(
    'Point the camera at a medicine bottle or box and tap Scan Label.',
    'សូមតម្រង់កាមេរ៉ាទៅដបថ្នាំ ឬប្រអប់ថ្នាំ រួចចុច «ស្កេនស្លាក»។',
  );
  String get holdSteady => _t('Hold steady', 'សូមកាន់ឱ្យនឹង');
  String get medicineOrder => _t(
    'Output is prioritized for safety: Drug Name, Dosage, Expiry Date, then '
        'full label text. Blurry scans below 70% confidence are rejected '
        'rather than guessed.',
    'ដើម្បីសុវត្ថិភាព កម្មវិធីអានតាមលំដាប់៖ ឈ្មោះថ្នាំ កម្រិតថ្នាំ '
        'ថ្ងៃផុតកំណត់ រួចអត្ថបទពេញលើស្លាក។ ប្រសិនបើរូបភាពព្រាល '
        'ហើយភាពជាក់លាក់ក្រោម 70% កម្មវិធីនឹងបដិសេធ ដោយមិនទស្សន៍ទាយ។',
  );
  String get scanLabel => _t('Scan Label', 'ស្កេនស្លាក');
  String get scanning => _t('Scanning…', 'កំពុងស្កេន…');
  String get scanningLabel =>
      _t('Scanning label locally…', 'កំពុងស្កេនស្លាកនៅក្នុងទូរស័ព្ទនេះ…');
  String get labelUnreadable => _t(
    'Could not read the label. Please try again.',
    'មិនអាចអានស្លាកបានទេ។ សូមសាកល្បងម្តងទៀត។',
  );
  String get labelUnclear => _t(
    'Text is blurry — please rescan or verify.',
    'អក្សរមិនច្បាស់។ សូមស្កេនម្តងទៀត ឬសុំអ្នកដែលទុកចិត្តជួយផ្ទៀងផ្ទាត់។',
  );
  String get ocrMissing => _t(
    'The on-device OCR engine is not installed yet. Always verify critical '
        'prescriptions and dosages with a pharmacist or doctor.',
    'កម្មវិធីអានអក្សរមិនទាន់បានដំឡើងនៅឡើយទេ។ '
        'សូមផ្ទៀងផ្ទាត់វេជ្ជបញ្ជា និងកម្រិតថ្នាំសំខាន់ៗ'
        'ជាមួយឱសថការី ឬគ្រូពេទ្យជានិច្ច។',
  );
  String get medicineDisclaimer => _t(
    'Assistive reading tool only. Always verify critical prescriptions and '
        'dosages with a pharmacist or doctor.',
    'នេះគ្រាន់តែជាឧបករណ៍ជំនួយក្នុងការអានប៉ុណ្ណោះ។ '
        'សូមផ្ទៀងផ្ទាត់វេជ្ជបញ្ជា និងកម្រិតថ្នាំសំខាន់ៗ'
        'ជាមួយឱសថការី ឬគ្រូពេទ្យជានិច្ច។',
  );

  // Medicine: result
  String get scannedLabel => _t('SCANNED LABEL', 'ស្លាកដែលបានស្កេន');
  String get closeResult => _t('Close result', 'បិទលទ្ធផល');
  String get unknownMedicine => _t('Unknown Medication', 'មិនស្គាល់ឈ្មោះថ្នាំ');
  String get dosageNotDetected =>
      _t('Dosage not detected', 'រកមិនឃើញកម្រិតថ្នាំ');
  String get expiryNotDetected =>
      _t('Expiry not detected', 'រកមិនឃើញថ្ងៃផុតកំណត់');
  String get expiredBadge => _t('EXPIRED', 'ផុតកំណត់ហើយ');
  String get expiringSoonBadge =>
      _t('EXPIRING SOON (≤ 30 DAYS)', 'ជិតផុតកំណត់ (ក្នុងរយៈពេល 30 ថ្ងៃ)');
  String get expiryBadge => _t('EXPIRY', 'ថ្ងៃផុតកំណត់');
  String get expiryUnknownBadge => _t('EXPIRY UNKNOWN', 'មិនដឹងថ្ងៃផុតកំណត់');
  String dosageSentence(String dosage) =>
      _t('Dosage: $dosage.', 'កម្រិតថ្នាំ៖ $dosage។');
  String get noDosageSentence =>
      _t('Dosage: Dosage not detected.', 'រកមិនឃើញកម្រិតថ្នាំទេ។');
  String expiredSentence(String expiry) => _t(
    'Warning: expired medication. Expiry date: $expiry.',
    'ប្រយ័ត្ន! ថ្នាំនេះផុតកំណត់ហើយ។ ថ្ងៃផុតកំណត់៖ $expiry។',
  );
  String expiringSoonSentence(String expiry) => _t(
    'Warning: expires within 30 days. Expiry date: $expiry.',
    'ប្រយ័ត្ន! ថ្នាំនេះនឹងផុតកំណត់ក្នុងរយៈពេល 30 ថ្ងៃ។ '
        'ថ្ងៃផុតកំណត់៖ $expiry។',
  );
  String expirySentence(String expiry) =>
      _t('Expiry date: $expiry.', 'ថ្ងៃផុតកំណត់៖ $expiry។');
  String get noExpirySentence =>
      _t('Expiry date not detected.', 'រកមិនឃើញថ្ងៃផុតកំណត់ទេ។');
  String get verifySentence => _t(
    'Assistive reading tool only. Always verify with a pharmacist or doctor.',
    'នេះគ្រាន់តែជាឧបករណ៍ជំនួយក្នុងការអានប៉ុណ្ណោះ។ '
        'សូមផ្ទៀងផ្ទាត់ជាមួយឱសថការី ឬគ្រូពេទ្យជានិច្ច។',
  );
  String get resultDisclaimer => _t(
    'Assistive reading tool only. Always verify critical prescriptions and '
        'dosages with a pharmacist, doctor, or trusted person.',
    'នេះគ្រាន់តែជាឧបករណ៍ជំនួយក្នុងការអានប៉ុណ្ណោះ។ '
        'សូមផ្ទៀងផ្ទាត់វេជ្ជបញ្ជា និងកម្រិតថ្នាំសំខាន់ៗ'
        'ជាមួយឱសថការី គ្រូពេទ្យ ឬអ្នកដែលទុកចិត្តជានិច្ច។',
  );
  String get read => _t('Read', 'អាន');
  String get slowerOn => _t('0.85x On', '0.85x បើក');
  String get save => _t('Save', 'រក្សាទុក');
  String get saved => _t('Saved', 'បានទុក');
  String get speedSlower => _t(
    'Playback speed set to slower, 0.85 times.',
    'បានកំណត់ល្បឿនអានឱ្យយឺតជាងមុន 0.85 ដង។',
  );
  String get speedNormal =>
      _t('Playback speed set to normal.', 'បានកំណត់ល្បឿនអានធម្មតាវិញ។');
  String medicineSaved(String name) => _t(
    'Saved $name to local medicine list.',
    'បានរក្សាទុក $name ក្នុងបញ្ជីថ្នាំនៅលើទូរស័ព្ទនេះ។',
  );
  String get medicineStorageMissing => _t(
    'Local medicine storage will be connected in the next milestone.',
    'ការរក្សាទុកថ្នាំនៅលើទូរស័ព្ទមិនទាន់ប្រើបាននៅឡើយទេ។',
  );

  // History
  String get historyEyebrow =>
      _t('HISTORY & PACKS', 'ប្រវត្តិ និងកញ្ចប់ទិន្នន័យ');
  String get historyTitle => _t('Your recent reads', 'អ្វីដែលបានអានថ្មីៗ');
  String get scansTab => _t('Scans', 'ស្កេន');
  String get medicinesTab => _t('Medicines', 'ថ្នាំ');
  String get packsTab => _t('Packs', 'កញ្ចប់');
  String get loadingScans =>
      _t('Loading scan history…', 'កំពុងបើកប្រវត្តិស្កេន…');
  String get loadingMedicines =>
      _t('Loading saved medicines…', 'កំពុងបើកបញ្ជីថ្នាំ…');
  String get loadingPacks =>
      _t('Loading offline packs…', 'កំពុងបើកបញ្ជីកញ្ចប់ទិន្នន័យ…');
  String get readingStorage => _t(
    'Reading local on-device SQLite storage.',
    'កំពុងអានទិន្នន័យដែលរក្សាទុកក្នុងទូរស័ព្ទនេះ។',
  );
  String get storageUnavailable =>
      _t('Local storage unavailable', 'មិនអាចបើកទិន្នន័យដែលបានរក្សាទុក');
  String get scansUnavailable => _t(
    'Scan history could not be opened on this platform.',
    'មិនអាចបើកប្រវត្តិស្កេននៅលើឧបករណ៍នេះបានទេ។',
  );
  String get medicinesUnavailable => _t(
    'Saved medicines could not be opened on this platform.',
    'មិនអាចបើកបញ្ជីថ្នាំនៅលើឧបករណ៍នេះបានទេ។',
  );
  String get packsUnavailable => _t(
    'Offline pack registry could not be opened on this platform.',
    'មិនអាចបើកបញ្ជីកញ្ចប់ទិន្នន័យនៅលើឧបករណ៍នេះបានទេ។',
  );
  String get noScans => _t('No scans saved yet', 'មិនទាន់មានលទ្ធផលស្កេនទេ');
  String get noScansDetails => _t(
    'Recognized banknotes and scanned medicine labels are stored locally on '
        'this device.',
    'ក្រដាសប្រាក់ដែលស្គាល់ និងស្លាកថ្នាំដែលបានស្កេន '
        'ត្រូវរក្សាទុកក្នុងទូរស័ព្ទនេះ។',
  );
  String get noMedicines =>
      _t('No medicines saved', 'មិនទាន់មានថ្នាំដែលបានរក្សាទុកទេ');
  String get noMedicinesDetails => _t(
    'Tap Save on any scanned medicine result sheet to keep it here for quick '
        'offline review.',
    'ក្រោយពេលស្កេនថ្នាំ សូមចុច «រក្សាទុក» '
        'ដើម្បីទុកវានៅទីនេះ សម្រាប់មើលឡើងវិញដោយមិនបាច់មានអ៊ីនធឺណិត។',
  );
  String get noPacks => _t(
    'No optional packs installed',
    'មិនទាន់បានដំឡើងកញ្ចប់ទិន្នន័យបន្ថែមទេ',
  );
  String get noPacksDetails => _t(
    'SHA-256 verified optional packs (Khmer/English neural voices and regional '
        'currencies) will appear here once installed.',
    'កញ្ចប់បន្ថែមដែលបានផ្ទៀងផ្ទាត់ដោយ SHA-256 '
        '(សំឡេងខ្មែរ/អង់គ្លេស និងរូបិយប័ណ្ណក្នុងតំបន់) '
        'នឹងបង្ហាញនៅទីនេះ ក្រោយពេលដំឡើងរួច។',
  );
  String get clearAll => _t('Clear all', 'លុបទាំងអស់');
  String get historyCleared =>
      _t('Scan history cleared.', 'បានលុបប្រវត្តិស្កេនទាំងអស់។');
  String get deleteScan => _t('Delete scan', 'លុបលទ្ធផលស្កេននេះ');
  String get deleteMedicine =>
      _t('Delete saved medicine', 'លុបថ្នាំដែលបានរក្សាទុកនេះ');
  String get removePack => _t('Remove pack', 'លុបកញ្ចប់ទិន្នន័យនេះ');
  String currencyScan(String summary) =>
      _t('Currency scan: $summary.', 'ស្កេនលុយ៖ $summary។');
  String medicineScan(String summary) =>
      _t('Medicine scan: $summary.', 'ស្កេនថ្នាំ៖ $summary។');

  /// Translates the placeholders that history stores in English. Everything
  /// read from a label is returned unchanged.
  String storedText(String value) => value
      .split(' · ')
      .map(
        (part) => part == english.unknownMedicine
            ? unknownMedicine
            : part == english.dosageNotDetected
            ? dosageNotDetected
            : part,
      )
      .join(' · ');
}
