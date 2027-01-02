import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/accessibility/accessibility_state.dart';
import '../../../core/accessibility/haptic_service.dart';
import '../../../core/accessibility/semantics_announcer.dart';
import '../../../core/localization/app_strings.dart';
import '../../../core/localization/language_controller.dart';
import '../../../core/theme/app_theme.dart';
import '../domain/entities/offline_pack.dart';
import '../domain/entities/saved_medicine.dart';
import '../domain/entities/scan_record.dart';
import '../history_dependencies.dart';

enum _HistoryTab { scans, medicines, packs }

class HistoryPage extends ConsumerStatefulWidget {
  const HistoryPage({super.key});

  @override
  ConsumerState<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends ConsumerState<HistoryPage> {
  _HistoryTab _tab = _HistoryTab.scans;

  void _announce(String message) {
    ref.read(accessibilityProvider.notifier).recordAnnouncement(message);
    unawaited(ref.read(hapticServiceProvider).trigger(HapticEvent.systemReady));
    if (!ref.read(accessibilityProvider).discreetHapticOnly) {
      unawaited(
        ref.read(semanticsAnnouncerProvider).announce(context, message),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final strings = ref.watch(appStringsProvider);
    final scansAsync = ref.watch(recentScansProvider);
    final medicinesAsync = ref.watch(savedMedicinesProvider);
    final packsAsync = ref.watch(offlinePacksProvider);

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              strings.historyEyebrow,
              style: textTheme.labelLarge?.copyWith(
                color: AppColors.focus,
                letterSpacing: strings.letterSpacing(1.2),
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Semantics(
              header: true,
              child: Text(
                strings.historyTitle,
                style: textTheme.headlineMedium?.copyWith(
                  color: AppColors.text,
                  height: 1.35,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                _tabButton(
                  tab: _HistoryTab.scans,
                  label: strings.scansTab,
                  count: scansAsync.valueOrNull?.length,
                ),
                const SizedBox(width: 8),
                _tabButton(
                  tab: _HistoryTab.medicines,
                  label: strings.medicinesTab,
                  count: medicinesAsync.valueOrNull?.length,
                ),
                const SizedBox(width: 8),
                _tabButton(
                  tab: _HistoryTab.packs,
                  label: strings.packsTab,
                  count: packsAsync.valueOrNull?.length,
                ),
              ],
            ),
            const SizedBox(height: 16),
            Expanded(
              child: switch (_tab) {
                _HistoryTab.scans => _buildScansList(scansAsync, strings),
                _HistoryTab.medicines => _buildMedicinesList(
                  medicinesAsync,
                  strings,
                ),
                _HistoryTab.packs => _buildPacksList(packsAsync, strings),
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _tabButton({
    required _HistoryTab tab,
    required String label,
    required int? count,
  }) {
    final selected = _tab == tab;
    final display = count == null ? label : '$label ($count)';
    return Expanded(
      child: SizedBox(
        height: 56,
        child: OutlinedButton(
          onPressed: () => setState(() => _tab = tab),
          style: OutlinedButton.styleFrom(
            backgroundColor: selected ? AppColors.focus : AppColors.surface,
            foregroundColor: selected ? AppColors.background : AppColors.text,
            side: BorderSide(
              color: selected ? AppColors.focus : AppColors.border,
              width: 2,
            ),
            padding: const EdgeInsets.symmetric(horizontal: 8),
          ),
          child: Text(
            display,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
          ),
        ),
      ),
    );
  }

  Widget _buildScansList(
    AsyncValue<List<ScanRecord>> asyncScans,
    AppStrings strings,
  ) {
    return asyncScans.when(
      loading: () => _loadingCard(strings.loadingScans, strings),
      error: (_, _) => _emptyCard(
        icon: Icons.storage_outlined,
        title: strings.storageUnavailable,
        details: strings.scansUnavailable,
      ),
      data: (scans) {
        if (scans.isEmpty) {
          return _emptyCard(
            icon: Icons.history_outlined,
            title: strings.noScans,
            details: strings.noScansDetails,
          );
        }
        return Column(
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: () async {
                  await ref.read(historyRepositoryProvider).clearScans();
                  _announce(strings.historyCleared);
                },
                icon: const Icon(Icons.delete_sweep_outlined),
                label: Text(strings.clearAll),
              ),
            ),
            Expanded(
              child: ListView.separated(
                itemCount: scans.length,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final scan = scans[index];
                  final isCurrency = scan.mode == ScanMode.currency;
                  final accent = isCurrency
                      ? AppColors.currency
                      : AppColors.medicine;
                  final summary = strings.storedText(scan.parsedSummary);
                  final confidencePct = (scan.confidence * 100).round();

                  return Card(
                    child: InkWell(
                      borderRadius: BorderRadius.circular(20),
                      onTap: () => _announce(
                        '${isCurrency ? strings.currencyScan(summary) : strings.medicineScan(summary)} '
                        '${strings.confidenceSpoken(confidencePct)}',
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            Icon(
                              isCurrency
                                  ? Icons.currency_exchange
                                  : Icons.medication_outlined,
                              color: accent,
                              size: 30,
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    summary,
                                    style: const TextStyle(
                                      color: AppColors.text,
                                      fontSize: 20,
                                      fontWeight: FontWeight.w700,
                                      height: 1.4,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${isCurrency ? strings.currency : strings.medicine} · ${strings.confidenceShown(confidencePct)}',
                                    style: const TextStyle(
                                      color: AppColors.secondaryText,
                                      fontSize: 15,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              onPressed: () => ref
                                  .read(historyRepositoryProvider)
                                  .deleteScan(scan.id),
                              tooltip: strings.deleteScan,
                              constraints: const BoxConstraints(
                                minWidth: 56,
                                minHeight: 56,
                              ),
                              icon: const Icon(
                                Icons.delete_outline,
                                color: AppColors.secondaryText,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildMedicinesList(
    AsyncValue<List<SavedMedicine>> asyncMedicines,
    AppStrings strings,
  ) {
    return asyncMedicines.when(
      loading: () => _loadingCard(strings.loadingMedicines, strings),
      error: (_, _) => _emptyCard(
        icon: Icons.storage_outlined,
        title: strings.storageUnavailable,
        details: strings.medicinesUnavailable,
      ),
      data: (medicines) {
        if (medicines.isEmpty) {
          return _emptyCard(
            icon: Icons.medication_outlined,
            title: strings.noMedicines,
            details: strings.noMedicinesDetails,
          );
        }
        return ListView.separated(
          itemCount: medicines.length,
          separatorBuilder: (_, _) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final med = medicines[index];
            final name = strings.storedText(med.drugName);
            final dosage = med.dosage ?? strings.dosageNotDetected;
            final expiry = med.expiryDate ?? strings.expiryNotDetected;
            final stop = strings.fullStop;
            return Card(
              child: InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: () => _announce('$name$stop $dosage$stop $expiry$stop'),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.medication,
                        color: AppColors.medicine,
                        size: 30,
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              name,
                              style: const TextStyle(
                                color: AppColors.text,
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                                height: 1.4,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '$dosage · $expiry',
                              style: const TextStyle(
                                color: AppColors.secondaryText,
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => ref
                            .read(historyRepositoryProvider)
                            .deleteSavedMedicine(med.id),
                        tooltip: strings.deleteMedicine,
                        constraints: const BoxConstraints(
                          minWidth: 56,
                          minHeight: 56,
                        ),
                        icon: const Icon(
                          Icons.delete_outline,
                          color: AppColors.secondaryText,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildPacksList(
    AsyncValue<List<OfflinePack>> asyncPacks,
    AppStrings strings,
  ) {
    return asyncPacks.when(
      loading: () => _loadingCard(strings.loadingPacks, strings),
      error: (_, _) => _emptyCard(
        icon: Icons.storage_outlined,
        title: strings.storageUnavailable,
        details: strings.packsUnavailable,
      ),
      data: (packs) {
        if (packs.isEmpty) {
          return _emptyCard(
            icon: Icons.download_for_offline_outlined,
            title: strings.noPacks,
            details: strings.noPacksDetails,
          );
        }
        return ListView.separated(
          itemCount: packs.length,
          separatorBuilder: (_, _) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final pack = packs[index];
            return Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    const Icon(
                      Icons.verified_outlined,
                      color: AppColors.focus,
                      size: 30,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            pack.packId,
                            style: const TextStyle(
                              color: AppColors.text,
                              fontSize: 19,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'v${pack.version} · ${pack.formattedSize}',
                            style: const TextStyle(
                              color: AppColors.secondaryText,
                              fontSize: 15,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => ref
                          .read(historyRepositoryProvider)
                          .removeOfflinePack(pack.packId),
                      tooltip: strings.removePack,
                      constraints: const BoxConstraints(
                        minWidth: 56,
                        minHeight: 56,
                      ),
                      icon: const Icon(
                        Icons.delete_outline,
                        color: AppColors.secondaryText,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _loadingCard(String label, AppStrings strings) {
    return _emptyCard(
      icon: Icons.hourglass_top_outlined,
      title: label,
      details: strings.readingStorage,
    );
  }

  Widget _emptyCard({
    required IconData icon,
    required String title,
    required String details,
  }) {
    return Align(
      alignment: Alignment.topCenter,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, size: 36, color: AppColors.focus),
              const SizedBox(height: 16),
              Text(
                title,
                style: const TextStyle(
                  color: AppColors.text,
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                details,
                style: const TextStyle(
                  color: AppColors.secondaryText,
                  fontSize: 17,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
