import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/color_hex.dart';
import '../../../../core/theme/medirem_theme_tokens.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_icons.dart';
import '../../../../core/widgets/pill_view.dart';
import '../../../../core/widgets/status_tag.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../medicines/data/indian_medicine_catalog.dart';
import '../../../pharmacies/presentation/widgets/nearby_pharmacies_l10n.dart';
import '../../data/prescription_parser.dart';

class ViewfinderBrackets extends StatelessWidget {
  const ViewfinderBrackets({super.key, required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(painter: _BracketPainter(color: color));
  }
}

class _BracketPainter extends CustomPainter {
  _BracketPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = color
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    const double pad = 16;
    const double arm = 22;

    canvas.drawPath(
      Path()
        ..moveTo(pad, pad + arm)
        ..lineTo(pad, pad)
        ..lineTo(pad + arm, pad),
      paint,
    );
    canvas.drawPath(
      Path()
        ..moveTo(size.width - pad - arm, pad)
        ..lineTo(size.width - pad, pad)
        ..lineTo(size.width - pad, pad + arm),
      paint,
    );
    canvas.drawPath(
      Path()
        ..moveTo(pad, size.height - pad - arm)
        ..lineTo(pad, size.height - pad)
        ..lineTo(pad + arm, size.height - pad),
      paint,
    );
    canvas.drawPath(
      Path()
        ..moveTo(size.width - pad - arm, size.height - pad)
        ..lineTo(size.width - pad, size.height - pad)
        ..lineTo(size.width - pad, size.height - pad - arm),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant _BracketPainter oldDelegate) =>
      oldDelegate.color != color;
}

class ScanDuplicateWarningCard extends StatelessWidget {
  const ScanDuplicateWarningCard({super.key, required this.warnings});

  final List<DuplicateIngredientWarning> warnings;

