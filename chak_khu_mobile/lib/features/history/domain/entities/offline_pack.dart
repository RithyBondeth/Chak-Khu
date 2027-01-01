enum OfflinePackType { ttsVoice, currencyExpansion, ocrLang }

class OfflinePack {
  const OfflinePack({
    required this.packId,
    required this.packType,
    required this.version,
    required this.sha256,
    required this.localPath,
    required this.sizeBytes,
    required this.installedAt,
  });

  final String packId;
  final OfflinePackType packType;
  final String version;
  final String sha256;
  final String localPath;
  final int sizeBytes;
  final DateTime installedAt;

  String get formattedSize {
    final megabytes = sizeBytes / (1024 * 1024);
    if (megabytes >= 1) return '${megabytes.toStringAsFixed(1)} MB';
    final kilobytes = sizeBytes / 1024;
    return '${kilobytes.toStringAsFixed(0)} KB';
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is OfflinePack &&
          other.packId == packId &&
          other.packType == packType &&
          other.version == version &&
          other.sha256 == sha256 &&
          other.localPath == localPath &&
          other.sizeBytes == sizeBytes &&
          other.installedAt == installedAt;

  @override
  int get hashCode => Object.hash(
    packId,
    packType,
    version,
    sha256,
    localPath,
    sizeBytes,
    installedAt,
  );
}
