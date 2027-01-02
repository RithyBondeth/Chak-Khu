import '../../../core/localization/app_strings.dart';
import '../application/errors/currency_camera_failure.dart';
import '../domain/entities/banknote.dart';
import '../domain/entities/banknote_recognition.dart';

extension CurrencyText on AppStrings {
  String banknote(Banknote banknote) => switch (banknote.currency) {
    CurrencyCode.khr => riel(banknote.denomination),
    CurrencyCode.usd => usDollars(banknote.denomination),
  };

  String banknoteSentence(Banknote note) => '${banknote(note)}$fullStop';

  String recognition(BanknoteRecognition result) => switch (result) {
    BanknoteRecognized(:final banknote, :final confidence) =>
      '${banknoteSentence(banknote)} '
          '${confidenceSpoken((confidence * 100).round())}',
    BanknoteNotRecognized() => noBanknote,
    CurrencyModelUnavailable() => currencyModelMissing,
  };

  String cameraError(Object error) {
    if (error is! CurrencyCameraFailure) return cameraUnavailable;
    return switch (error.reason) {
      CurrencyCameraFailureReason.noCamera => noCamera,
      CurrencyCameraFailureReason.permissionDenied => cameraDenied,
      CurrencyCameraFailureReason.permissionPreviouslyDenied =>
        cameraPreviouslyDenied,
      CurrencyCameraFailureReason.accessRestricted => cameraRestricted,
      CurrencyCameraFailureReason.unavailable => cameraUnavailable,
    };
  }
}