  @override
  Widget build(BuildContext context) {
    final MediRemThemeTokens tokens = context.tokens;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Color.alphaBlend(
          tokens.soon.withValues(alpha: 0.12),
          tokens.card,
        ),
        borderRadius: BorderRadius.circular(tokens.radiusCard),
        border: Border.all(color: tokens.soon, width: tokens.borderWidth),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: AppIcon(AppIconType.alert, size: 18, color: tokens.soon),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text('Heads up', style: AppTypography.bodyBold(tokens)),
                const SizedBox(height: 4),
                for (final DuplicateIngredientWarning w
                    in warnings) ...<Widget>[
                  Text(w.message, style: AppTypography.small(tokens)),
                  const SizedBox(height: 2),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ScanCandidateCard extends StatelessWidget {
  const ScanCandidateCard({
    super.key,
    required this.candidate,
    required this.catalog,
    required this.formatHm,
    required this.expanded,
    required this.slotChoices,
    required this.onSelectCandidateName,
    required this.onTypeName,
    required this.onToggleChecked,
    required this.onToggleExpand,
    required this.onChanged,
  });

  final ScannedMedicineCandidate candidate;
  final List<IndianMedicineEntry> catalog;
  final String Function(String hm) formatHm;
  final bool expanded;
  final List<({String hm, String label})> slotChoices;
  final ValueChanged<int> onSelectCandidateName;
  final VoidCallback onTypeName;
  final VoidCallback onToggleChecked;
  final VoidCallback onToggleExpand;
  final ValueChanged<ScannedMedicineCandidate> onChanged;

  Widget _statusBadge(MediRemThemeTokens tokens, AppLocalizations l10n) {
    final String label;
    final StatusTagVariant variant;
    final AppIconType? iconType;
    final Color? iconColor;

    switch (candidate.status) {
      case ScanLineStatus.looksRight:
        label = l10n.scanStatusLooksRight;
        variant = StatusTagVariant.ok;
        iconType = AppIconType.check;
        iconColor = tokens.ok;
        break;
      case ScanLineStatus.checkThis:
        label = l10n.scanStatusCheckThis;
        variant = StatusTagVariant.warn;
        iconType = AppIconType.alert;
        iconColor = const Color(0xFF1A1A18);
        break;
      case ScanLineStatus.couldntRead:
        label = '? ${l10n.scanStatusCouldntRead}';
        variant = StatusTagVariant.alert;
        iconType = null;
        iconColor = null;
        break;
      case ScanLineStatus.typedByYou:
        label = l10n.scanStatusTypedByYou;
        variant = StatusTagVariant.standard;
        iconType = AppIconType.check;
        iconColor = tokens.ink;
        break;
    }

    if (iconType == null) {
      return StatusTag(label, variant: variant);
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        AppIcon(iconType, size: 14, color: iconColor),
        const SizedBox(width: 4),
        StatusTag(label, variant: variant),
      ],
    );
  }

  String _titleForDisplay() {
    if (candidate.name.trim().isEmpty) return '';
    String titleText = candidate.name;
    if (candidate.strength.isNotEmpty) {
      final String normName = candidate.name.toLowerCase().trim();
      final String normStrength = candidate.strength.toLowerCase().trim();
      final String numOnly = normStrength.split(' ').first;
      if (numOnly.isNotEmpty && normName.endsWith(numOnly)) {
        final String unitOnly = candidate.strength
            .trim()
            .substring(numOnly.length)
            .trim();
        titleText = unitOnly.isEmpty
            ? candidate.name
            : '${candidate.name} $unitOnly';
      } else if (!normName.contains(normStrength.replaceAll(' ', ''))) {
        titleText = '${candidate.name} ${candidate.strength}';
      }
    }
    return titleText;
  }

  @override
  Widget build(BuildContext context) {
    final MediRemThemeTokens tokens = context.tokens;
    final AppLocalizations l10n = pharmacyL10n(context);
    final bool hasReadableCandidate =
        candidate.candidateNames.isNotEmpty &&
        candidate.selectedCandidateIndex >= 0;
    final String schedule = candidate.scheduleSummary(formatHm);
    final String subtitle = candidate.instructions.isNotEmpty
        ? '$schedule · ${candidate.instructions}'
        : schedule;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: tokens.bg,
        borderRadius: BorderRadius.circular(tokens.radiusCard),
        border: Border.all(
          color: candidate.selected ? tokens.ink : tokens.line,
          width: candidate.selected
              ? tokens.selectedBorderWidth
              : tokens.borderWidth,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          // Cropped image snippet (or raw line excerpt when scanned from text).
          if (candidate.snippetPngBytes != null &&
              candidate.snippetPngBytes!.isNotEmpty)
            ClipRRect(
              borderRadius: BorderRadius.circular(tokens.radiusCompartment),
              child: Container(
                constraints: const BoxConstraints(maxHeight: 68),
                decoration: BoxDecoration(
                  color: tokens.card,
                  border: Border.all(color: tokens.line, width: 1),
                  borderRadius: BorderRadius.circular(tokens.radiusCompartment),
                ),
                padding: const EdgeInsets.all(4),
                child: Image.memory(
                  candidate.snippetPngBytes!,
                  fit: BoxFit.contain,
                  gaplessPlayback: true,
                  semanticLabel: candidate.rawLine,
                ),
              ),
            )
          else if (candidate.rawLine.trim().isNotEmpty &&
              candidate.status != ScanLineStatus.typedByYou)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: tokens.card,
                borderRadius: BorderRadius.circular(tokens.radiusCompartment),
                border: Border.all(color: tokens.line, width: 1),
              ),
              child: Text(
                candidate.rawLine,
                style: AppTypography.small(
                  tokens,
                ).copyWith(fontStyle: FontStyle.italic, color: tokens.mute),
              ),
            ),

          const SizedBox(height: 10),
          Row(
            children: <Widget>[
              _statusBadge(tokens, l10n),
              const Spacer(),
              if (hasReadableCandidate)
                Semantics(
                  button: true,
                  label: expanded
                      ? 'Done editing ${candidate.name}'
                      : 'Edit ${candidate.name}',
                  child: TextButton(
                    style: TextButton.styleFrom(
                      minimumSize: const Size(44, 44),
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      foregroundColor: tokens.ink,
                    ),
                    onPressed: onToggleExpand,
                    child: Text(
                      expanded ? 'Done' : 'Edit',
                      style: AppTypography.smallBold(tokens),
                    ),
                  ),
                ),
            ],
          ),

          if (candidate.candidateNames.isNotEmpty) ...<Widget>[
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                for (int j = 0; j < candidate.candidateNames.length; j++)
                  _CandidateChip(
                    label: candidate.candidateNames[j],
                    selected: candidate.selectedCandidateIndex == j,
                    onTap: () => onSelectCandidateName(j),
                  ),
              ],
            ),
          ] else ...<Widget>[
            const SizedBox(height: 8),
            AppButton(
              text: l10n.scanTypeTheName,
              variant: AppButtonVariant.soft,
              onPressed: onTypeName,
            ),
          ],

