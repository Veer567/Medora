import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/formatting/time_formatter.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/color_hex.dart';
import '../../../../core/theme/medirem_theme_tokens.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/pill_view.dart';
import '../../../../data/database/app_database.dart';
import '../../../../data/repositories/medicine_lifecycle_service.dart';
import '../../../../data/repositories/medicine_repository.dart';
import '../../../../data/repositories/slot_calculator.dart';
import '../../../today/application/today_providers.dart';
import '../../../today/application/today_view_model.dart';
import '../../data/indian_medicine_catalog.dart';

const List<String> kMedicineUnits = <String>[
  'tablet',
  'capsule',
  'ml',
  'drop',
  'puff',
  'injection',
  'patch',
  'sachet',
];

const List<String> kInstructionPresets = <String>[
  'With food',
  'After food',
  'Before food',
  'Empty stomach',
  'At bedtime',
];

const List<String> kWeekdayLetters = <String>[
  'M',
  'T',
  'W',
  'T',
  'F',
  'S',
  'S',
];

const List<String> kWeekdayShort = <String>[
  'Mon',
  'Tue',
  'Wed',
  'Thu',
  'Fri',
  'Sat',
  'Sun',
];

String hexFromColor(Color color) =>
    '#${(color.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}';

/// Opens the Add / Edit medicine bottom sheet per Spec §3.10.
Future<MedicineSaveResult?> showAddEditMedicineSheet(
  BuildContext context,
  WidgetRef ref, {
  required int personId,
  Medicine? editing,
  Schedule? existingSchedule,
  UserSetting? settings,
}) {
  return showModalBottomSheet<MedicineSaveResult>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (BuildContext ctx) => _AddEditMedicineSheet(
      ref: ref,
      personId: personId,
      editing: editing,
      existingSchedule: existingSchedule,
      settings: settings,
    ),
  );
}

class _AddEditMedicineSheet extends StatefulWidget {
  const _AddEditMedicineSheet({
    required this.ref,
    required this.personId,
    this.editing,
    this.existingSchedule,
    this.settings,
  });

  final WidgetRef ref;
  final int personId;
  final Medicine? editing;
  final Schedule? existingSchedule;
  final UserSetting? settings;

  @override
  State<_AddEditMedicineSheet> createState() => _AddEditMedicineSheetState();
}

