import '../localization/app_strings.dart';

enum AppSection {
  currency,
  medicine,
  history;

  String announcement(AppStrings strings) => switch (this) {
    AppSection.currency => strings.currencyMode,
    AppSection.medicine => strings.medicineMode,
    AppSection.history => strings.historyMode,
  };
}