          if (hasReadableCandidate) ...<Widget>[
            const SizedBox(height: 10),
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                PillView.swatch(
                  color: colorFromHex(candidate.colorHex),
                  shape: candidate.shape,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        _titleForDisplay(),
                        style: AppTypography.bodyBold(tokens),
                      ),
                      const SizedBox(height: 2),
                      Text(subtitle, style: AppTypography.small(tokens)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Semantics(
              toggled: candidate.selected,
              button: true,
              label: '${l10n.scanICheckedThis}: ${candidate.name}',
              child: InkWell(
                onTap: onToggleChecked,
                borderRadius: BorderRadius.circular(tokens.radiusButton),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 46),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: candidate.selected ? tokens.ink : tokens.card,
                      borderRadius: BorderRadius.circular(tokens.radiusButton),
                      border: Border.all(
                        color: candidate.selected ? tokens.ink : tokens.line,
                        width: tokens.borderWidth,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        AppIcon(
                          AppIconType.check,
                          size: 16,
                          color: candidate.selected ? tokens.on : tokens.mute,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          l10n.scanICheckedThis,
                          style: AppTypography.smallBold(tokens).copyWith(
                            color: candidate.selected ? tokens.on : tokens.ink,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],

          if (expanded && hasReadableCandidate) ...<Widget>[
            const SizedBox(height: 12),
            Divider(color: tokens.line, height: 1),
            const SizedBox(height: 12),
            Row(
              children: <Widget>[
                Expanded(
                  flex: 2,
                  child: TextFormField(
                    key: ValueKey<String>(
                      'name_${candidate.id}_${candidate.selectedCandidateIndex}',
                    ),
                    initialValue: candidate.name,
                    maxLength: PrescriptionParser.maxTypedNameLength,
                    decoration: InputDecoration(
                      labelText: 'Medicine name',
                      counterText: '',
                      filled: true,
                      fillColor: tokens.card,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(
                          tokens.radiusCompartment,
                        ),
                      ),
                    ),
                    style: AppTypography.body(tokens),
                    onChanged: (String v) => onChanged(
                      candidate.copyWith(
                        name: PrescriptionParser.sanitizeTypedMedicineName(v),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextFormField(
                    initialValue: candidate.strength,
                    decoration: InputDecoration(
                      labelText: 'Strength',
                      filled: true,
                      fillColor: tokens.card,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(
                          tokens.radiusCompartment,
                        ),
                      ),
                    ),
                    style: AppTypography.body(tokens),
                    onChanged: (String v) =>
                        onChanged(candidate.copyWith(strength: v)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text('Times of day', style: AppTypography.smallBold(tokens)),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                for (final ({String hm, String label}) slot in slotChoices)
                  ScanChoiceChip(
                    label: slot.label,
                    selected:
                        !candidate.isAsNeeded &&
                        candidate.timesHm.contains(slot.hm),
                    onTap: () {
                      final List<String> next = List<String>.from(
                        candidate.timesHm,
                      );
                      if (next.contains(slot.hm)) {
                        if (next.length > 1) {
                          next.remove(slot.hm);
                        }
                      } else {
                        next.add(slot.hm);
                        next.sort();
                      }
                      onChanged(
                        candidate.copyWith(isAsNeeded: false, timesHm: next),
                      );
                    },
                  ),
              ],
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: 160,
              child: TextFormField(
                initialValue: candidate.courseDays?.toString() ?? '',
                keyboardType: TextInputType.number,
                inputFormatters: <TextInputFormatter>[
                  FilteringTextInputFormatter.digitsOnly,
                ],
                decoration: InputDecoration(
                  labelText: 'Course days (optional)',
                  filled: true,
                  fillColor: tokens.card,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(
                      tokens.radiusCompartment,
                    ),
                  ),
                ),
                style: AppTypography.body(tokens),
                onChanged: (String v) {
                  final int? days = int.tryParse(v.trim());
                  onChanged(
                    candidate.copyWith(
                      ruleType: days != null && days > 0
                          ? 'courseDays'
                          : 'daily',
                      courseDays: days != null && days > 0 ? days : null,
                      clearCourseDays: days == null || days <= 0,
                    ),
                  );
                },
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _CandidateChip extends StatelessWidget {
  const _CandidateChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final MediRemThemeTokens tokens = context.tokens;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(tokens.radiusButton),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: selected ? tokens.ink : tokens.card,
              borderRadius: BorderRadius.circular(tokens.radiusButton),
              border: Border.all(
                color: selected ? tokens.ink : tokens.line,
                width: selected
                    ? tokens.selectedBorderWidth
                    : tokens.borderWidth,
              ),
            ),
            child: Text(
              label,
              style: AppTypography.smallBold(
                tokens,
              ).copyWith(color: selected ? tokens.on : tokens.ink),
            ),
          ),
        ),
      ),
    );
  }
}

class ScanChoiceChip extends StatelessWidget {
  const ScanChoiceChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final MediRemThemeTokens tokens = context.tokens;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(tokens.radiusButton),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: selected ? tokens.ink : tokens.card,
              borderRadius: BorderRadius.circular(tokens.radiusButton),
              border: Border.all(
                color: selected ? tokens.ink : tokens.line,
                width: tokens.borderWidth,
              ),
            ),
            child: Text(
              label,
              style: AppTypography.smallBold(
                tokens,
              ).copyWith(color: selected ? tokens.on : tokens.ink),
            ),
          ),
        ),
      ),
    );
  }
}
