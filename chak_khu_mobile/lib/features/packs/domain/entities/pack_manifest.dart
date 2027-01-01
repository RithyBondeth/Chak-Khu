import 'dart:convert';

enum PackManifestType { ttsVoice, currencyExpansion, ocrLang }

class PackManifestEntry {
  const PackManifestEntry({
    required this.packId,
    required this.packType,
    required this.version,
    required this.sha256,
    required this.sizeBytes,
    required this.downloadUrl,
  });

  final String packId;
  final PackManifestType packType;
  final String version;
  final String sha256;
  final int sizeBytes;
  final String downloadUrl;

  factory PackManifestEntry.fromJson(Map<String, Object?> json) {
    final packId = json['pack_id'];
    final packTypeRaw = json['pack_type'];
    final version = json['version'];
    final sha256 = json['sha256'];
    final sizeBytes = json['size_bytes'];
    final downloadUrl = json['download_url'];

    if (packId is! String ||
        packId.isEmpty ||
        packTypeRaw is! String ||
        version is! String ||
        version.isEmpty ||
        sha256 is! String ||
        sha256.length != 64 ||
        sizeBytes is! int ||
        sizeBytes <= 0 ||
        downloadUrl is! String ||
        downloadUrl.isEmpty) {
      throw const FormatException('Invalid pack manifest entry.');
    }

    final packType = switch (packTypeRaw) {
      'TTS_VOICE' => PackManifestType.ttsVoice,
      'CURRENCY_EXPANSION' => PackManifestType.currencyExpansion,
      'OCR_LANG' => PackManifestType.ocrLang,
      _ => throw FormatException('Unsupported pack_type: $packTypeRaw'),
    };

    return PackManifestEntry(
      packId: packId,
      packType: packType,
      version: version,
      sha256: sha256.toLowerCase(),
      sizeBytes: sizeBytes,
      downloadUrl: downloadUrl,
    );
  }

  static List<PackManifestEntry> parseManifestJson(String rawJson) {
    final decoded = jsonDecode(rawJson);
    final Object? packsNode = decoded is Map<String, Object?>
        ? decoded['packs']
        : decoded;
    if (packsNode is! List) {
      throw const FormatException('Manifest must contain a packs list.');
    }
    return packsNode.map((item) {
      if (item is! Map<String, Object?>) {
        throw const FormatException('Each pack entry must be a JSON object.');
      }
      return PackManifestEntry.fromJson(item);
    }).toList();
  }
}
