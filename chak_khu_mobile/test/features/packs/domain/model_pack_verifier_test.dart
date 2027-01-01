import 'dart:convert';
import 'dart:typed_data';

import 'package:chak_khu_mobile/features/packs/domain/entities/pack_manifest.dart';
import 'package:chak_khu_mobile/features/packs/domain/services/model_pack_verifier.dart';
import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const verifier = ModelPackVerifier();

  group('PackManifestEntry.parseManifestJson', () {
    test('parses valid manifest entries and normalizes SHA-256 to lowercase', () {
      final digest = sha256.convert(utf8.encode('demo-pack')).toString();
      final json = jsonEncode({
        'packs': [
          {
            'pack_id': 'tts-khm-mms-int8',
            'pack_type': 'TTS_VOICE',
            'version': '1.0.0',
            'sha256': digest.toUpperCase(),
            'size_bytes': 28000000,
            'download_url': 'https://example.invalid/mms-khm.tar.gz',
          },
        ],
      });

      final entries = PackManifestEntry.parseManifestJson(json);
      expect(entries, hasLength(1));
      expect(entries.single.packId, 'tts-khm-mms-int8');
      expect(entries.single.packType, PackManifestType.ttsVoice);
      expect(entries.single.sha256, digest.toLowerCase());
    });

    test('rejects invalid SHA-256 length or unknown pack types', () {
      expect(
        () => PackManifestEntry.parseManifestJson(
          jsonEncode({
            'packs': [
              {
                'pack_id': 'bad',
                'pack_type': 'TTS_VOICE',
                'version': '1.0.0',
                'sha256': 'short',
                'size_bytes': 100,
                'download_url': 'https://example.invalid/a',
              },
            ],
          }),
        ),
        throwsFormatException,
      );
    });
  });

  group('ModelPackVerifier', () {
    final payload = Uint8List.fromList(utf8.encode('chak-khu-offline-weights'));
    final expectedSha = sha256.convert(payload).toString();

    test('verifies matching bytes and streaming chunks', () async {
      final syncResult = verifier.verifyBytes(
        payload,
        expectedSha256: expectedSha.toUpperCase(),
        expectedSizeBytes: payload.length,
      );
      expect(syncResult, isA<PackVerified>());

      final chunked = Stream<List<int>>.fromIterable([
        payload.sublist(0, 8),
        payload.sublist(8),
      ]);
      final streamResult = await verifier.verifyStream(
        chunked,
        expectedSha256: expectedSha,
        expectedSizeBytes: payload.length,
      );
      expect(streamResult, isA<PackVerified>());
      expect((streamResult as PackVerified).sizeBytes, payload.length);
    });

    test('detects size mismatch and checksum tampering', () async {
      final sizeMismatch = verifier.verifyBytes(
        payload,
        expectedSha256: expectedSha,
        expectedSizeBytes: payload.length + 1,
      );
      expect(sizeMismatch, isA<PackSizeMismatch>());

      final tampered = Uint8List.fromList([...payload.sublist(0, payload.length - 1), 0]);
      final checksumMismatch = await verifier.verifyStream(
        Stream<List<int>>.value(tampered),
        expectedSha256: expectedSha,
        expectedSizeBytes: payload.length,
      );
      expect(checksumMismatch, isA<PackChecksumMismatch>());
    });
  });
}
