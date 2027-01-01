import 'dart:async';

import 'package:camera/camera.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/accessibility/accessibility_state.dart';
import '../../../core/accessibility/haptic_service.dart';
import '../../../core/accessibility/semantics_announcer.dart';
import '../../../core/theme/app_theme.dart';
import '../application/errors/currency_camera_failure.dart';
import '../currency_dependencies.dart';
import '../data/camera/currency_camera_service.dart';
import '../domain/entities/banknote.dart';
import '../domain/entities/banknote_recognition.dart';

class CurrencyPage extends ConsumerStatefulWidget {
  const CurrencyPage({this.isActive = true, super.key});

  final bool isActive;

  @override
  ConsumerState<CurrencyPage> createState() => _CurrencyPageState();
}

class _CurrencyPageState extends ConsumerState<CurrencyPage>
    with WidgetsBindingObserver {
  late final CurrencyCameraService _cameraService;
  CameraController? _controller;
  String? _cameraError;
  String? _scanMessage;
  bool _initializing = false;
  bool _capturing = false;
  bool _appResumed = true;
  int _cameraRequest = 0;

  @override
  void initState() {
    super.initState();
    _cameraService = ref.read(currencyCameraServiceProvider);
    WidgetsBinding.instance.addObserver(this);
    if (widget.isActive) unawaited(_initializeCamera());
  }

  @override
  void didUpdateWidget(covariant CurrencyPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isActive == oldWidget.isActive) return;
    if (widget.isActive && _appResumed) {
      unawaited(_initializeCamera());
    } else {
      unawaited(_stopCamera());
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _appResumed = state == AppLifecycleState.resumed;
    if (!_appResumed) {
      unawaited(_stopCamera());
    } else if (widget.isActive) {
      unawaited(_initializeCamera());
    }
  }

  Future<void> _initializeCamera() async {
    if (!mounted ||
        !widget.isActive ||
        !_appResumed ||
        _initializing ||
        _controller?.value.isInitialized == true) {
      return;
    }

    final request = ++_cameraRequest;
    setState(() {
      _initializing = true;
      _cameraError = null;
    });

    try {
      final controller = await ref
          .read(currencyCameraServiceProvider)
          .initialize();
      if (!mounted || request != _cameraRequest || !widget.isActive) {
        await ref.read(currencyCameraServiceProvider).dispose();
        return;
      }
      setState(() {
        _controller = controller;
        _initializing = false;
      });
    } on Object catch (error) {
      if (!mounted || request != _cameraRequest) return;
      setState(() {
        _cameraError = _cameraErrorMessage(error);
        _initializing = false;
        _controller = null;
      });
    }
  }

  Future<void> _stopCamera() async {
    _cameraRequest++;
    await ref.read(currencyCameraServiceProvider).dispose();
    if (!mounted) return;
    setState(() {
      _controller = null;
      _initializing = false;
    });
  }

  String _cameraErrorMessage(Object error) {
    if (error is CurrencyCameraFailure) {
      return switch (error.reason) {
        CurrencyCameraFailureReason.noCamera =>
          'This device does not have an available camera.',
        CurrencyCameraFailureReason.permissionDenied => 'Camera access was denied. Allow camera access in device settings to scan a banknote.',
        CurrencyCameraFailureReason.permissionPreviouslyDenied => 'Camera access is off. Allow it in device settings to scan a banknote.',
        CurrencyCameraFailureReason.accessRestricted =>
          'Camera access is restricted on this device.',
        CurrencyCameraFailureReason.unavailable =>
          'The camera could not be started. Check camera access and try again.',
      };
    }
    return 'The camera could not be started. Check camera access and try again.';
  }

  Future<void> _captureAndRecognize() async {
    if (_capturing || _controller?.value.isInitialized != true) return;
    setState(() {
      _capturing = true;
      _scanMessage = 'Capturing a frame for local recognition.';
    });

    try {
      final imageBytes = await _cameraService.capture();
      final result = await ref.read(recognizeBanknoteProvider)(imageBytes);
      if (!mounted) return;
      final message = _recognitionMessage(result);
      setState(() => _scanMessage = message);
      _dispatchRecognitionFeedback(result, message);
    } on Object {
      if (!mounted) return;
      const message = 'The image could not be read. Please try again.';
      setState(() => _scanMessage = message);
      ref.read(accessibilityProvider.notifier).recordAnnouncement(message);
      unawaited(
        ref.read(hapticServiceProvider).trigger(HapticEvent.framingWarning),
      );
      if (!ref.read(accessibilityProvider).discreetHapticOnly) {
        unawaited(
          ref.read(semanticsAnnouncerProvider).announce(context, message),
        );
      }
    } finally {
      if (mounted) setState(() => _capturing = false);
    }
  }

  void _dispatchRecognitionFeedback(
    BanknoteRecognition result,
    String message,
  ) {
    ref.read(accessibilityProvider.notifier).recordAnnouncement(message);
    final hapticEvent = switch (result) {
      BanknoteRecognized(:final banknote) => switch (banknote.hapticTier) {
        BanknoteHapticTier.smallKhr => HapticEvent.smallKhr,
        BanknoteHapticTier.mediumKhr => HapticEvent.mediumKhr,
        BanknoteHapticTier.largeKhr => HapticEvent.largeKhr,
        BanknoteHapticTier.usd => HapticEvent.usdBill,
      },
      BanknoteNotRecognized() => HapticEvent.framingWarning,
      CurrencyModelUnavailable() => HapticEvent.systemReady,
    };
    unawaited(ref.read(hapticServiceProvider).trigger(hapticEvent));
    if (!ref.read(accessibilityProvider).discreetHapticOnly) {
      unawaited(
        ref.read(semanticsAnnouncerProvider).announce(context, message),
      );
    }
  }

  String _recognitionMessage(BanknoteRecognition result) => switch (result) {
    BanknoteRecognized(:final banknote, :final confidence) =>
      '${banknote.spokenLabel}. Confidence ${(confidence * 100).round()} percent.',
    BanknoteNotRecognized() => 'No banknote was recognized. Place the full note in the frame and try again.',
    CurrencyModelUnavailable() => 'The photo was captured, but the on-device currency model is not installed yet. No denomination was guessed.',
  };

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    unawaited(_cameraService.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    final textTheme = Theme.of(context).textTheme;

    return SafeArea(
      top: false,
      child: LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight - 48),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'CURRENCY · លុយ',
                  style: textTheme.labelLarge?.copyWith(
                    color: AppColors.currency,
                    letterSpacing: 1.2,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 10),
                Semantics(
                  header: true,
                  child: Text(
                    'Scan Cambodian riel or US dollars',
                    style: textTheme.headlineSmall?.copyWith(
                      color: AppColors.text,
                      height: 1.25,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Keep the whole banknote inside the frame.',
                  style: textTheme.bodyLarge?.copyWith(
                    color: AppColors.secondaryText,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 20),
                _cameraPanel(context, controller),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 72,
                  child: FilledButton.icon(
                    onPressed: controller != null && !_capturing
                        ? _captureAndRecognize
                        : null,
                    icon: _capturing
                        ? const SizedBox.square(
                            dimension: 22,
                            child: CircularProgressIndicator(strokeWidth: 2.5),
                          )
                        : const Icon(Icons.camera_alt_outlined, size: 26),
                    label: Text(
                      _capturing ? 'Checking…' : 'Check banknote',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Semantics(
                  liveRegion: true,
                  child: Text(
                    _scanMessage ?? 'The captured photo stays on this device and is discarded after the check.',
                    style: textTheme.bodyMedium?.copyWith(
                      color: _scanMessage == null
                          ? AppColors.secondaryText
                          : AppColors.focus,
                      height: 1.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _cameraPanel(BuildContext context, CameraController? controller) {
    final textTheme = Theme.of(context).textTheme;

    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: Container(
        height: 300,
        width: double.infinity,
        decoration: BoxDecoration(
          color: AppColors.surface,
          border: Border.all(color: AppColors.border, width: 2),
          borderRadius: BorderRadius.circular(20),
        ),
        child: controller != null && controller.value.isInitialized
            ? Semantics(
                label: 'Live camera preview. No image is saved until you scan.',
                child: Center(
                  child: CameraPreview(
                    controller,
                    child: const ExcludeSemantics(child: _FramingOverlay()),
                  ),
                ),
              )
            : Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (_initializing) ...[
                        const CircularProgressIndicator(color: AppColors.focus),
                        const SizedBox(height: 16),
                        Text(
                          'Preparing camera…',
                          style: textTheme.bodyLarge,
                          textAlign: TextAlign.center,
                        ),
                      ] else ...[
                        Icon(
                          _cameraError == null
                              ? Icons.camera_alt_outlined
                              : Icons.no_photography_outlined,
                          size: 40,
                          color: _cameraError == null
                              ? AppColors.focus
                              : AppColors.warning,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          _cameraError ?? 'Camera is paused.',
                          style: textTheme.bodyLarge?.copyWith(height: 1.45),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          height: 56,
                          child: OutlinedButton.icon(
                            onPressed: _cameraError == null
                                ? null
                                : _initializeCamera,
                            icon: const Icon(Icons.refresh),
                            label: const Text('Try camera again'),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
      ),
    );
  }
}

class _FramingOverlay extends StatelessWidget {
  const _FramingOverlay();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(28),
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.focus, width: 3),
          borderRadius: BorderRadius.circular(18),
        ),
      ),
    );
  }
}
