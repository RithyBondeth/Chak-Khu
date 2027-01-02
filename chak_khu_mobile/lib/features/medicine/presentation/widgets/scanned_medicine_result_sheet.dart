import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/accessibility/accessibility_state.dart';
import '../../../../core/accessibility/haptic_service.dart';
import '../../../../core/accessibility/semantics_announcer.dart';
import '../../../../core/localization/app_strings.dart';
import '../../../../core/localization/language_controller.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/parsed_medicine.dart';
import '../medicine_text.dart';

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

  AppStrings get _strings => ref.read(appStringsProvider);

  DateTime get _referenceTime => widget.now ?? DateTime.now();

  void _readAloud() {
    final summary = _strings.spokenMedicine(widget.medicine, _referenceTime);
    ref.read(accessibilityProvider.notifier).recordAnnouncement(summary);
    unawaited(ref.read(hapticServiceProvider).trigger(HapticEvent.systemReady));
    unawaited(ref.read(semanticsAnnouncerProvider).announce(context, summary));
  }

  void _toggleSlowerSpeed() {
    setState(() => _slowerSpeed = !_slowerSpeed);
    final message = _slowerSpeed ? _strings.speedSlower : _strings.speedNormal;
    ref.read(accessibilityProvider.notifier).recordAnnouncement(message);
    unawaited(ref.read(hapticServiceProvider).trigger(HapticEvent.systemReady));
    unawaited(ref.read(semanticsAnnouncerProvider).announce(context, message));
  }

  void _saveMedicine() {
    widget.onSaveMedicine?.call(widget.medicine);
    setState(() => _saved = true);
    final message = widget.onSaveMedicine != null
        ? _strings.medicineSaved(_strings.drugName(widget.medicine))
        : _strings.medicineStorageMissing;
    ref.read(accessibilityProvider.notifier).recordAnnouncement(message);
    unawaited(
      ref.read(hapticServiceProvider).trigger(HapticEvent.scanSucceeded),
    );
    unawaited(ref.read(semanticsAnnouncerProvider).announce(context, message));
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final strings = ref.watch(appStringsProvider);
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
                      strings.scannedLabel,
                      style: textTheme.labelLarge?.copyWith(
                        color: AppColors.medicine,
                        letterSpacing: strings.letterSpacing(1.2),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  tooltip: strings.closeResult,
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
                strings.drugName(medicine),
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
                strings.dosage(medicine),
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
              expiryLabel: strings.expiry(medicine),
              badgeText: strings.expiryBadgeFor(expiryAlert),
              letterSpacing: strings.letterSpacing(0.8),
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
                      style: FilledButton.styleFrom(padding: _buttonPadding),
                      icon: const Icon(Icons.volume_up_outlined),
                      label: _ButtonText(strings.read),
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
                        padding: _buttonPadding,
                        side: BorderSide(
                          color: _slowerSpeed
                              ? AppColors.focus
                              : AppColors.border,
                          width: 2,
                        ),
                      ),
                      icon: const Icon(Icons.speed),
                      label: _ButtonText(
                        _slowerSpeed ? strings.slowerOn : '0.85x',
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: SizedBox(
                    height: 64,
                    child: OutlinedButton.icon(
                      onPressed: _saved ? null : _saveMedicine,
                      style: OutlinedButton.styleFrom(padding: _buttonPadding),
                      icon: Icon(_saved ? Icons.check : Icons.bookmark_outline),
                      label: _ButtonText(_saved ? strings.saved : strings.save),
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
                  strings.resultDisclaimer,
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

const _buttonPadding = EdgeInsets.symmetric(horizontal: 10);

/// Keeps a label on one line in the narrow three-button row.
class _ButtonText extends StatelessWidget {
  const _ButtonText(this.text);

  final String text;

  @override
  Widget build(BuildContext context) =>
      FittedBox(fit: BoxFit.scaleDown, child: Text(text, maxLines: 1));
}

class _ExpiryCallout extends StatelessWidget {
  const _ExpiryCallout({
    required this.expiryLabel,
    required this.badgeText,
    required this.letterSpacing,
    required this.isWarning,
  });

  final String expiryLabel;
  final String badgeText;
  final double letterSpacing;
  final bool isWarning;

  @override
  Widget build(BuildContext context) {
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
                      letterSpacing: letterSpacing,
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
