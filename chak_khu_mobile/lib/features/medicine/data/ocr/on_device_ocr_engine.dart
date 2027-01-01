import 'dart:typed_data';

class OcrExtraction {
  const OcrExtraction({required this.rawText, required this.meanConfidence});

  final String rawText;
  final double meanConfidence;
}

abstract interface class OnDeviceOcrEngine {
  Future<OcrExtraction> extractText(Uint8List imageBytes);
}

class OcrEngineNotConfigured implements Exception {
  const OcrEngineNotConfigured();
}

/// Explicit placeholder until Tesseract 5.5 (`tessdata_fast` khm + eng) or
/// PaddleOCR Mobile is bundled in the app.
class UnavailableOcrEngine implements OnDeviceOcrEngine {
  const UnavailableOcrEngine();

  @override
  Future<OcrExtraction> extractText(Uint8List imageBytes) {
    throw const OcrEngineNotConfigured();
  }
}
