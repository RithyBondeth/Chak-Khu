import 'package:chak_khu_mobile/core/app.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('opens the currency scanner and exposes the other sections', (
    tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: ChakKhuApp()));

    expect(find.text('Chak-Khu · ចក្ខុ'), findsOneWidget);
    expect(find.text('Scan Cambodian riel or US dollars'), findsOneWidget);
    expect(find.text('Medicine'), findsOneWidget);
    expect(find.text('History'), findsOneWidget);
  });
}
