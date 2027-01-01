import 'dart:typed_data';

import 'package:crypto/crypto.dart';

sealed class PackVerificationResult {
  const PackVerificationResult();
}

final class PackVerified extends PackVerificationResult {
  const PackVerified({required this.sha256, required this.sizeBytes});

  final String sha256;
  final int sizeBytes;
}

final class PackSizeMismatch extends PackVerificationResult {
  const PackSizeMismatch({
    required this.expectedBytes,
    required this.actualBytes,
  });

  final int expectedBytes;
  final int actualBytes;
}

final class PackChecksumMismatch extends PackVerificationResult {
  const PackChecksumMismatch({
    required this.expectedSha256,
    required this.actualSha256,
  });

  final String expectedSha256;
  final String actualSha256;
}

/// Verifies downloaded offline model/voice packs against their signed
/// `manifest.json` SHA-256 digest and byte size before extraction.
class ModelPackVerifier {
  const ModelPackVerifier();

  PackVerificationResult verifyBytes(
    Uint8List bytes, {
    required String expectedSha256,
    int? expectedSizeBytes,
  }) {
    if (expectedSizeBytes != null && bytes.length != expectedSizeBytes) {
      return PackSizeMismatch(
        expectedBytes: expectedSizeBytes,
        actualBytes: bytes.length,
      );
    }

    final actualDigest = sha256.convert(bytes).toString().toLowerCase();
    final normalizedExpected = expectedSha256.trim().toLowerCase();
    if (!_constantTimeEquals(actualDigest, normalizedExpected)) {
      return PackChecksumMismatch(
        expectedSha256: normalizedExpected,
        actualSha256: actualDigest,
      );
    }
    return PackVerified(sha256: actualDigest, sizeBytes: bytes.length);
  }

  /// Constant-memory streaming SHA-256 verification for large voice packs
  /// (18-28 MB) on 3 GB RAM devices.
  Future<PackVerificationResult> verifyStream(
    Stream<List<int>> byteStream, {
    required String expectedSha256,
    int? expectedSizeBytes,
  }) async {
    Digest? digest;
    final outputSink = _SingleDigestSink((value) => digest = value);
    final inputSink = sha256.startChunkedConversion(outputSink);

    var totalBytes = 0;
    await for (final chunk in byteStream) {
      totalBytes += chunk.length;
      inputSink.add(chunk);
    }
    inputSink.close();

    if (expectedSizeBytes != null && totalBytes != expectedSizeBytes) {
      return PackSizeMismatch(
        expectedBytes: expectedSizeBytes,
        actualBytes: totalBytes,
      );
    }

    final actualDigest = digest!.toString().toLowerCase();
    final normalizedExpected = expectedSha256.trim().toLowerCase();
    if (!_constantTimeEquals(actualDigest, normalizedExpected)) {
      return PackChecksumMismatch(
        expectedSha256: normalizedExpected,
        actualSha256: actualDigest,
      );
    }
    return PackVerified(sha256: actualDigest, sizeBytes: totalBytes);
  }

  static bool _constantTimeEquals(String a, String b) {
    if (a.length != b.length) return false;
    var diff = 0;
    for (var i = 0; i < a.length; i++) {
      diff |= a.codeUnitAt(i) ^ b.codeUnitAt(i);
    }
    return diff == 0;
  }
}

class _SingleDigestSink implements Sink<Digest> {
  _SingleDigestSink(this._onDigest);

  final void Function(Digest) _onDigest;

  @override
  void add(Digest data) => _onDigest(data);

  @override
  void close() {}
}