class _AddEditMedicineSheetState extends State<_AddEditMedicineSheet> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _strengthCtrl;
  late final TextEditingController _genericCtrl;
  late final TextEditingController _instructionsCtrl;

  late String _colorHex;
  late PillShape _shape;
  late double _doseAmount;
  late String _unit;
  late bool _isAsNeeded;
  late int _minGapHours;
  late int _maxDosesPerDay;
  late bool _keepHomeTime;
  late List<String> _timesHm;
  late String _ruleType;
  late int _weekdaysMask;
  late int _everyN;
  late int _courseDays;
  late int _refillThreshold;
  late double _stockCount;

  String? _validationError;
  Medicine? _duplicateMatch;
  IndianMedicineEntry? _catalogMatch;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final Medicine? m = widget.editing;
    final Schedule? s = widget.existingSchedule;
    final UserSetting? cfg = widget.settings;

    _nameCtrl = TextEditingController(text: m?.name ?? '');
    _strengthCtrl = TextEditingController(text: m?.strength ?? '');
    _genericCtrl = TextEditingController(text: m?.genericName ?? '');
    _instructionsCtrl = TextEditingController(text: m?.instructions ?? '');

    _colorHex = m?.colorHex ?? hexFromColor(AppColors.pillAmber);
    _shape = PillShape.fromString(m?.shape ?? 'capsule');
    _doseAmount = m?.doseAmount ?? 1.0;
    _unit = m?.unit ?? 'tablet';
    _isAsNeeded = m?.isAsNeeded ?? false;
    _minGapHours = m?.minGapHours ?? 0;
    _maxDosesPerDay = m?.maxDosesPerDay ?? 0;
    _keepHomeTime = m?.keepHomeTime ?? false;
    _refillThreshold = m?.refillThresholdDays ?? 0;
    _stockCount = m?.stockCount ?? 30.0;

    List<String> parsedTimes = <String>[cfg?.defaultMorningTime ?? '08:00'];
    if (s != null) {
      try {
        final dynamic decoded = jsonDecode(s.times);
        if (decoded is List && decoded.isNotEmpty) {
          parsedTimes = decoded.map((dynamic e) => e.toString()).toList();
        }
      } catch (_) {}
    }
    _timesHm = parsedTimes;
    _ruleType = s?.ruleType ?? 'daily';
    _weekdaysMask = s?.weekdaysMask ?? 31; // Mon-Fri default when switching
    _everyN = s?.everyN ?? 2;
    _courseDays = s?.courseDays ?? 5;

    _nameCtrl.addListener(_onNameChanged);
    _genericCtrl.addListener(_onNameChanged);
  }

  @override
  void dispose() {
    _nameCtrl.removeListener(_onNameChanged);
    _genericCtrl.removeListener(_onNameChanged);
    _nameCtrl.dispose();
    _strengthCtrl.dispose();
    _genericCtrl.dispose();
    _instructionsCtrl.dispose();
    super.dispose();
  }

  Future<void> _onNameChanged() async {
    final IndianMedicineCatalog catalog = widget.ref.read(
      indianMedicineCatalogProvider,
    );
    final List<IndianMedicineEntry>? cached = catalog.cachedEntries;
    IndianMedicineEntry? info = cached != null
        ? IndianMedicineCatalog.matchFromEntries(
            cached,
            _nameCtrl.text,
            genericFallback: _genericCtrl.text,
          )
        : null;

    final String effectiveGeneric = _genericCtrl.text.trim().isNotEmpty
        ? _genericCtrl.text.trim()
        : (info?.genericName ?? '');
    final Medicine? directMatch = await widget.ref
        .read(medicineRepositoryProvider)
        .findDuplicateActive(
          widget.personId,
          name: _nameCtrl.text,
          genericName: effectiveGeneric,
          excludeId: widget.editing?.id,
        );
    if (mounted) {
      setState(() {
        _catalogMatch = info;
        _duplicateMatch = directMatch;
      });
    }

    if (cached == null) {
      try {
        info = await catalog.lookupBestMatch(
          _nameCtrl.text,
          genericFallback: _genericCtrl.text,
        );
        if (info != null) {
          final Medicine? catalogDup = await widget.ref
              .read(medicineRepositoryProvider)
              .findDuplicateActive(
                widget.personId,
                name: _nameCtrl.text,
                genericName: _genericCtrl.text.trim().isNotEmpty
                    ? _genericCtrl.text.trim()
                    : info.genericName,
                excludeId: widget.editing?.id,
              );
          if (mounted) {
            setState(() {
              _catalogMatch = info;
              _duplicateMatch = directMatch ?? catalogDup;
            });
          }
        }
      } catch (_) {}
    }
  }

  List<String> get _slotDefaults {
    final UserSetting? cfg = widget.settings;
    return <String>[
      cfg?.defaultMorningTime ?? '08:00',
      cfg?.defaultAfternoonTime ?? '13:30',
      cfg?.defaultEveningTime ?? '20:00',
      cfg?.defaultNightTime ?? '21:30',
    ];
  }

  Future<void> _pickTimeAt(int index) async {
    final int initialMins =
        SlotCalculator.parseHmToMinutes(_timesHm[index]) ?? 480;
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: initialMins ~/ 60, minute: initialMins % 60),
    );
    if (picked == null || !mounted) return;
    // Snap to 5-minute steps per Spec §3.10.
    final int snapped =
        ((picked.hour * 60 + picked.minute) / 5).round() * 5 % 1440;
    final String hm =
        '${(snapped ~/ 60).toString().padLeft(2, '0')}:${(snapped % 60).toString().padLeft(2, '0')}';
    setState(() {
      _timesHm[index] = hm;
      _validationError = null;
    });
  }

  Future<void> _save() async {
    if (_saving) return;
    final String name = _nameCtrl.text
        .replaceAll(RegExp('[<>&"\'`]'), '')
        .trim();
    if (name.isEmpty) {
      setState(() => _validationError = 'Enter a medicine name.');
      return;
    }
    if (!_isAsNeeded && _timesHm.isEmpty) {
      setState(() => _validationError = 'Add at least one dose time.');
      return;
    }
    if (!_isAsNeeded && _ruleType == 'weekdays' && _weekdaysMask == 0) {
      setState(() => _validationError = 'Pick at least one weekday.');
      return;
    }

    setState(() {
      _saving = true;
      _validationError = null;
    });

    final DateTime now = widget.ref.read(clockProvider)();
    final String strength = _strengthCtrl.text
        .replaceAll(RegExp('[<>&"\'`]'), '')
        .trim();
    final String generic = _genericCtrl.text
        .replaceAll(RegExp('[<>&"\'`]'), '')
        .trim();
    final String instructions = _instructionsCtrl.text
        .replaceAll(RegExp('[<>&"\'`]'), '')
        .trim();

    final MedicineSaveResult result = await widget.ref
        .read(medicineLifecycleServiceProvider)
        .saveMedicine(
          MedicineSaveInput(
            existingMedicineId: widget.editing?.id,
            personId: widget.personId,
            name: name,
            strength: strength,
            genericName: generic.isEmpty
                ? (_catalogMatch?.genericName ?? name)
                : generic,
            colorHex: _colorHex,
            shape: _shape.name,
            doseAmount: _doseAmount,
            unit: _unit,
            isAsNeeded: _isAsNeeded,
            minGapHours: _isAsNeeded ? _minGapHours : null,
            maxDosesPerDay: _isAsNeeded ? _maxDosesPerDay : null,
            instructions: instructions,
            stockCount: _stockCount,
            keepHomeTime: !_isAsNeeded && _keepHomeTime,
            refillThresholdDays: _refillThreshold > 0 ? _refillThreshold : null,
            timesHm: _timesHm,
            ruleType: _ruleType,
            weekdaysMask: _weekdaysMask,
            everyN: _everyN,
            courseDays: _courseDays,
          ),
          now: now,
        );

    if (!mounted) return;
    Navigator.of(context).pop(result);
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final bool isEdit = widget.editing != null;
    final TimeFormatPreference timeFormat = widget.ref.watch(
      timeFormatPreferenceProvider,
    );
    final bool sys24 = MediaQuery.alwaysUse24HourFormatOf(context);
    final DateTime now = widget.ref.watch(clockProvider)();
    final DateTime courseEnd = DateTime(
      now.year,
      now.month,
      now.day + _courseDays - 1,
    );
    final List<String> defaults = _slotDefaults;
    final List<IndianMedicineEntry> catalogEntries =
        widget.ref.watch(indianMedicineListProvider).value ??
        const <IndianMedicineEntry>[];
    final IndianMedicineEntry? liveMatch =
        _catalogMatch ??
        IndianMedicineCatalog.matchFromEntries(
          catalogEntries,
          _nameCtrl.text,
          genericFallback: _genericCtrl.text,
        );

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        20,
        20,
        20,
        24 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            isEdit ? 'Edit medicine' : 'Add a medicine',
            style: AppTypography.serifHeader(tokens),
          ),
          const SizedBox(height: 12),

          // Live preview card
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: tokens.card,
              borderRadius: BorderRadius.circular(tokens.radiusCard),
              border: Border.all(color: tokens.line, width: tokens.borderWidth),
            ),
            child: Row(
              children: <Widget>[
                SizedBox(
                  width: 52,
                  height: 36,
                  child: Center(
                    child: PillView(
                      color: colorFromHex(_colorHex),
                      shape: _shape,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        _nameCtrl.text.trim().isEmpty
                            ? 'New medicine'
                            : _nameCtrl.text.trim(),
                        style: AppTypography.bodyBold(tokens),
                      ),
                      if (_strengthCtrl.text.trim().isNotEmpty)
                        Text(
                          _strengthCtrl.text.trim(),
                          style: AppTypography.small(tokens),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          TextField(
            controller: _nameCtrl,
            maxLength: 60,
            textCapitalization: TextCapitalization.words,
            style: AppTypography.body(tokens),
            onChanged: (_) => setState(() => _validationError = null),
            decoration: _inputDecoration(
              context,
              hint: 'Name, for example Dolo 650',
              label: 'Medicine name',
            ),
          ),
          if (liveMatch != null) ...<Widget>[
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: tokens.card,
                borderRadius: BorderRadius.circular(tokens.radiusCompartment),
                border: Border.all(
                  color: tokens.line,
                  width: tokens.borderWidth,
                ),
              ),
              child: Text(
                'Offline guide · ${liveMatch.genericName}: ${liveMatch.summary} (${IndianMedicineEntry.informationalTag}.)',
                style: AppTypography.small(tokens),
              ),
            ),
          ],
          if (_duplicateMatch != null) ...<Widget>[
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: tokens.card,
                borderRadius: BorderRadius.circular(tokens.radiusCompartment),
                border: Border.all(
                  color: tokens.soon,
                  width: tokens.borderWidth,
                ),
              ),
              child: Text(
                'You already have an active "${_duplicateMatch!.name}" (${_duplicateMatch!.genericName}). Double-check with your doctor or pharmacist.',
                style: AppTypography.small(tokens).copyWith(color: tokens.soon),
              ),
            ),
          ],
          const SizedBox(height: 8),
          TextField(
            controller: _strengthCtrl,
            maxLength: 32,
            style: AppTypography.body(tokens),
            onChanged: (_) => setState(() {}),
            decoration: _inputDecoration(
              context,
              hint: 'Strength, for example 650 mg',
              label: 'Strength',
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _genericCtrl,
            maxLength: 60,
            style: AppTypography.body(tokens),
            decoration: _inputDecoration(
              context,
              hint: 'Active ingredient (optional), e.g. Paracetamol',
              label: 'Generic name',
            ),
          ),

          // Colour swatches
          const SizedBox(height: 14),
          Text('Colour', style: AppTypography.small(tokens)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: <Widget>[
              for (final MapEntry<String, Color> entry
                  in AppColors.pillColorNames.entries)
                Semantics(
                  button: true,
                  selected: hexFromColor(entry.value) == _colorHex,
                  label: 'Colour ${entry.key}',
                  child: GestureDetector(
                    onTap: () =>
                        setState(() => _colorHex = hexFromColor(entry.value)),
                    child: Container(
                      width: 44,
                      height: 44,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: entry.value,
                        border: Border.all(
                          color: hexFromColor(entry.value) == _colorHex
                              ? tokens.ink
                              : tokens.line,
                          width: hexFromColor(entry.value) == _colorHex
                              ? 2.5
                              : tokens.borderWidth,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),

          // Shape
          const SizedBox(height: 14),
          Text('Shape', style: AppTypography.small(tokens)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              for (final (PillShape shape, String label)
                  in const <(PillShape, String)>[
                    (PillShape.capsule, 'Capsule'),
                    (PillShape.tablet, 'Tablet'),
                    (PillShape.oval, 'Oval'),
                  ])
                _choiceChip(
                  context,
                  selected: _shape == shape,
                  onTap: () => setState(() => _shape = shape),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      PillView(
                        color: colorFromHex(_colorHex),
                        shape: shape,
                        scale: 0.72,
                      ),
                      const SizedBox(width: 6),
                      Text(label, style: AppTypography.smallBold(tokens)),
                    ],
                  ),
                ),
            ],
          ),

          // Dose amount + unit
          const SizedBox(height: 14),
          Text('Dose', style: AppTypography.small(tokens)),
          const SizedBox(height: 6),
          _stepperRow(
            context,
            label: 'Amount',
            valueText:
                '${formatAmount(_doseAmount)} ${unitLabel(_doseAmount, _unit)}',
            canDecrease: _doseAmount > 0.5,
            canIncrease: _doseAmount < 10.0,
            onDecrease: () => setState(() => _doseAmount -= 0.5),
            onIncrease: () => setState(() => _doseAmount += 0.5),
          ),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            initialValue: _unit,
            decoration: _inputDecoration(context, label: 'Unit', hint: 'Unit'),
            items: kMedicineUnits
                .map(
                  (String u) => DropdownMenuItem<String>(
                    value: u,
                    child: Text(u, style: AppTypography.body(tokens)),
                  ),
                )
                .toList(),
            onChanged: (String? v) {
              if (v != null) {
                setState(() => _unit = v);
              }
            },
          ),

          // Only when needed switch
          const SizedBox(height: 12),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(
              'Only when needed',
              style: AppTypography.bodyBold(tokens),
            ),
            subtitle: Text(
              'For things like paracetamol',
              style: AppTypography.small(tokens),
            ),
            value: _isAsNeeded,
            onChanged: (bool v) => setState(() {
              _isAsNeeded = v;
              _validationError = null;
            }),
          ),

          if (_isAsNeeded) ...<Widget>[
            Text(
              'It will show under "As needed" on Today. No reminders. You log each dose yourself.',
              style: AppTypography.small(tokens),
            ),
            const SizedBox(height: 8),
            _stepperRow(
              context,
              label: 'Wait between doses',
              valueText: _minGapHours == 0 ? 'No limit' : '$_minGapHours h',
              canDecrease: _minGapHours > 0,
              canIncrease: _minGapHours < 24,
              onDecrease: () => setState(() => _minGapHours -= 1),
              onIncrease: () => setState(() => _minGapHours += 1),
            ),
            const SizedBox(height: 8),
            _stepperRow(
              context,
              label: 'Most doses per day',
              valueText: _maxDosesPerDay == 0 ? 'No limit' : '$_maxDosesPerDay',
              canDecrease: _maxDosesPerDay > 0,
              canIncrease: _maxDosesPerDay < 24,
              onDecrease: () => setState(() => _maxDosesPerDay -= 1),
              onIncrease: () => setState(() => _maxDosesPerDay += 1),
            ),
            const SizedBox(height: 4),
            Text(
              'Only fill these in if your prescription says so.',
              style: AppTypography.small(tokens),
            ),
          ] else ...<Widget>[
            const SizedBox(height: 8),
            Text('When do you take it?', style: AppTypography.small(tokens)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                for (int i = 0; i < 4; i++)
                  _choiceChip(
                    context,
                    selected: _timesHm.contains(defaults[i]),
                    onTap: () => setState(() {
                      if (_timesHm.contains(defaults[i])) {
                        if (_timesHm.length > 1) {
                          _timesHm.remove(defaults[i]);
                        }
                      } else {
                        _timesHm.add(defaults[i]);
                      }
                      _validationError = null;
                    }),
                    child: Text(
                      const <String>[
                        'Morning',
                        'Afternoon',
                        'Evening',
                        'Night',
                      ][i],
                      style: AppTypography.smallBold(tokens),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            for (int k = 0; k < _timesHm.length; k++)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: InkWell(
                        onTap: () => _pickTimeAt(k),
                        borderRadius: BorderRadius.circular(
                          tokens.radiusCompartment,
                        ),
                        child: Container(
                          constraints: const BoxConstraints(minHeight: 48),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            color: tokens.card,
                            borderRadius: BorderRadius.circular(
                              tokens.radiusCompartment,
                            ),
                            border: Border.all(
                              color: tokens.line,
                              width: tokens.borderWidth,
                            ),
                          ),
                          child: Text(
                            _fmtHm(
                              _timesHm[k],
                              now: now,
                              timeFormat: timeFormat,
                              sys24: sys24,
                            ),
                            style: AppTypography.bodyBold(tokens),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Semantics(
                      button: true,
                      label: 'Remove time ${k + 1}',
                      child: InkWell(
                        onTap: () => setState(() {
                          _timesHm.removeAt(k);
                        }),
                        borderRadius: BorderRadius.circular(
                          tokens.radiusButton,
                        ),
                        child: Container(
                          constraints: const BoxConstraints(
                            minWidth: 44,
                            minHeight: 48,
                          ),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: tokens.card,
                            borderRadius: BorderRadius.circular(
                              tokens.radiusButton,
                            ),
                            border: Border.all(
                              color: tokens.line,
                              width: tokens.borderWidth,
                            ),
                          ),
                          child: Text(
                            '×',
                            style: AppTypography.section(tokens),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            AppButton(
              text: '+ Add another time',
              variant: AppButtonVariant.soft,
              isFullWidth: true,
              onPressed: () {
                setState(() {
                  _timesHm.add(defaults[_timesHm.length % 4]);
                  _validationError = null;
                });
              },
            ),
            const SizedBox(height: 14),
            Text('How often', style: AppTypography.small(tokens)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                for (final (String key, String label)
                    in const <(String, String)>[
                      ('daily', 'Daily'),
                      ('weekdays', 'Some days'),
                      ('everyNDays', 'Every N'),
                      ('courseDays', 'For N days'),
                    ])
                  _choiceChip(
                    context,
                    selected: _ruleType == key,
                    onTap: () => setState(() {
                      _ruleType = key;
                      _validationError = null;
                    }),
                    child: Text(label, style: AppTypography.smallBold(tokens)),
                  ),
              ],
            ),
            if (_ruleType == 'weekdays') ...<Widget>[
              const SizedBox(height: 10),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: <Widget>[
                  for (int d = 0; d < 7; d++)
                    Semantics(
                      button: true,
                      selected: (_weekdaysMask & (1 << d)) != 0,
                      label: kWeekdayShort[d],
                      child: InkWell(
                        onTap: () => setState(() {
                          _weekdaysMask ^= (1 << d);
                          _validationError = null;
                        }),
                        borderRadius: BorderRadius.circular(
                          tokens.radiusButton,
                        ),
                        child: Container(
                          constraints: const BoxConstraints(
                            minWidth: 44,
                            minHeight: 44,
                          ),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: (_weekdaysMask & (1 << d)) != 0
                                ? tokens.ink
                                : tokens.card,
                            borderRadius: BorderRadius.circular(
                              tokens.radiusButton,
                            ),
                            border: Border.all(
                              color: (_weekdaysMask & (1 << d)) != 0
                                  ? tokens.ink
                                  : tokens.line,
                              width: tokens.borderWidth,
                            ),
                          ),
                          child: Text(
                            kWeekdayLetters[d],
                            style: AppTypography.smallBold(tokens).copyWith(
                              color: (_weekdaysMask & (1 << d)) != 0
                                  ? tokens.on
                                  : tokens.ink,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ] else if (_ruleType == 'everyNDays') ...<Widget>[
              const SizedBox(height: 8),
              _stepperRow(
                context,
                label: 'Every',
                valueText: '$_everyN days',
                canDecrease: _everyN > 2,
                canIncrease: _everyN < 30,
                onDecrease: () => setState(() => _everyN -= 1),
                onIncrease: () => setState(() => _everyN += 1),
              ),
            ] else if (_ruleType == 'courseDays') ...<Widget>[
              const SizedBox(height: 8),
              _stepperRow(
                context,
                label: 'For',
                valueText: '$_courseDays days',
                canDecrease: _courseDays > 1,
                canIncrease: _courseDays < 60,
                onDecrease: () => setState(() => _courseDays -= 1),
                onIncrease: () => setState(() => _courseDays += 1),
              ),
              const SizedBox(height: 4),
              Text(
                'Last dose: ${TimeFormatter.formatLongDate(courseEnd)}. After that it moves to Finished.',
                style: AppTypography.small(tokens),
              ),
            ],
            const SizedBox(height: 8),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(
                'Keep my home time',
                style: AppTypography.bodyBold(tokens),
              ),
              subtitle: Text(
                'For time-critical medicines. Reminders stay on home time when you travel.',
                style: AppTypography.small(tokens),
              ),
              value: _keepHomeTime,
              onChanged: (bool v) => setState(() => _keepHomeTime = v),
            ),
          ],

          // Instructions
          const SizedBox(height: 10),
          Text('Instructions', style: AppTypography.small(tokens)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              for (final String preset in kInstructionPresets)
                _choiceChip(
                  context,
                  selected: _instructionsCtrl.text.trim() == preset,
                  onTap: () => setState(() {
                    _instructionsCtrl.text =
                        _instructionsCtrl.text.trim() == preset ? '' : preset;
                  }),
                  child: Text(preset, style: AppTypography.smallBold(tokens)),
                ),
            ],
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _instructionsCtrl,
            maxLength: 120,
            style: AppTypography.body(tokens),
            decoration: _inputDecoration(
              context,
              hint: 'Anything else, for example with milk',
              label: 'Notes',
            ),
          ),

          // Refill alert override + Stock stepper
          const SizedBox(height: 8),
          _stepperRow(
            context,
            label: 'Refill alert at',
            valueText: _refillThreshold == 0
                ? 'Default'
                : '$_refillThreshold ${_isAsNeeded ? 'pills' : 'days'}',
            canDecrease: _refillThreshold > 0,
            canIncrease: _refillThreshold < 30,
            onDecrease: () => setState(() => _refillThreshold -= 1),
            onIncrease: () => setState(() => _refillThreshold += 1),
          ),
          const SizedBox(height: 8),
          _stepperRow(
            context,
            label: isEdit
                ? 'Fix stock (${unitLabel(2, _unit)})'
                : 'In the box (${unitLabel(2, _unit)})',
            valueText: formatAmount(_stockCount),
            canDecrease: _stockCount >= 5,
            canIncrease: _stockCount <= 495,
            onDecrease: () =>
                setState(() => _stockCount = (_stockCount - 5).clamp(0, 500)),
            onIncrease: () =>
                setState(() => _stockCount = (_stockCount + 5).clamp(0, 500)),
          ),

          if (_validationError != null) ...<Widget>[
            const SizedBox(height: 10),
            Text(
              _validationError!,
              style: AppTypography.smallBold(
                tokens,
              ).copyWith(color: tokens.miss),
            ),
          ],

          const SizedBox(height: 16),
          Row(
            children: <Widget>[
              Expanded(
                child: AppButton(
                  text: isEdit ? 'Save changes' : 'Add to my tray',
                  onPressed: _saving ? null : _save,
                ),
              ),
              const SizedBox(width: 10),
              AppButton(
                text: 'Cancel',
                variant: AppButtonVariant.soft,
                onPressed: () => Navigator.of(context).pop(null),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _fmtHm(
    String hm, {
    required DateTime now,
    required TimeFormatPreference timeFormat,
    required bool sys24,
  }) {
    final int mins = SlotCalculator.parseHmToMinutes(hm) ?? 480;
    final DateTime dt = DateTime(
      now.year,
      now.month,
      now.day,
      mins ~/ 60,
      mins % 60,
    );
    return TimeFormatter.formatTime(
      dt,
      preference: timeFormat,
      systemUses24Hour: sys24,
    );
  }

  InputDecoration _inputDecoration(
    BuildContext context, {
    required String label,
    required String hint,
  }) {
    final tokens = context.tokens;
    return InputDecoration(
      labelText: label,
      hintText: hint,
      counterText: '',
      filled: true,
      fillColor: tokens.card,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(tokens.radiusCompartment),
        borderSide: BorderSide(color: tokens.line, width: tokens.borderWidth),
      ),
    );
  }

  Widget _choiceChip(
    BuildContext context, {
    required bool selected,
    required VoidCallback onTap,
    required Widget child,
  }) {
    final tokens = context.tokens;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(tokens.radiusButton),
      child: Container(
        constraints: const BoxConstraints(minHeight: 44),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: tokens.card,
          borderRadius: BorderRadius.circular(tokens.radiusButton),
          border: Border.all(
            color: selected ? tokens.ink : tokens.line,
            width: selected ? tokens.selectedBorderWidth : tokens.borderWidth,
          ),
        ),
        child: child,
      ),
    );
  }

  Widget _stepperRow(
    BuildContext context, {
    required String label,
    required String valueText,
    required bool canDecrease,
    required bool canIncrease,
    required VoidCallback onDecrease,
    required VoidCallback onIncrease,
  }) {
    final tokens = context.tokens;
    return Row(
      children: <Widget>[
        Expanded(child: Text(label, style: AppTypography.body(tokens))),
        _stepBtn(context, 'Less $label', '−', canDecrease ? onDecrease : null),
        ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 74),
          child: Text(
            valueText,
            textAlign: TextAlign.center,
            style: AppTypography.bodyBold(tokens),
          ),
        ),
        _stepBtn(context, 'More $label', '+', canIncrease ? onIncrease : null),
      ],
    );
  }

  Widget _stepBtn(
    BuildContext context,
    String semanticLabel,
    String text,
    VoidCallback? onTap,
  ) {
    final tokens = context.tokens;
    return Semantics(
      button: true,
      label: semanticLabel,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(tokens.radiusButton),
        child: Container(
          constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: tokens.card,
            borderRadius: BorderRadius.circular(tokens.radiusButton),
            border: Border.all(color: tokens.line, width: tokens.borderWidth),
          ),
          child: Text(text, style: AppTypography.section(tokens)),
        ),
      ),
    );
  }
}

/// Formats a confirmation toast after adding/editing a scheduled medicine
/// per Spec §9 item 2 ("Starts at 8:00 PM" or "First dose tomorrow").
String formatSaveMedicineToast(
  MedicineSaveResult result, {
  required DateTime now,
  required int dayStartMinutes,
  required TimeFormatPreference timeFormat,
  required bool systemUses24Hour,
}) {
  if (result.isEdit) {
    return 'Changes saved';
  }
  if (result.isAsNeeded) {
    return 'Added to As needed on Today';
  }
  final DateTime? next = result.firstPlannedDose;
  if (next == null) {
    return 'Medicine added';
  }
  final DateTime todayLogical = SlotCalculator.logicalDateOf(
    now,
    dayStartMinutes: dayStartMinutes,
  );
  final DateTime nextLogical = SlotCalculator.logicalDateOf(
    next,
    dayStartMinutes: dayStartMinutes,
  );
  final String formatted = TimeFormatter.formatTime(
    next,
    preference: timeFormat,
    systemUses24Hour: systemUses24Hour,
  );
  if (nextLogical == todayLogical) {
    return 'Starts at $formatted';
  }
  return 'First dose tomorrow at $formatted';
}
