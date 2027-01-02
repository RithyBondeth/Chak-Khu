/// Web has no local file storage, so the choice lasts until the page closes.
class LanguageStorage {
  const LanguageStorage();

  Future<String?> read() async => null;

  Future<void> write(String code) async {}
}
