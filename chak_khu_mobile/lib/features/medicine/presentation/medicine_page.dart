import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/accessibility/accessibility_state.dart';
import '../../../core/accessibility/haptic_service.dart';
import '../../../core/accessibility/semantics_announcer.dart';
import '../../../core/theme/app_theme.dart';
import '../../history/domain/entities/scan_record.dart';
import '../../history/history_dependencies.dart';
import '../domain/entities/parsed_medicine.dart';
import '../medicine_dependencies.dart';
import 'widgets/scanned_medicine_result_sheet.dart';

class MedicinePage extends ConsumerStatefulWidget {
  const MedicinePage({this.captureFrame, this.now, super.key});

  /// Optional frame provider hook (used by tests and upcoming high-res camera
  /// capture integration).
  final Future<Uint8List> Function()? captureFrame;
  final DateTime? now;

  @override
  ConsumerState<MedicinePage> createState() => _MedicinePageState();
}

class _MedicinePageState extends ConsumerState<MedicinePage> {
  bool _scanning = false;
  String? _statusMessage;

  Future<void> _scanLabel() async {
    if (_scanning) return;
    setState(() {
      _scanning = true;
      _statusMessage = 'Scanning label locally…';
    });

    try {
      final bytes = widget.captureFrame != null
          ? await widget.captureFrame!()
          : Uint8List.fromList(const [0]);
      final result = await ref.read(scanMedicineLabelProvider)(bytes);
      if (!mounted) return;
      setState(() => _scanning = false);
      await _handleScanResult(result);
    } on Object {
      if (!mounted) return;
      const message = 'Could not read the label. Please try again.';
      setState(() {
        _scanning = false;
        _statusMessage = message;
      });
      _announce(message, HapticEvent.framingWarning);
    } finally {
      if (mounted && _scanning) setState(() => _scanning = false);
    }
  }

  Future<void> _handleScanResult(MedicineScanResult result) async {
    switch (result) {
      case MedicineScanParsed(:final medicine):
        final now = widget.now ?? DateTime.now();
        final summary = medicine.spokenSummary(now);
        setState(
          () => _statusMessage = '${medicine.drugName} · ${medicine.dosageLabel}',
        );
        unawaited(_recordMedicineScan(medicine, now));
        final alert = medicine.expiryAlertLevel(now);
        final haptic =
            (alert == ExpiryAlertLevel.expired ||
                alert == ExpiryAlertLevel.expiringSoon)
            ? HapticEvent.framingWarning
            : HapticEvent.scanSucceeded;
        _announce(summary, haptic);
        await showModalBottomSheet<void>(
          context: context,
          isScrollControlled: true,
          backgroundColor: AppColors.background,
          builder: (_) => FractionallySizedBox(
            heightFactor: 0.94,
            child: ScannedMedicineResultSheet(
              medicine: medicine,
              now: widget.now,
              onSaveMedicine: (saved) => unawaited(_saveMedicine(saved, now)),
            ),
          ),
        );
      case MedicineScanUnclear(:final message):
        setState(() => _statusMessage = message);
        _announce(message, HapticEvent.framingWarning);
      case MedicineOcrUnavailable():
        const message =
            'The on-device OCR engine is not installed yet. Always verify '
            'critical prescriptions and dosages with a pharmacist or doctor.';
        setState(() => _statusMessage = message);
        _announce(message, HapticEvent.systemReady);
    }
  }

  void _announce(String message, HapticEvent haptic) {
    ref.read(accessibilityProvider.notifier).recordAnnouncement(message);
    unawaited(ref.read(hapticServiceProvider).trigger(haptic));
    if (!ref.read(accessibilityProvider).discreetHapticOnly) {
      unawaited(ref.read(semanticsAnnouncerProvider).announce(context, message));
    }
  }

  Future<void> _recordMedicineScan(
    ParsedMedicine medicine,
    DateTime now,
  ) async {
    try {
      await ref
          .read(historyRepositoryProvider)
          .recordScan(
            mode: ScanMode.medicineLabel,
            parsedSummary: '${medicine.drugName} · ${medicine.dosageLabel}',
            rawText: medicine.rawText,
            confidence: medicine.meanConfidence,
            createdAt: now,
          );
    } on Object {
      // Never block reading a medicine label if local storage is unavailable.
    }
  }

  Future<void> _saveMedicine(ParsedMedicine medicine, DateTime now) async {
    try {
      await ref
          .read(historyRepositoryProvider)
          .saveMedicine(
            drugName: medicine.drugName,
            dosage: medicine.dosage,
            expiryDate: medicine.expiryDateRaw,
            notes: medicine.rawText,
            updatedAt: now,
          );
    } on Object {
      // Handled gracefully if storage is unavailable.
    }
  }

  @override
  Widget build(BuildContext context) {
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
                  'MEDICINE · ថ្នាំ',
                  style: textTheme.labelLarge?.copyWith(
                    color: AppColors.medicine,
                    letterSpacing: 1.2,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 10),
                Semantics(
                  header: true,
                  child: Text(
                    'Read medicine and product labels',
                    style: textTheme.headlineMedium?.copyWith(
                      color: AppColors.text,
                      height: 1.35,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Point the camera at a medicine bottle or box and tap Scan Label.',
                  style: textTheme.bodyLarge?.copyWith(
                    color: AppColors.secondaryText,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 20),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.border, width: 2),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(
                            Icons.medication_outlined,
                            color: AppColors.medicine,
                            size: 32,
                          ),
                          SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'Hold steady · សូមកាន់ឱ្យនឹង',
                              style: TextStyle(
                                color: AppColors.focus,
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                                height: 1.4,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Output is prioritized for safety: Drug Name, Dosage, '
                        'Expiry Date, then full label text. Blurry scans below '
                        '70% confidence are rejected rather than guessed.',
                        style: textTheme.bodyMedium?.copyWith(
                          color: AppColors.secondaryText,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  height: 72,
                  child: FilledButton.icon(
                    onPressed: _scanning ? null : _scanLabel,
                    icon: _scanning
                        ? const SizedBox.square(
                            dimension: 22,
                            child: CircularProgressIndicator(strokeWidth: 2.5),
                          )
                        : const Icon(Icons.document_scanner_outlined, size: 26),
                    label: Text(
                      _scanning ? 'Scanning…' : 'Scan Label · ស្កេនស្លាក',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Semantics(
                  liveRegion: true,
                  child: Text(
                    _statusMessage ??
                        'Assistive reading tool only. Always verify critical '
                            'prescriptions and dosages with a pharmacist or doctor.',
                    style: textTheme.bodyMedium?.copyWith(
                      color: _statusMessage == null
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
}
