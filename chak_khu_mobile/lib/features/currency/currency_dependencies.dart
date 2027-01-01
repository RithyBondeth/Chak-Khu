import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'application/services/currency_live_scanner.dart';
import 'application/use_cases/recognize_banknote.dart';
import 'data/camera/currency_camera_service.dart';
import 'data/recognition/on_device_banknote_classifier.dart';
import 'data/repositories/on_device_currency_recognition_repository.dart';
import 'domain/repositories/currency_recognition_repository.dart';
import 'domain/services/currency_soundboard.dart';

final currencyCameraServiceProvider = Provider<CurrencyCameraService>((ref) {
  final service = CurrencyCameraService();
  ref.onDispose(() => unawaited(service.dispose()));
  return service;
});

final onDeviceBanknoteClassifierProvider = Provider<OnDeviceBanknoteClassifier>(
  (ref) => const UnavailableBanknoteClassifier(),
);

final currencyRecognitionRepositoryProvider =
    Provider<CurrencyRecognitionRepository>((ref) {
      return OnDeviceCurrencyRecognitionRepository(
        classifier: ref.watch(onDeviceBanknoteClassifierProvider),
      );
    });

final recognizeBanknoteProvider = Provider<RecognizeBanknote>((ref) {
  return RecognizeBanknote(ref.watch(currencyRecognitionRepositoryProvider));
});

final currencySoundboardProvider = Provider<CurrencySoundboard>(
  (ref) => const UnconfiguredCurrencySoundboard(),
);

final currencyLiveScannerProvider = Provider<CurrencyLiveScanner>((ref) {
  return CurrencyLiveScanner(
    recognizeBanknote: ref.watch(recognizeBanknoteProvider),
  );
});
