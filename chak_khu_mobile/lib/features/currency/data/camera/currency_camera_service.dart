import 'dart:typed_data';

import 'package:camera/camera.dart';

import '../../application/errors/currency_camera_failure.dart';
import '../../domain/entities/banknote_image.dart';
import 'image_file_cleanup.dart';

class CurrencyCameraService {
  CameraController? _controller;
  bool _torchOn = false;

  /// Changes on every initialize or dispose, so an initialization that was
  /// overtaken cannot replace or outlive the current camera.
  int _generation = 0;

  CameraController? get controller => _controller;
  bool get isTorchOn => _torchOn;

  Future<CameraController> initialize() async {
    final generation = ++_generation;
    await _releaseCurrent();
    CameraController? controller;

    try {
      final cameras = await availableCameras();
      _throwIfOvertaken(generation);
      if (cameras.isEmpty) {
        throw const CurrencyCameraFailure(CurrencyCameraFailureReason.noCamera);
      }

      final camera = cameras.firstWhere(
        (item) => item.lensDirection == CameraLensDirection.back,
        orElse: () => cameras.first,
      );
      controller = CameraController(
        camera,
        ResolutionPreset.medium,
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.yuv420,
      );
      _controller = controller;
      await controller.initialize();
      _throwIfOvertaken(generation);
      _torchOn = false;
      return controller;
    } on CameraException catch (error) {
      await _discardController(controller);
      throw CurrencyCameraFailure(_failureReason(error.code));
    } catch (_) {
      await _discardController(controller);
      rethrow;
    }
  }

  void _throwIfOvertaken(int generation) {
    if (generation != _generation) {
      throw const CurrencyCameraFailure(
        CurrencyCameraFailureReason.unavailable,
      );
    }
  }

  /// Streams live frames to [onFrame] until [stopFrames] or [dispose].
  ///
  /// Does nothing where the platform cannot stream; still capture keeps working.
  Future<void> startFrames(void Function(BanknoteImage frame) onFrame) async {
    final controller = _controller;
    if (controller == null ||
        !controller.value.isInitialized ||
        controller.value.isStreamingImages ||
        !controller.supportsImageStreaming()) {
      return;
    }
    final rotation = controller.description.sensorOrientation;
    await controller.startImageStream((image) {
      final frame = _toBanknoteImage(image, rotation);
      if (frame != null) onFrame(frame);
    });
  }

  Future<void> stopFrames() => _stopStream(_controller);

  Future<void> _stopStream(CameraController? controller) async {
    if (controller == null || !controller.value.isStreamingImages) return;
    try {
      await controller.stopImageStream();
    } on CameraException {
      // The stream already ended with the camera.
    }
  }

  BanknoteImage? _toBanknoteImage(CameraImage image, int rotationDegrees) {
    final format = switch (image.format.group) {
      ImageFormatGroup.yuv420 => BanknoteImageFormat.yuv420,
      ImageFormatGroup.bgra8888 => BanknoteImageFormat.bgra8888,
      _ => null,
    };
    if (format == null) return null;
    return BanknoteImage(
      format: format,
      width: image.width,
      height: image.height,
      rotationDegrees: rotationDegrees,
      planes: [
        for (final plane in image.planes)
          BanknoteImagePlane(
            bytes: plane.bytes,
            bytesPerRow: plane.bytesPerRow,
            bytesPerPixel: plane.bytesPerPixel,
          ),
      ],
    );
  }

  Future<bool> setTorchEnabled(bool enabled) async {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) {
      _torchOn = false;
      return false;
    }
    try {
      await controller.setFlashMode(enabled ? FlashMode.torch : FlashMode.off);
      _torchOn = enabled;
      return _torchOn;
    } on Object {
      _torchOn = false;
      return false;
    }
  }

  CurrencyCameraFailureReason _failureReason(String code) => switch (code) {
    'CameraAccessDenied' => CurrencyCameraFailureReason.permissionDenied,
    'CameraAccessDeniedWithoutPrompt' =>
      CurrencyCameraFailureReason.permissionPreviouslyDenied,
    'CameraAccessRestricted' => CurrencyCameraFailureReason.accessRestricted,
    _ => CurrencyCameraFailureReason.unavailable,
  };

  Future<void> _discardController(CameraController? controller) async {
    if (controller == null) return;
    if (identical(_controller, controller)) {
      _controller = null;
      _torchOn = false;
    }
    await controller.dispose();
  }

  Future<Uint8List> capture() async {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) {
      throw StateError('The camera is not ready.');
    }

    final file = await controller.takePicture();
    try {
      return await file.readAsBytes();
    } finally {
      await discardCapturedImage(file.path);
    }
  }

  Future<void> dispose() {
    _generation++;
    return _releaseCurrent();
  }

  Future<void> _releaseCurrent() async {
    final controller = _controller;
    _controller = null;
    _torchOn = false;
    await _stopStream(controller);
    await controller?.dispose();
  }
}
