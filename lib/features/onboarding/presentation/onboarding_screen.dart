import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/formatting/time_formatter.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/theme/medirem_theme_tokens.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_icons.dart';
import '../../../core/widgets/pill_view.dart';
import '../../../data/database/app_database.dart';
import '../../../data/notifications/notification_service.dart';
import '../../../data/repositories/medicine_lifecycle_service.dart';
import '../../../data/repositories/medicine_repository.dart';
import '../../../data/repositories/person_repository.dart';
import '../../../data/repositories/settings_repository.dart';
import '../../../data/repositories/slot_calculator.dart';
import '../../medicines/presentation/widgets/add_edit_medicine_sheet.dart';
import '../../scan/presentation/widgets/scan_sheet.dart';
import '../../settings/presentation/widgets/legal_and_info_sheets.dart'
    show kMedicalDisclaimerText;
import '../../today/application/today_providers.dart';

class _StarterMedicine {
  const _StarterMedicine({
    required this.name,
    required this.strength,
    required this.genericName,
    required this.color,
    required this.shape,
  });

  final String name;
  final String strength;
  final String genericName;
  final Color color;
  final PillShape shape;
}

const List<_StarterMedicine> _kStarterMedicines = <_StarterMedicine>[
  _StarterMedicine(
    name: 'Metformin',
    strength: '500 mg',
    genericName: 'Metformin',
    color: AppColors.pillCream,
    shape: PillShape.oval,
  ),
  _StarterMedicine(
    name: 'Amlodipine',
    strength: '5 mg',
    genericName: 'Amlodipine',
    color: AppColors.pillBlue,
    shape: PillShape.capsule,
  ),
  _StarterMedicine(
    name: 'Vitamin D3',
    strength: '60,000 IU',
    genericName: 'Cholecalciferol',
    color: AppColors.pillAmber,
    shape: PillShape.oval,
  ),
  _StarterMedicine(
    name: 'Atorvastatin',
    strength: '10 mg',
    genericName: 'Atorvastatin',
    color: AppColors.pillRose,
    shape: PillShape.tablet,
  ),
  _StarterMedicine(
    name: 'Dolo 650',
    strength: '650 mg',
    genericName: 'Paracetamol',
    color: AppColors.pillGreen,
    shape: PillShape.tablet,
  ),
  _StarterMedicine(
    name: 'Pan-D 40',
    strength: '40 mg',
    genericName: 'Pantoprazole + Domperidone',
    color: AppColors.pillLime,
    shape: PillShape.capsule,
  ),
];

