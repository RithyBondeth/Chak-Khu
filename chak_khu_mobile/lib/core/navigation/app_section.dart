enum AppSection {
  currency,
  medicine,
  history;

  String get spokenAnnouncement => switch (this) {
    AppSection.currency => 'Currency mode. Khmer riel and US dollars active.',
    AppSection.medicine =>
      'Medicine mode. Assistive reading tool only. Always verify critical prescriptions with a pharmacist.',
    AppSection.history => 'History mode. Saved scans and offline packs.',
  };
}
