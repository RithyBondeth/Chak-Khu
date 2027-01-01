import 'dart:typed_data';

import 'package:camera/camera.dart';

import '../../application/errors/currency_camera_failure.dart';
import 'image_file_cleanup.dart';

class CurrencyCameraService {
  CameraController? _controller;
  bool _torchOn = false;

  CameraController? get controller => _controller;
  bool get isTorchOn => _torchOn;

  Future<CameraController> initialize() async {
    await dispose();
    CameraController? controller;

    try {
      final cameras = await availableCameras();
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
      );
      _controller = controller;
      await controller.initialize();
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

  Future<void> dispose() async {
    final controller = _controller;
    _controller = null;
    _torchOn = false;
    await controller?.dispose();
  }
}