/// 3-step skippable onboarding (MEDIREM_SPEC.md §3.9).
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({
    super.key,
    this.isReplay = false,
    this.requestSystemPermissions = true,
  });

  final bool isReplay;
  final bool requestSystemPermissions;

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen>
    with SingleTickerProviderStateMixin {
  int _step = 0;
  final TextEditingController _nameCtrl = TextEditingController();
  final Set<int> _selectedIndices = <int>{0, 1};
  List<int> _slotMinutes = <int>[
    480,
    810,
    1200,
    1290,
  ]; // 08:00,13:30,20:00,21:30
  bool _timesInitialized = false;
  bool _finishing = false;

  late final AnimationController _dropController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1350),
  );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (ref.read(reducedMotionProvider)) {
        _dropController.value = 1.0;
      } else {
        _dropController.forward();
      }
    });
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _dropController.dispose();
    super.dispose();
  }

  void _exitOnboarding() {
    final GoRouter? router = GoRouter.maybeOf(context);
    if (router != null) {
      if (widget.isReplay && router.canPop()) {
        router.pop();
      } else {
        router.go('/today');
      }
    } else {
      Navigator.of(context).maybePop();
    }
  }

  Future<void> _skip() async {
    await ref.read(settingsRepositoryProvider).setOnboardingCompleted(true);
    if (!mounted) return;
    _exitOnboarding();
  }

  Future<void> _scanInstead() async {
    final BuildContext rootCtx = Navigator.of(
      context,
      rootNavigator: true,
    ).context;
    await ref.read(settingsRepositoryProvider).setOnboardingCompleted(true);
    if (!mounted) return;
    context.go('/today');
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (rootCtx.mounted) {
        showScanSheet(rootCtx);
      }
    });
  }

  Future<void> _finish() async {
    if (_finishing) return;
    setState(() => _finishing = true);

    final SettingsRepository settingsRepo = ref.read(
      settingsRepositoryProvider,
    );
    final MedicineRepository medRepo = ref.read(medicineRepositoryProvider);
    final MedicineLifecycleService lifecycle = ref.read(
      medicineLifecycleServiceProvider,
    );
    final DateTime now = ref.read(clockProvider)();

    final String cleanName = PersonRepository.sanitizeName(_nameCtrl.text);
    if (cleanName.isNotEmpty) {
      await settingsRepo.setOwnerName(cleanName);
    }

    for (int i = 0; i < 4; i++) {
      await settingsRepo.setDefaultSlotTime(i, _slotMinutes[i]);
    }

    final UserSetting updatedSettings = await settingsRepo.getSettings();
    final List<Medicine> existing = await medRepo.getActiveMedicines(
      personId: 1,
    );
    final Set<String> existingNames = existing
        .map((Medicine m) => m.name.trim().toLowerCase())
        .toSet();

    for (final int idx in _selectedIndices) {
      final _StarterMedicine item = _kStarterMedicines[idx];
      if (existingNames.contains(item.name.toLowerCase())) {
        continue;
      }
      await lifecycle.saveMedicine(
        MedicineSaveInput(
          personId: 1,
          name: item.name,
          strength: item.strength,
          genericName: item.genericName,
          colorHex: hexFromColor(item.color),
          shape: item.shape.name,
          doseAmount: 1.0,
          unit: item.shape == PillShape.capsule ? 'capsule' : 'tablet',
          isAsNeeded: false,
          instructions: 'Added during setup',
          stockCount: 30.0,
          timesHm: <String>[updatedSettings.defaultMorningTime],
        ),
        now: now,
      );
    }

    await settingsRepo.setOnboardingCompleted(true);

    if (widget.requestSystemPermissions) {
      try {
        final NotificationService notif = ref.read(notificationServiceProvider);
        await notif.init();
        await notif.requestPermissions();
        final bool exactOk = await notif.canScheduleExact();
        if (!exactOk) {
          await notif.requestExactAlarmsPermission();
        }
        await notif.reconcileAll(now: now);
      } catch (_) {}
    }

    if (!mounted) return;
    final String finalName = updatedSettings.ownerName;
    _exitOnboarding();
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(content: Text('Welcome, $finalName. Your tray is ready.')),
      );
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final UserSetting? settings = ref.watch(userSettingsStreamProvider).value;
    if (!_timesInitialized && settings != null) {
      _timesInitialized = true;
      _slotMinutes = <int>[
        SlotCalculator.parseHmToMinutes(settings.defaultMorningTime) ?? 480,
        SlotCalculator.parseHmToMinutes(settings.defaultAfternoonTime) ?? 810,
        SlotCalculator.parseHmToMinutes(settings.defaultEveningTime) ?? 1200,
        SlotCalculator.parseHmToMinutes(settings.defaultNightTime) ?? 1290,
      ];
      if (_nameCtrl.text.isEmpty && settings.ownerName != 'Me') {
        _nameCtrl.text = settings.ownerName;
      }
    }

    final int dayStartMinutes =
        settings?.dayStartMinutes ?? SlotCalculator.defaultDayStartMinutes;
    final TimeFormatPreference timeFormat = ref.watch(
      timeFormatPreferenceProvider,
    );
    final bool sys24 = MediaQuery.alwaysUse24HourFormatOf(context);
    final DateTime now = ref.watch(clockProvider)();

    return Scaffold(
      backgroundColor: tokens.bg,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                // Top progress bars & Skip
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
                  child: Row(
                    children: <Widget>[
                      for (int i = 0; i < 3; i++)
                        Expanded(
                          child: Container(
                            height: 4,
                            margin: EdgeInsets.only(right: i < 2 ? 6 : 14),
                            decoration: BoxDecoration(
                              color: i <= _step ? tokens.ink : tokens.line,
                              borderRadius: BorderRadius.circular(99),
                            ),
                          ),
                        ),
                      TextButton(
                        onPressed: _skip,
                        style: TextButton.styleFrom(
                          minimumSize: const Size(44, 44),
                        ),
                        child: Text(
                          'Skip',
                          style: AppTypography.bodyBold(
                            tokens,
                          ).copyWith(color: tokens.mute),
                        ),
                      ),
                    ],
                  ),
                ),

                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                    child: _step == 0
                        ? _stepWelcome(context)
                        : (_step == 1
                              ? _stepPickMedicines(context)
                              : _stepReminderTimes(
                                  context,
                                  now: now,
                                  dayStartMinutes: dayStartMinutes,
                                  timeFormat: timeFormat,
                                  sys24: sys24,
                                )),
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                  child: Row(
                    children: <Widget>[
                      if (_step > 0) ...<Widget>[
                        AppButton(
                          text: 'Back',
                          variant: AppButtonVariant.soft,
                          onPressed: _finishing
                              ? null
                              : () => setState(() => _step -= 1),
                        ),
                        const SizedBox(width: 10),
                      ],
                      Expanded(
                        child: AppButton(
                          text: _step == 0
                              ? 'Let\'s fill yours'
                              : (_step == 1 ? 'Continue' : 'Open my tray'),
                          onPressed: _finishing
                              ? null
                              : () {
                                  if (_step < 2) {
                                    setState(() => _step += 1);
                                  } else {
                                    _finish();
                                  }
                                },
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _stepWelcome(BuildContext context) {
    final tokens = context.tokens;
    const List<(String, Color, PillShape)> previewPills =
        <(String, Color, PillShape)>[
          ('Morning', AppColors.pillCream, PillShape.oval),
          ('Afternoon', AppColors.pillBlue, PillShape.capsule),
          ('Evening', AppColors.pillAmber, PillShape.oval),
          ('Night', AppColors.pillRose, PillShape.tablet),
        ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const SizedBox(height: 12),
        Text(
          'Your pill box,\nin your pocket.',
          style: AppTypography.title(tokens).copyWith(fontSize: 37),
        ),
        const SizedBox(height: 10),
        Text(
          'MediRem works like the box on your shelf. Fill it, open the right lid, take your pills.',
          style: AppTypography.body(tokens).copyWith(color: tokens.mute),
        ),
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: tokens.tray,
            borderRadius: BorderRadius.circular(tokens.radiusTray),
            border: Border.all(color: tokens.line, width: tokens.borderWidth),
          ),
          child: Row(
            children: <Widget>[
              for (int i = 0; i < 4; i++) ...<Widget>[
                if (i > 0) const SizedBox(width: 6),
                Expanded(
                  child: Container(
                    height: 146,
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: tokens.bg,
                      borderRadius: BorderRadius.circular(
                        tokens.radiusCompartment,
                      ),
                      border: Border.all(
                        color: tokens.line,
                        width: tokens.borderWidth,
                      ),
                    ),
                    child: Column(
                      children: <Widget>[
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            previewPills[i].$1.toUpperCase(),
                            style: AppTypography.micro(tokens),
                          ),
                        ),
                        Expanded(
                          child: AnimatedBuilder(
                            animation: _dropController,
                            builder: (BuildContext ctx, Widget? child) {
                              // Each slot staggered by 250 ms over 1350 ms; drops over 600 ms.
                              final double start = (i * 250) / 1350.0;
                              final double end = (start + 600 / 1350.0).clamp(
                                0.0,
                                1.0,
                              );
                              final double t = Interval(
                                start,
                                end,
                                curve: Curves.easeOutBack,
                              ).transform(_dropController.value);
                              return Transform.translate(
                                offset: Offset(0, (1 - t) * -36),
                                child: Opacity(
                                  opacity: t.clamp(0.0, 1.0),
                                  child: child,
                                ),
                              );
                            },
                            child: Center(
                              child: PillView(
                                color: previewPills[i].$2,
                                shape: previewPills[i].$3,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 20),
        TextField(
          controller: _nameCtrl,
          maxLength: PersonRepository.maxNameLength,
          textCapitalization: TextCapitalization.words,
          style: AppTypography.body(tokens),
          decoration: InputDecoration(
            labelText: 'What should I call you?',
            hintText: 'Your first name',
            counterText: '',
            filled: true,
            fillColor: tokens.card,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(tokens.radiusCompartment),
              borderSide: BorderSide(
                color: tokens.line,
                width: tokens.borderWidth,
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Text(
          'There\'s no account and no cloud copy — your tray stays encrypted on this phone. You can create a passphrase backup anytime in Settings.',
          style: AppTypography.small(tokens),
        ),
        const SizedBox(height: 8),
        Text(kMedicalDisclaimerText, style: AppTypography.small(tokens)),
      ],
    );
  }

  Widget _stepPickMedicines(BuildContext context) {
    final tokens = context.tokens;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const SizedBox(height: 12),
        Text(
          'What\'s in your box?',
          style: AppTypography.title(tokens).copyWith(fontSize: 30),
        ),
        const SizedBox(height: 8),
        Text(
          'Pick what you take. You can change everything later.',
          style: AppTypography.body(tokens).copyWith(color: tokens.mute),
        ),
        const SizedBox(height: 18),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: <Widget>[
            for (int i = 0; i < _kStarterMedicines.length; i++)
              Semantics(
                button: true,
                selected: _selectedIndices.contains(i),
                label: _kStarterMedicines[i].name,
                child: InkWell(
                  onTap: () => setState(() {
                    if (_selectedIndices.contains(i)) {
                      _selectedIndices.remove(i);
                    } else {
                      _selectedIndices.add(i);
                    }
                  }),
                  borderRadius: BorderRadius.circular(tokens.radiusButton),
                  child: Container(
                    constraints: const BoxConstraints(minHeight: 46),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: tokens.card,
                      borderRadius: BorderRadius.circular(tokens.radiusButton),
                      border: Border.all(
                        color: _selectedIndices.contains(i)
                            ? tokens.ink
                            : tokens.line,
                        width: _selectedIndices.contains(i)
                            ? tokens.selectedBorderWidth
                            : tokens.borderWidth,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        PillView(
                          color: _kStarterMedicines[i].color,
                          shape: _kStarterMedicines[i].shape,
                          scale: 0.72,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          _kStarterMedicines[i].name,
                          style: AppTypography.bodyBold(tokens),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 18),
        AppButton(
          text: 'Scan a prescription instead',
          variant: AppButtonVariant.soft,
          icon: AppIcon(AppIconType.scan, size: 18, color: tokens.ink),
          isFullWidth: true,
          onPressed: _scanInstead,
        ),
      ],
    );
  }

  Widget _stepReminderTimes(
    BuildContext context, {
    required DateTime now,
    required int dayStartMinutes,
    required TimeFormatPreference timeFormat,
    required bool sys24,
  }) {
    final tokens = context.tokens;
    const List<String> names = <String>[
      'Morning',
      'Afternoon',
      'Evening',
      'Night',
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const SizedBox(height: 12),
        Text(
          'When should I remind you?',
          style: AppTypography.title(tokens).copyWith(fontSize: 30),
        ),
        const SizedBox(height: 8),
        Text(
          'Each time opens one compartment of your tray.',
          style: AppTypography.body(tokens).copyWith(color: tokens.mute),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            color: tokens.card,
            borderRadius: BorderRadius.circular(tokens.radiusCard),
            border: Border.all(color: tokens.line, width: tokens.borderWidth),
          ),
          child: Column(
            children: <Widget>[
              for (int i = 0; i < 4; i++) ...<Widget>[
                if (i > 0) Divider(height: 1, color: tokens.line),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          names[i],
                          style: AppTypography.bodyBold(tokens),
                        ),
                      ),
                      _stepBtn(
                        context,
                        label: 'Earlier ${names[i]}',
                        text: '−',
                        onTap: () => setState(() {
                          final String clamped =
                              SlotCalculator.clampSlotDefaultHm(
                                i,
                                (_slotMinutes[i] - 30) % 1440,
                                dayStartMinutes: dayStartMinutes,
                              );
                          _slotMinutes[i] =
                              SlotCalculator.parseHmToMinutes(clamped) ??
                              _slotMinutes[i];
                        }),
                      ),
                      SizedBox(
                        width: 82,
                        child: Text(
                          _formatSlotMinutes(
                            _slotMinutes[i],
                            now: now,
                            timeFormat: timeFormat,
                            sys24: sys24,
                          ),
                          textAlign: TextAlign.center,
                          style: AppTypography.bodyBold(tokens),
                        ),
                      ),
                      _stepBtn(
                        context,
                        label: 'Later ${names[i]}',
                        text: '+',
                        onTap: () => setState(() {
                          final String clamped =
                              SlotCalculator.clampSlotDefaultHm(
                                i,
                                (_slotMinutes[i] + 30) % 1440,
                                dayStartMinutes: dayStartMinutes,
                              );
                          _slotMinutes[i] =
                              SlotCalculator.parseHmToMinutes(clamped) ??
                              _slotMinutes[i];
                        }),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: tokens.card,
            borderRadius: BorderRadius.circular(tokens.radiusCard),
            border: Border.all(color: tokens.soon, width: tokens.borderWidth),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text('One thing to allow', style: AppTypography.bodyBold(tokens)),
              const SizedBox(height: 4),
              Text(
                'To ring on time, your phone needs permission for notifications and for alarms & reminders. I\'ll ask next, one at a time. On Xiaomi, Oppo or Samsung phones you can also check the battery setting in Settings.',
                style: AppTypography.small(tokens),
              ),
            ],
          ),
        ),
      ],
    );
  }

  String _formatSlotMinutes(
    int mins, {
    required DateTime now,
    required TimeFormatPreference timeFormat,
    required bool sys24,
  }) {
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

  Widget _stepBtn(
    BuildContext context, {
    required String label,
    required String text,
    required VoidCallback onTap,
  }) {
    final tokens = context.tokens;
    return Semantics(
      button: true,
      label: label,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(tokens.radiusButton),
        child: Container(
          constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: tokens.bg,
            borderRadius: BorderRadius.circular(tokens.radiusButton),
            border: Border.all(color: tokens.line, width: tokens.borderWidth),
          ),
          child: Text(text, style: AppTypography.section(tokens)),
        ),
      ),
    );
  }
}
