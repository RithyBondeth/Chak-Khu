import 'dart:async';

import 'package:camera/camera.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/accessibility/accessibility_state.dart';
import '../../../core/accessibility/haptic_service.dart';
import '../../../core/accessibility/semantics_announcer.dart';
import '../../../core/theme/app_theme.dart';
import '../../history/domain/entities/scan_record.dart';
import '../../history/history_dependencies.dart';
import '../application/errors/currency_camera_failure.dart';
import '../application/services/currency_live_scanner.dart';
import '../currency_dependencies.dart';
import '../data/camera/currency_camera_service.dart';
import '../domain/entities/banknote.dart';
import '../domain/entities/banknote_image.dart';
import '../domain/entities/banknote_recognition.dart';
import '../domain/services/currency_soundboard.dart';
import '../domain/services/temporal_smoothing_filter.dart';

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
  BanknoteRecognized? _lastRecognized;
  bool _initializing = false;
  bool _capturing = false;
  bool _torchOn = false;
  bool _appResumed = true;
  bool _liveScanning = false;
  bool _idleSuspended = false;
  bool _modelUnavailable = false;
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
      _idleSuspended = false;
    });

    try {
      final controller = await _cameraService.initialize();
      if (!mounted || request != _cameraRequest) return;
      setState(() {
        _controller = controller;
        _initializing = false;
        _torchOn = _cameraService.isTorchOn;
      });
      unawaited(_startLiveScanning());
    } on Object catch (error) {
      if (!mounted || request != _cameraRequest) return;
      setState(() {
        _cameraError = _cameraErrorMessage(error);
        _initializing = false;
        _controller = null;
        _torchOn = false;
      });
    }
  }

  Future<void> _stopCamera() async {
    if (!mounted) return;
    _cameraRequest++;
    // Update the state before waiting, so a restart is not overwritten by it.
    setState(() {
      _controller = null;
      _initializing = false;
      _torchOn = false;
      _liveScanning = false;
    });
    await _cameraService.dispose();
  }

  Future<void> _startLiveScanning({Banknote? alreadyAnnounced}) async {
    if (_modelUnavailable) return;
    final scanner = ref.read(currencyLiveScannerProvider)..wake();
    if (alreadyAnnounced != null) scanner.markAnnounced(alreadyAnnounced);

    final request = _cameraRequest;
    try {
      await _cameraService.startFrames(
        (frame) => unawaited(_handleLiveFrame(frame, request)),
      );
    } on Object {
      // "Check banknote" still works when the live stream cannot start.
    }
  }

  Future<void> _handleLiveFrame(BanknoteImage frame, int request) async {
    bool isStale() =>
        !mounted ||
        request != _cameraRequest ||
        _capturing ||
        _modelUnavailable;
    if (isStale()) return;

    final CurrencyLiveScanOutcome outcome;
    try {
      outcome = await ref.read(currencyLiveScannerProvider).processFrame(frame);
    } on Object {
      return; // Skip a frame that could not be read; the next one may be fine.
    }
    if (isStale()) return;

    switch (outcome.type) {
      case CurrencyLiveScanOutcomeType.throttled:
        return;
      case CurrencyLiveScanOutcomeType.modelUnavailable:
        setState(() {
          _modelUnavailable = true;
          _scanMessage =
              'Live scanning is off because the on-device currency model is '
              'not installed yet.';
        });
        await _cameraService.stopFrames();
      case CurrencyLiveScanOutcomeType.suspended:
        await _suspendWhenIdle();
      case CurrencyLiveScanOutcomeType.announced:
        _announceLiveResult(outcome.announcement!);
      case CurrencyLiveScanOutcomeType.pending:
      case CurrencyLiveScanOutcomeType.suppressedByCooldown:
        if (!_liveScanning) setState(() => _liveScanning = true);
    }
  }

  void _announceLiveResult(ConsensusAnnounce announcement) {
    final result = BanknoteRecognized(
      banknote: announcement.banknote,
      confidence: announcement.confidence,
    );
    setState(() {
      _lastRecognized = result;
      _scanMessage = null;
    });
    // Keep it short: a held note is announced again after each cooldown.
    _dispatchRecognitionFeedback(
      result,
      '${announcement.banknote.spokenLabel}.',
      saveToHistory: !announcement.isRepeat,
    );
  }

  Future<void> _suspendWhenIdle() async {
    const message =
        'Scanning paused to save battery. Tap the screen to resume.';
    setState(() => _idleSuspended = true);
    ref.read(accessibilityProvider.notifier).recordAnnouncement(message);
    unawaited(ref.read(hapticServiceProvider).trigger(HapticEvent.systemReady));
    if (!ref.read(accessibilityProvider).discreetHapticOnly) {
      unawaited(
        ref.read(currencySoundboardProvider).playChime(SystemChime.idleSuspend),
      );
      unawaited(
        ref.read(semanticsAnnouncerProvider).announce(context, message),
      );
    }
    await _stopCamera();
  }

  Future<void> _toggleTorch() async {
    final enabled = await _cameraService.setTorchEnabled(!_torchOn);
    if (!mounted) return;
    setState(() => _torchOn = enabled);
    final message = enabled ? 'Flashlight on.' : 'Flashlight off.';
    ref.read(accessibilityProvider.notifier).recordAnnouncement(message);
    unawaited(ref.read(hapticServiceProvider).trigger(HapticEvent.systemReady));
    if (!ref.read(accessibilityProvider).discreetHapticOnly) {
      unawaited(
        ref.read(semanticsAnnouncerProvider).announce(context, message),
      );
    }
  }

  String _cameraErrorMessage(Object error) {
    if (error is CurrencyCameraFailure) {
      return switch (error.reason) {
        CurrencyCameraFailureReason.noCamera =>
          'This device does not have an available camera.',
        CurrencyCameraFailureReason.permissionDenied =>
          'Camera access was denied. Allow camera access in device settings to scan a banknote.',
        CurrencyCameraFailureReason.permissionPreviouslyDenied =>
          'Camera access is off. Allow it in device settings to scan a banknote.',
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
    final request = _cameraRequest;
    Banknote? announced;
    setState(() {
      _capturing = true;
      _scanMessage = 'Capturing a frame for local recognition.';
    });

    try {
      await _cameraService.stopFrames();
      final imageBytes = await _cameraService.capture();
      if (!mounted) return;
      final result = await ref.read(recognizeBanknoteProvider)(
        BanknoteImage.encoded(imageBytes),
      );
      if (!mounted) return;
      final message = _recognitionMessage(result);
      setState(() {
        _scanMessage = message;
        if (result is BanknoteRecognized) {
          _lastRecognized = result;
          announced = result.banknote;
        }
      });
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
      if (mounted) {
        setState(() => _capturing = false);
        if (request == _cameraRequest) {
          unawaited(_startLiveScanning(alreadyAnnounced: announced));
        }
      }
    }
  }

  void _dispatchRecognitionFeedback(
    BanknoteRecognition result,
    String message, {
    bool saveToHistory = true,
  }) {
    ref.read(accessibilityProvider.notifier).recordAnnouncement(message);
    if (result case BanknoteRecognized(:final banknote, :final confidence)) {
      if (saveToHistory) {
        unawaited(_recordCurrencyScan(banknote, confidence));
      }
      if (!ref.read(accessibilityProvider).discreetHapticOnly) {
        unawaited(ref.read(currencySoundboardProvider).playBanknote(banknote));
      }
    }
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

  void _repeatLastRecognized() {
    final recognized = _lastRecognized;
    if (recognized == null) return;
    final message = _recognitionMessage(recognized);
    unawaited(
      ref.read(currencySoundboardProvider).playBanknote(recognized.banknote),
    );
    unawaited(ref.read(semanticsAnnouncerProvider).announce(context, message));
  }

  Future<void> _recordCurrencyScan(Banknote banknote, double confidence) async {
    try {
      await ref
          .read(historyRepositoryProvider)
          .recordScan(
            mode: ScanMode.currency,
            parsedSummary: banknote.displayLabel,
            currencyCode: banknote.currency == CurrencyCode.khr ? 'KHR' : 'USD',
            denomination: banknote.denomination,
            confidence: confidence,
          );
    } on Object {
      // Never block audio/haptic banknote readout if storage is unavailable.
    }
  }

  String _recognitionMessage(BanknoteRecognition result) => switch (result) {
    BanknoteRecognized(:final banknote, :final confidence) =>
      '${banknote.spokenLabel}. Confidence ${(confidence * 100).round()} percent.',
    BanknoteNotRecognized() =>
      'No banknote was recognized. Place the full note in the frame and try again.',
    CurrencyModelUnavailable() =>
      'The photo was captured, but the on-device currency model is not installed yet. No denomination was guessed.',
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
    final lastRecognized = _lastRecognized;

    return SafeArea(
      top: false,
      child: LayoutBuilder(
        builder: (context, constraints) => GestureDetector(
          behavior: HitTestBehavior.translucent,
          // Screen readers use the "Resume scanning" button instead.
          excludeFromSemantics: true,
          onTap: _idleSuspended ? _initializeCamera : null,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: constraints.maxHeight - 48,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'CURRENCY · លុយ',
                          style: textTheme.labelLarge?.copyWith(
                            color: AppColors.currency,
                            letterSpacing: 1.2,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Semantics(
                        button: true,
                        toggled: _torchOn,
                        label: _torchOn
                            ? 'Flashlight on. Double tap to turn off.'
                            : 'Flashlight off. Double tap to turn on.',
                        child: IconButton(
                          onPressed: controller != null ? _toggleTorch : null,
                          tooltip: _torchOn
                              ? 'Turn off flashlight'
                              : 'Turn on flashlight',
                          constraints: const BoxConstraints(
                            minWidth: 64,
                            minHeight: 64,
                          ),
                          icon: Icon(
                            _torchOn
                                ? Icons.flashlight_on
                                : Icons.flashlight_off_outlined,
                            color: _torchOn ? AppColors.focus : AppColors.text,
                            size: 28,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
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
                  if (lastRecognized != null) ...[
                    _DenominationResultBanner(
                      recognized: lastRecognized,
                      onRepeat: _repeatLastRecognized,
                    ),
                    const SizedBox(height: 16),
                  ],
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
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                              ),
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
                      _scanMessage ??
                          (_liveScanning
                              ? 'Live scanning is on. Images stay on this device and are not saved.'
                              : 'The captured photo stays on this device and is discarded after the check.'),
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
                label: 'Live camera preview. Images stay on this device.',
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
                          _cameraError ??
                              (_idleSuspended
                                  ? 'Scanning paused to save battery.'
                                  : 'Camera is paused.'),
                          style: textTheme.bodyLarge?.copyWith(height: 1.45),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          height: 56,
                          child: OutlinedButton.icon(
                            onPressed: _initializeCamera,
                            icon: const Icon(Icons.refresh),
                            label: Text(
                              _idleSuspended
                                  ? 'Resume scanning'
                                  : 'Try camera again',
                            ),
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

class _DenominationResultBanner extends StatelessWidget {
  const _DenominationResultBanner({
    required this.recognized,
    required this.onRepeat,
  });

  final BanknoteRecognized recognized;
  final VoidCallback onRepeat;

  @override
  Widget build(BuildContext context) {
    final banknote = recognized.banknote;
    final isKhr = banknote.currency == CurrencyCode.khr;
    final badgeColor = isKhr ? AppColors.currency : AppColors.medicine;
    final confidencePct = (recognized.confidence * 100).round();

    return Semantics(
      container: true,
      label: '${banknote.spokenLabel}. Confidence $confidencePct percent.',
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.border, width: 1.5),
        ),
        clipBehavior: Clip.antiAlias,
        // Rounded borders must be one color, so the accent edge is drawn inside.
        child: Container(
          decoration: BoxDecoration(
            border: Border(top: BorderSide(color: badgeColor, width: 3)),
          ),
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isKhr ? 'KHR · រៀល' : 'USD · ដុល្លារ',
                      style: TextStyle(
                        color: badgeColor,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.1,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      banknote.displayLabel,
                      style: Theme.of(context).textTheme.displayLarge?.copyWith(
                        fontSize: 44,
                        color: AppColors.text,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$confidencePct% confidence',
                      style: const TextStyle(
                        color: AppColors.secondaryText,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(
                height: 64,
                child: OutlinedButton.icon(
                  onPressed: onRepeat,
                  icon: const Icon(Icons.volume_up_outlined),
                  label: const Text('Repeat'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
