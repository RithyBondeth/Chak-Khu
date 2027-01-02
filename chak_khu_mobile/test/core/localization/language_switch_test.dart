import 'package:camera/camera.dart';
import 'package:chak_khu_mobile/core/accessibility/semantics_announcer.dart';
import 'package:chak_khu_mobile/core/app.dart';
import 'package:chak_khu_mobile/core/localization/app_language.dart';
import 'package:chak_khu_mobile/core/localization/language_controller.dart';
import 'package:chak_khu_mobile/core/localization/language_storage.dart';
import 'package:chak_khu_mobile/features/currency/application/errors/currency_camera_failure.dart';
import 'package:chak_khu_mobile/features/currency/currency_dependencies.dart';
import 'package:chak_khu_mobile/features/currency/data/camera/currency_camera_service.dart';
import 'package:chak_khu_mobile/features/history/history_dependencies.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/in_memory_history_repository.dart';

class _MemoryStorage implements LanguageStorage {
  _MemoryStorage([this.code]);

  String? code;

  @override
  Future<String?> read() async => code;

  @override
  Future<void> write(String code) async => this.code = code;
}

class _BrokenStorage implements LanguageStorage {
  @override
  Future<String?> read() => Future.error(StateError('no storage'));

  @override
  Future<void> write(String code) => Future.error(StateError('no storage'));
}

class _NoCamera extends CurrencyCameraService {
  @override
  Future<CameraController> initialize() => Future.error(
    const CurrencyCameraFailure(CurrencyCameraFailureReason.noCamera),
  );

  @override
  Future<void> dispose() async {}
}

class _FakeAnnouncer implements SemanticsAnnouncer {
  final List<String> announcements = [];

  @override
  Future<void> announce(BuildContext context, String message) async {
    announcements.add(message);
  }
}

void main() {
  Future<_FakeAnnouncer> openApp(
    WidgetTester tester, {
    required LanguageStorage storage,
    AppLanguage? saved,
  }) async {
    final repository = InMemoryHistoryRepository();
    addTearDown(repository.dispose);
    final announcer = _FakeAnnouncer();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          savedLanguageProvider.overrideWithValue(saved),
          currencyCameraServiceProvider.overrideWithValue(_NoCamera()),
          languageStorageProvider.overrideWithValue(storage),
          historyRepositoryProvider.overrideWithValue(repository),
          semanticsAnnouncerProvider.overrideWithValue(announcer),
        ],
        child: const ChakKhuApp(),
      ),
    );
    await tester.pumpAndSettle();
    return announcer;
  }

  testWidgets('switches the whole app to Khmer, announces and remembers it', (
    tester,
  ) async {
    final storage = _MemoryStorage();
    final announcer = await openApp(tester, storage: storage);
    expect(find.text('Check banknote'), findsOneWidget);
    // A message that is already on screen has to change language too.
    expect(
      find.textContaining('does not have an available camera'),
      findsOneWidget,
    );

    await tester.tap(find.text('ខ្មែរ'));
    await tester.pumpAndSettle();

    expect(find.text('ពិនិត្យក្រដាសប្រាក់'), findsOneWidget);
    expect(find.textContaining('មិនមានកាមេរ៉ាដែលអាចប្រើបានទេ'), findsOneWidget);
    expect(
      find.textContaining('does not have an available camera'),
      findsNothing,
    );
    expect(announcer.announcements.last, 'បានជ្រើសរើសភាសាខ្មែរ។');
    expect(storage.code, 'km');

    await tester.tap(find.text('ថ្នាំ').last);
    await tester.pumpAndSettle();
    expect(announcer.announcements.last, startsWith('មុខងារថ្នាំ។'));
    expect(find.text('ស្កេនស្លាក'), findsOneWidget);

    await tester.tap(find.text('ប្រវត្តិ').last);
    await tester.pumpAndSettle();
    expect(find.text('មិនទាន់មានលទ្ធផលស្កេនទេ'), findsOneWidget);

    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();
    expect(find.text('No scans saved yet'), findsOneWidget);
    expect(storage.code, 'en');
  });

  testWidgets('opens in the saved language', (tester) async {
    await openApp(
      tester,
      storage: _MemoryStorage('km'),
      saved: AppLanguage.khmer,
    );
    expect(find.text('ពិនិត្យក្រដាសប្រាក់'), findsOneWidget);
    expect(
      Localizations.localeOf(tester.element(find.byType(NavigationBar))),
      const Locale('km'),
    );
  });

  testWidgets('still switches when the choice cannot be saved', (tester) async {
    await openApp(tester, storage: _BrokenStorage());
    await tester.tap(find.text('ខ្មែរ'));
    await tester.pumpAndSettle();
    expect(find.text('ពិនិត្យក្រដាសប្រាក់'), findsOneWidget);
  });

  test('ignores a missing, unknown, or unreadable saved language', () async {
    expect(await loadSavedLanguage(_MemoryStorage('km')), AppLanguage.khmer);
    expect(await loadSavedLanguage(_MemoryStorage()), isNull);
    expect(await loadSavedLanguage(_MemoryStorage('xx')), isNull);
    expect(await loadSavedLanguage(_BrokenStorage()), isNull);
  });
}
