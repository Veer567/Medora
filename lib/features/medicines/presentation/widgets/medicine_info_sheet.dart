import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/medirem_theme_tokens.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/status_tag.dart';
import '../../data/indian_medicine_catalog.dart';

/// Opens the offline Indian medicine info sheet (Phase 8).
Future<void> showMedicineInfoSheet(
  BuildContext context, {
  String initialQuery = '',
}) {
  return showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (BuildContext ctx) =>
        MedicineInfoSheet(initialQuery: initialQuery),
  );
}

class MedicineInfoSheet extends ConsumerStatefulWidget {
  const MedicineInfoSheet({super.key, this.initialQuery = ''});

  final String initialQuery;

  @override
  ConsumerState<MedicineInfoSheet> createState() => _MedicineInfoSheetState();
}

class _MedicineInfoSheetState extends ConsumerState<MedicineInfoSheet> {
  late final TextEditingController _queryCtrl;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _query = widget.initialQuery;
    _queryCtrl = TextEditingController(text: widget.initialQuery);
  }

  @override
  void dispose() {
    _queryCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final catalogAsync = ref.watch(indianMedicineListProvider);
    final double maxHeight = MediaQuery.sizeOf(context).height * 0.85;

    return SafeArea(
      top: false,
      child: Material(
        color: Colors.transparent,
        child: Container(
          constraints: BoxConstraints(maxHeight: maxHeight, maxWidth: 560),
          decoration: BoxDecoration(
            color: tokens.bg,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(tokens.radiusCard + 4),
            ),
            border: Border.all(color: tokens.line, width: tokens.borderWidth),
          ),
          padding: EdgeInsets.fromLTRB(
            20,
            18,
            20,
            16 + MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(
                'Medicine info guide',
                style: AppTypography.serifHeader(tokens),
              ),
              const SizedBox(height: 4),
              Text(
                'Offline plain-language summaries for common Indian brands. ${IndianMedicineEntry.informationalTag}.',
                style: AppTypography.small(tokens),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _queryCtrl,
                maxLength: 60,
                style: AppTypography.body(tokens),
                decoration: InputDecoration(
                  hintText: 'Search brand or generic, e.g. Dolo 650',
                  counterText: '',
                  filled: true,
                  fillColor: tokens.card,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(
                      tokens.radiusCompartment,
                    ),
                  ),
                ),
                onChanged: (String v) => setState(() => _query = v),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: catalogAsync.when(
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (_, _) => Center(
                    child: Text(
                      'Could not load offline medicine guide.',
                      style: AppTypography.body(tokens),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  data: (List<IndianMedicineEntry> all) {
                    final List<IndianMedicineEntry> matches =
                        IndianMedicineCatalog.searchEntries(
                          all,
                          _query,
                          limit: 40,
                        );
                    if (matches.isEmpty) {
                      return _emptyState(tokens);
                    }
                    return ListView.separated(
                      itemCount: matches.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 8),
                      itemBuilder: (BuildContext ctx, int index) {
                        final IndianMedicineEntry entry = matches[index];
                        return Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: tokens.card,
                            borderRadius: BorderRadius.circular(
                              tokens.radiusCard,
                            ),
                            border: Border.all(
                              color: tokens.line,
                              width: tokens.borderWidth,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Wrap(
                                spacing: 8,
                                runSpacing: 6,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: <Widget>[
                                  Text(
                                    entry.brand,
                                    style: AppTypography.bodyBold(tokens),
                                  ),
                                  const StatusTag(
                                    IndianMedicineEntry.informationalTag,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Generic: ${entry.genericName}',
                                style: AppTypography.smallBold(tokens),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                entry.summary,
                                style: AppTypography.small(tokens),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                entry.notice,
                                style: AppTypography.small(
                                  tokens,
                                ).copyWith(color: tokens.mute),
                              ),
                            ],
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
              const SizedBox(height: 12),
              AppButton(
                text: 'Close',
                variant: AppButtonVariant.soft,
                isFullWidth: true,
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _emptyState(MediRemThemeTokens tokens) {
    return Center(
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: tokens.card,
          borderRadius: BorderRadius.circular(tokens.radiusCard),
          border: Border.all(color: tokens.line, width: tokens.borderWidth),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              'No match in the offline medicine guide',
              style: AppTypography.bodyBold(tokens),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            Text(
              'MediRem keeps medicine lookups 100% offline on this phone, so uncommon brands may not appear. Check your label or ask your pharmacist or doctor.',
              style: AppTypography.small(tokens),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            AppButton(
              text: 'Clear search',
              variant: AppButtonVariant.soft,
              onPressed: () {
                _queryCtrl.clear();
                setState(() => _query = '');
              },
            ),
          ],
        ),
      ),
    );
  }
}
