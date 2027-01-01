import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/accessibility/accessibility_state.dart';
import '../../../../core/accessibility/haptic_service.dart';
import '../../../../core/accessibility/semantics_announcer.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/parsed_medicine.dart';

/// Full-screen high-contrast result sheet ordered strictly by safety priority:
/// 1. Drug Name (28sp Bold) + Dosage Pill (#FFD60A)
/// 2. High-visibility Expiry Callout (#FF453A alert if expired or <= 30 days)
/// 3. Three 64dp audio/save controls (Read Aloud, Slower 0.85x, Save)
/// 4. Scrollable full OCR text container (22sp, 1.65 line height)
/// 5. Mandatory pharmacist verification disclaimer footer
class ScannedMedicineResultSheet extends ConsumerStatefulWidget {
  const ScannedMedicineResultSheet({
    required this.medicine,
    this.now,
    this.onSaveMedicine,
    super.key,
  });

  final ParsedMedicine medicine;
  final DateTime? now;
  final ValueChanged<ParsedMedicine>? onSaveMedicine;

  @override
  ConsumerState<ScannedMedicineResultSheet> createState() =>
      _ScannedMedicineResultSheetState();
}

class _ScannedMedicineResultSheetState
    extends ConsumerState<ScannedMedicineResultSheet> {
  bool _slowerSpeed = false;
  bool _saved = false;

  DateTime get _referenceTime => widget.now ?? DateTime.now();

  void _readAloud() {
    final summary = widget.medicine.spokenSummary(_referenceTime);
    ref.read(accessibilityProvider.notifier).recordAnnouncement(summary);
    unawaited(ref.read(hapticServiceProvider).trigger(HapticEvent.systemReady));
    unawaited(ref.read(semanticsAnnouncerProvider).announce(context, summary));
  }

  void _toggleSlowerSpeed() {
    setState(() => _slowerSpeed = !_slowerSpeed);
    final message = _slowerSpeed
        ? 'Playback speed set to slower, 0.85 times.'
        : 'Playback speed set to normal.';
    ref.read(accessibilityProvider.notifier).recordAnnouncement(message);
    unawaited(ref.read(hapticServiceProvider).trigger(HapticEvent.systemReady));
    unawaited(ref.read(semanticsAnnouncerProvider).announce(context, message));
  }

  void _saveMedicine() {
    widget.onSaveMedicine?.call(widget.medicine);
    setState(() => _saved = true);
    final message = widget.onSaveMedicine != null
        ? 'Saved ${widget.medicine.drugName} to local medicine list.'
        : 'Local medicine storage will be connected in the next milestone.';
    ref.read(accessibilityProvider.notifier).recordAnnouncement(message);
    unawaited(
      ref.read(hapticServiceProvider).trigger(HapticEvent.scanSucceeded),
    );
    unawaited(ref.read(semanticsAnnouncerProvider).announce(context, message));
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final medicine = widget.medicine;
    final expiryAlert = medicine.expiryAlertLevel(_referenceTime);
    final isWarning =
        expiryAlert == ExpiryAlertLevel.expired ||
        expiryAlert == ExpiryAlertLevel.expiringSoon;

    return SafeArea(
      child: Container(
        color: AppColors.background,
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(
                      'SCANNED LABEL · ស្លាកថ្នាំ',
                      style: textTheme.labelLarge?.copyWith(
                        color: AppColors.medicine,
                        letterSpacing: 1.2,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  tooltip: 'Close result',
                  constraints: const BoxConstraints(
                    minWidth: 64,
                    minHeight: 64,
                  ),
                  icon: const Icon(Icons.close, color: AppColors.text),
                ),
              ],
            ),
            const SizedBox(height: 8),
            // (1) Drug Name + Dosage Pill
            Semantics(
              header: true,
              child: Text(
                medicine.drugName,
                style: textTheme.headlineMedium?.copyWith(
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                  color: AppColors.text,
                  height: 1.5,
                ),
              ),
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.focus,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                medicine.dosageLabel,
                style: const TextStyle(
                  color: AppColors.background,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  height: 1.3,
                ),
              ),
            ),
            const SizedBox(height: 16),
            // (2) High-Visibility Expiry Callout
            _ExpiryCallout(
              expiryLabel: medicine.expiryLabel,
              alertLevel: expiryAlert,
              isWarning: isWarning,
            ),
            const SizedBox(height: 16),
            // (3) Three 64dp Audio & Save Controls
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 64,
                    child: FilledButton.icon(
                      onPressed: _readAloud,
                      icon: const Icon(Icons.volume_up_outlined),
                      label: const Text('Read'),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: SizedBox(
                    height: 64,
                    child: OutlinedButton.icon(
                      onPressed: _toggleSlowerSpeed,
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(
                          color: _slowerSpeed
                              ? AppColors.focus
                              : AppColors.border,
                          width: 2,
                        ),
                      ),
                      icon: const Icon(Icons.speed),
                      label: Text(_slowerSpeed ? '0.85x On' : '0.85x'),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: SizedBox(
                    height: 64,
                    child: OutlinedButton.icon(
                      onPressed: _saved ? null : _saveMedicine,
                      icon: Icon(_saved ? Icons.check : Icons.bookmark_outline),
                      label: Text(_saved ? 'Saved' : 'Save'),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            // (4) Scrollable full OCR text container
            Expanded(
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border, width: 2),
                ),
                child: SingleChildScrollView(
                  child: Text(
                    medicine.rawText,
                    style: textTheme.bodyLarge?.copyWith(
                      fontSize: 22,
                      height: 1.65,
                      color: AppColors.text,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),
            // (5) Pharmacist Verification Disclaimer Footer
            Semantics(
              container: true,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border, width: 1.5),
                ),
                child: Text(
                  'Assistive reading tool only. Always verify critical '
                  'prescriptions and dosages with a pharmacist, doctor, or '
                  'trusted person.',
                  style: textTheme.bodyMedium?.copyWith(
                    fontSize: 16,
                    color: AppColors.secondaryText,
                    height: 1.5,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ExpiryCallout extends StatelessWidget {
  const _ExpiryCallout({
    required this.expiryLabel,
    required this.alertLevel,
    required this.isWarning,
  });

  final String expiryLabel;
  final ExpiryAlertLevel alertLevel;
  final bool isWarning;

  @override
  Widget build(BuildContext context) {
    final badgeText = switch (alertLevel) {
      ExpiryAlertLevel.expired => 'EXPIRED',
      ExpiryAlertLevel.expiringSoon => 'EXPIRING SOON (≤ 30 DAYS)',
      ExpiryAlertLevel.safe => 'EXPIRY',
      ExpiryAlertLevel.unknown => 'EXPIRY UNKNOWN',
    };
    final accent = isWarning ? AppColors.warning : AppColors.medicine;

    return Semantics(
      container: true,
      label: '$badgeText. $expiryLabel',
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isWarning
              ? AppColors.warning.withValues(alpha: 0.16)
              : AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: accent, width: 2),
        ),
        child: Row(
          children: [
            Icon(
              isWarning
                  ? Icons.warning_amber_rounded
                  : Icons.event_available_outlined,
              color: accent,
              size: 30,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    badgeText,
                    style: TextStyle(
                      color: accent,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.8,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    expiryLabel,
                    style: const TextStyle(
                      color: AppColors.text,
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
