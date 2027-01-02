import 'dart:typed_data';

enum BanknoteImageFormat {
  /// A complete image file, such as the JPEG from a still capture.
  encoded,
  yuv420,
  bgra8888,
}

class BanknoteImagePlane {
  const BanknoteImagePlane({
    required this.bytes,
    required this.bytesPerRow,
    this.bytesPerPixel,
  });

  final Uint8List bytes;
  final int bytesPerRow;

  /// Distance between neighbouring samples; null when the platform omits it.
  final int? bytesPerPixel;
}

/// An image to classify: either an encoded still or a raw live camera frame.
class BanknoteImage {
  const BanknoteImage({
    required this.format,
    required this.planes,
    required int this.width,
    required int this.height,
    this.rotationDegrees = 0,
  });

  BanknoteImage.encoded(Uint8List bytes)
    : format = BanknoteImageFormat.encoded,
      planes = [BanknoteImagePlane(bytes: bytes, bytesPerRow: bytes.length)],
      width = null,
      height = null,
      rotationDegrees = 0;

  final BanknoteImageFormat format;
  final List<BanknoteImagePlane> planes;

  /// Pixel size of a raw frame; null for encoded images, which carry their own.
  final int? width;
  final int? height;

  /// Clockwise rotation that makes a raw frame upright in portrait.
  final int rotationDegrees;

  bool get isEmpty => planes.every((plane) => plane.bytes.isEmpty);
}
