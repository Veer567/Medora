import 'dart:async';
import 'dart:io' show Platform;
import 'dart:math' as math;

import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

import '../../../../core/formatting/time_formatter.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/medirem_theme_tokens.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_icons.dart';
import '../../../../core/widgets/pill_view.dart';
import '../../../../core/widgets/status_tag.dart';
import '../../../../data/database/app_database.dart';
import '../../../../data/repositories/medicine_lifecycle_service.dart';
import '../../../medicines/data/indian_medicine_catalog.dart';
import '../../../today/application/today_providers.dart';
import '../../../week/application/week_providers.dart';
import '../../data/ocr_service.dart';
import '../../data/prescription_parser.dart';

enum _ScanStep { viewfinder, textEntry, review }

/// Opens the Phase 9 Scan-to-add modal bottom sheet over the root navigator so
/// the raised bottom-nav Scan capsule never overlaps it.
Future<bool?> showScanSheet(
  BuildContext context, {
  String? initialOcrText,
  bool disableCamera = false,
}) {
  return showModalBottomSheet<bool>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (BuildContext ctx) =>
        ScanSheet(initialOcrText: initialOcrText, disableCamera: disableCamera),
  );
}

class ScanSheet extends ConsumerStatefulWidget {
  const ScanSheet({
    super.key,
    this.initialOcrText,
    this.disableCamera = false,
    this.cameraLoader,
  });

  final String? initialOcrText;
  final bool disableCamera;
  final Future<List<CameraDescription>> Function()? cameraLoader;

  @override
  ConsumerState<ScanSheet> createState() => _ScanSheetState();
}

class _ScanSheetState extends ConsumerState<ScanSheet>
    with SingleTickerProviderStateMixin {
  static const String _samplePrescription = '''
Rx
1. Tab Dolo 650 mg  1-0-1  After food x 5 days
2. Cap Pan-D  1-0-0  Before breakfast x 7 days
3. Tab Augmentin 625 mg  1-0-1  After food x 5 days
4. Tab Crocin Advance 500 mg  SOS  For fever
''';

  static const List<({String hm, String label})> _slotChoices =
      <({String hm, String label})>[
        (hm: '08:00', label: 'Morning'),
        (hm: '13:30', label: 'Noon'),
        (hm: '18:00', label: 'Evening'),
        (hm: '20:00', label: 'Night'),
      ];

  late final AnimationController _beamController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  );

  final TextEditingController _manualTextCtrl = TextEditingController();

  _ScanStep _step = _ScanStep.viewfinder;
  CameraController? _cameraController;
  CameraDescription? _cameraDesc;
  bool _cameraReady = false;
  bool _cameraUnavailable = false;
  bool _permissionDenied = false;
  bool _scanningFrame = false;
  bool _saving = false;
  String? _statusMessage;
  List<DuplicateIngredientWarning>? _frozenDuplicatesDuringSave;

  CameraImage? _latestImage;
  DateTime _lastFrameAt = DateTime.fromMillisecondsSinceEpoch(0);
  bool _streamOcrBusy = false;

  List<IndianMedicineEntry> _catalog = <IndianMedicineEntry>[];
  List<ScannedMedicineCandidate> _candidates = <ScannedMedicineCandidate>[];
  final Set<String> _expandedEditorIds = <String>{};

  @override
  void initState() {
    super.initState();
    unawaited(_loadCatalogAndInit());
  }

  Future<void> _loadCatalogAndInit() async {
    try {
      _catalog = await ref.read(indianMedicineCatalogProvider).loadAll();
    } catch (_) {
      _catalog = <IndianMedicineEntry>[];
    }
    if (!mounted) return;

    if (widget.initialOcrText != null) {
      _parseAndOpenReview(widget.initialOcrText!);
      return;
    }

    if (widget.disableCamera) {
      setState(() => _cameraUnavailable = true);
      return;
    }

    await _initCamera();
  }

  Future<void> _initCamera() async {
    try {
      final Future<List<CameraDescription>> Function() loader =
          widget.cameraLoader ?? availableCameras;
      final List<CameraDescription> cameras = await loader();
      if (!mounted) return;
      if (cameras.isEmpty) {
        setState(() => _cameraUnavailable = true);
        return;
      }

      final CameraDescription back = cameras.firstWhere(
        (CameraDescription c) => c.lensDirection == CameraLensDirection.back,
        orElse: () => cameras.first,
      );
      _cameraDesc = back;

      final ImageFormatGroup formatGroup = (!kIsWeb && Platform.isIOS)
          ? ImageFormatGroup.bgra8888
          : ImageFormatGroup.nv21;

      final CameraController ctrl = CameraController(
        back,
        ResolutionPreset.high,
        enableAudio: false,
        imageFormatGroup: formatGroup,
      );
      _cameraController = ctrl;
      await ctrl.initialize();
      if (!mounted) {
        await ctrl.dispose();
        return;
      }

      // Stream frames strictly in memory; never write photos to disk.
      await ctrl.startImageStream(_onCameraFrame);
      if (!mounted) return;
      setState(() {
        _cameraReady = true;
        _permissionDenied = false;
        _cameraUnavailable = false;
      });
    } on CameraException catch (e) {
      if (!mounted) return;
      final String code = e.code.toLowerCase();
      final bool denied =
          code.contains('accessdenied') || code.contains('permission');
      setState(() {
        _cameraReady = false;
        _permissionDenied = denied;
        _cameraUnavailable = !denied;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _cameraReady = false;
        _cameraUnavailable = true;
      });
    }
  }

  void _onCameraFrame(CameraImage image) {
    _latestImage = image;
    if (_step != _ScanStep.viewfinder || _streamOcrBusy || _scanningFrame) {
      return;
    }
    final DateTime now = DateTime.now();
    if (now.difference(_lastFrameAt).inMilliseconds < 950) {
      return;
    }
    _lastFrameAt = now;
    unawaited(_tryLiveOcr(image, autoAdvance: false));
  }

  Future<void> _tryLiveOcr(
    CameraImage image, {
    required bool autoAdvance,
  }) async {
    final CameraDescription? desc = _cameraDesc;
    if (desc == null || _streamOcrBusy) return;
    _streamOcrBusy = true;
    try {
      final InputImageRotation rotation = _rotationFromSensor(
        desc.sensorOrientation,
      );
      final String raw = await ref
          .read(ocrGatewayProvider)
          .recognizeCameraImage(image, rotation);
      if (!mounted) return;
      final List<ScannedMedicineCandidate> parsed =
          PrescriptionParser.parseOcrText(raw, catalogEntries: _catalog);
      if (parsed.isNotEmpty && autoAdvance) {
        await _stopCameraStream();
        if (!mounted) return;
        _applyCandidates(parsed);
      } else if (autoAdvance) {
        setState(() {
          _statusMessage =
              'Could not read medicines clearly yet. Hold steady or type the text.';
        });
      }
    } catch (_) {
      if (mounted && autoAdvance) {
        setState(() {
          _statusMessage =
              'Could not process frame. Try typing or pasting text.';
        });
      }
    } finally {
      _streamOcrBusy = false;
      if (mounted && autoAdvance) {
        setState(() => _scanningFrame = false);
      }
    }
  }

  InputImageRotation _rotationFromSensor(int sensorOrientation) {
    switch (sensorOrientation) {
      case 90:
        return InputImageRotation.rotation90deg;
      case 180:
        return InputImageRotation.rotation180deg;
      case 270:
        return InputImageRotation.rotation270deg;
      case 0:
      default:
        return InputImageRotation.rotation0deg;
    }
  }

  Future<void> _stopCameraStream() async {
    final CameraController? ctrl = _cameraController;
    if (ctrl != null && ctrl.value.isStreamingImages) {
      try {
        await ctrl.stopImageStream();
      } catch (_) {}
    }
  }

  Future<void> _resumeCameraStream() async {
    final CameraController? ctrl = _cameraController;
    if (_cameraReady && ctrl != null && !ctrl.value.isStreamingImages) {
      try {
        await ctrl.startImageStream(_onCameraFrame);
      } catch (_) {}
    }
  }

  @override
  void dispose() {
    _beamController.dispose();
    _manualTextCtrl.dispose();
    final CameraController? ctrl = _cameraController;
    _cameraController = null;
    if (ctrl != null) {
      unawaited(ctrl.dispose());
    }
    super.dispose();
  }

  Future<void> _onScanNow() async {
    if (_scanningFrame) return;
    final CameraImage? img = _latestImage;
    if (_cameraReady && img != null) {
      setState(() {
        _scanningFrame = true;
        _statusMessage = null;
      });
      await _tryLiveOcr(img, autoAdvance: true);
    } else {
      unawaited(_stopCameraStream());
      setState(() {
        _step = _ScanStep.textEntry;
        _statusMessage = null;
      });
    }
  }

  void _parseAndOpenReview(String rawText) {
    final List<ScannedMedicineCandidate> parsed =
        PrescriptionParser.parseOcrText(rawText, catalogEntries: _catalog);
    _applyCandidates(parsed);
  }

  void _applyCandidates(List<ScannedMedicineCandidate> parsed) {
    unawaited(_stopCameraStream());
    final Set<String> autoExpand = <String>{
      for (final ScannedMedicineCandidate c in parsed)
        if (c.confidenceLevel == ScanConfidenceLevel.low) c.id,
    };
    setState(() {
      _candidates = parsed;
      _expandedEditorIds
        ..clear()
        ..addAll(autoExpand);
      _step = _ScanStep.review;
      _statusMessage = null;
    });
  }

  Future<void> _fillTray() async {
    if (_saving) return;
    final List<ScannedMedicineCandidate> selected = _candidates
        .where((ScannedMedicineCandidate c) => c.selected)
        .toList();
    if (selected.isEmpty) return;

    final int personId = ref.read(selectedPersonProvider);
    final List<Medicine> allMeds =
        ref.read(todayMedicinesProvider).value ?? const <Medicine>[];
    final List<Medicine> activeForPerson = allMeds
        .where((Medicine m) => m.personId == personId && m.status == 'active')
        .toList();
    setState(() {
      _saving = true;
      _frozenDuplicatesDuringSave =
          PrescriptionParser.detectDuplicateIngredients(
            candidates: _candidates,
            activeMedicines: activeForPerson,
            catalogEntries: _catalog,
          );
    });
    final MedicineLifecycleService lifecycle = ref.read(
      medicineLifecycleServiceProvider,
    );

    try {
      final List<MedicineSaveInput> batchInputs = <MedicineSaveInput>[
        for (final ScannedMedicineCandidate c in selected)
          MedicineSaveInput(
            personId: personId,
            name: c.name.trim().isEmpty ? 'Medicine' : c.name.trim(),
            strength: c.strength.trim(),
            genericName: c.genericName.trim(),
            colorHex: c.colorHex,
            shape: c.shape.name,
            doseAmount: c.doseAmount,
            unit: c.unit,
            isAsNeeded: c.isAsNeeded,
            instructions: c.instructions,
            stockCount: c.stockCount,
            timesHm: c.isAsNeeded
                ? const <String>[]
                : (c.timesHm.isEmpty ? const <String>['08:00'] : c.timesHm),
            ruleType: c.ruleType,
            courseDays: c.courseDays,
          ),
      ];
      // Single DB transaction + single dose horizon generation; defer notification
      // reconciliation to WeekTrayService.refillTray triggered right after.
      await lifecycle.saveMedicinesBatch(batchInputs, reconcile: false);

      ref.read(todayViewModeProvider.notifier).select(TodayViewMode.week);
      ref.read(weekRefillTriggerProvider.notifier).trigger();

      if (!mounted) return;
      final NavigatorState nav = Navigator.of(context, rootNavigator: true);
      final bool isModal = ModalRoute.of(context) is PopupRoute;
      if (isModal && nav.canPop()) {
        nav.pop(true);
      }
      context.go('/today');
    } finally {
      if (mounted) {
        setState(() {
          _saving = false;
          _frozenDuplicatesDuringSave = null;
        });
      }
    }
  }

  void _updateCandidate(
    String id,
    ScannedMedicineCandidate Function(ScannedMedicineCandidate current) updater,
  ) {
    setState(() {
      _candidates = _candidates
          .map((ScannedMedicineCandidate c) => c.id == id ? updater(c) : c)
          .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    final MediRemThemeTokens tokens = context.tokens;
    final bool reducedMotion = ref.watch(reducedMotionProvider);
    if (reducedMotion || _step != _ScanStep.viewfinder) {
      if (_beamController.isAnimating) {
        _beamController.stop();
      }
    } else if (!_beamController.isAnimating) {
      _beamController.repeat(reverse: true);
    }
    final double bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.only(bottom: bottomInset),
        child: Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.94,
          ),
          decoration: BoxDecoration(
            color: tokens.card,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(tokens.radiusTray),
            ),
            border: Border(
              top: BorderSide(color: tokens.line, width: tokens.borderWidth),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              const SizedBox(height: 10),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: tokens.lid,
                  borderRadius: BorderRadius.circular(tokens.radiusButton),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 10, 12, 6),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        _step == _ScanStep.review
                            ? _candidates.isEmpty
                                  ? 'No medicines found'
                                  : 'Found ${_candidates.length} ${_candidates.length == 1 ? 'medicine' : 'medicines'}'
                            : _step == _ScanStep.textEntry
                            ? 'Enter prescription text'
                            : 'Scan a prescription',
                        style: AppTypography.serifHeader(tokens),
                      ),
                    ),
                    Semantics(
                      button: true,
                      label: 'Close scan sheet',
                      child: IconButton(
                        constraints: const BoxConstraints(
                          minWidth: 44,
                          minHeight: 44,
                        ),
                        onPressed: () => Navigator.of(
                          context,
                          rootNavigator: true,
                        ).pop(false),
                        icon: Transform.rotate(
                          angle: math.pi / 4,
                          child: AppIcon(
                            AppIconType.plus,
                            size: 20,
                            color: tokens.ink,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Flexible(
                child: switch (_step) {
                  _ScanStep.viewfinder => _buildViewfinderBody(
                    tokens,
                    reducedMotion,
                  ),
                  _ScanStep.textEntry => _buildTextEntryBody(tokens),
                  _ScanStep.review => _buildReviewBody(tokens),
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildViewfinderBody(MediRemThemeTokens tokens, bool reducedMotion) {
    final double screenHeight = MediaQuery.of(context).size.height;
    final double viewfinderHeight = (screenHeight * 0.48).clamp(240.0, 500.0);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            'Processed on this device only. Nothing is uploaded or saved.',
            style: AppTypography.small(tokens),
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(tokens.radiusCard),
            child: Container(
              height: viewfinderHeight,
              decoration: BoxDecoration(
                color: MediRemThemeTokens.light.ink,
                borderRadius: BorderRadius.circular(tokens.radiusCard),
                border: Border.all(
                  color: tokens.line,
                  width: tokens.borderWidth,
                ),
              ),
              child: Stack(
                fit: StackFit.expand,
                children: <Widget>[
                  if (_cameraReady && _cameraController != null)
                    _buildFittedCameraPreview(_cameraController!)
                  else
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            AppIcon(
                              AppIconType.scan,
                              size: 32,
                              color: MediRemThemeTokens.light.on,
                            ),
                            const SizedBox(height: 10),
                            Text(
                              _permissionDenied
                                  ? 'Camera access was denied. Enable camera permission in settings or enter text below.'
                                  : _cameraUnavailable
                                  ? 'Camera preview unavailable here. You can type, paste, or try a sample prescription.'
                                  : 'Starting camera...',
                              textAlign: TextAlign.center,
                              style: AppTypography.small(
                                tokens,
                              ).copyWith(color: MediRemThemeTokens.light.on),
                            ),
                          ],
                        ),
                      ),
                    ),
                  _ViewfinderBrackets(color: tokens.mark),
                  if (!reducedMotion)
                    AnimatedBuilder(
                      animation: _beamController,
                      builder: (BuildContext context, _) {
                        return Align(
                          alignment: Alignment(
                            0,
                            -0.75 + (_beamController.value * 1.5),
                          ),
                          child: Container(
                            height: 2,
                            margin: const EdgeInsets.symmetric(horizontal: 24),
                            color: tokens.mark,
                          ),
                        );
                      },
                    )
                  else
                    Align(
                      alignment: Alignment.center,
                      child: Container(
                        height: 2,
                        margin: const EdgeInsets.symmetric(horizontal: 24),
                        color: tokens.mark,
                      ),
                    ),
                  Positioned(
                    left: 12,
                    right: 12,
                    bottom: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: MediRemThemeTokens.light.ink.withValues(
                          alpha: 0.82,
                        ),
                        borderRadius: BorderRadius.circular(
                          tokens.radiusCompartment,
                        ),
                      ),
                      child: Text(
                        'Reading handwriting and printed text...',
                        textAlign: TextAlign.center,
                        style: AppTypography.small(
                          tokens,
                        ).copyWith(color: MediRemThemeTokens.light.on),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (_statusMessage != null) ...<Widget>[
            const SizedBox(height: 10),
            Text(
              _statusMessage!,
              style: AppTypography.small(tokens).copyWith(color: tokens.soon),
            ),
          ],
          const SizedBox(height: 14),
          AppButton(
            text: _scanningFrame
                ? 'Reading...'
                : _cameraReady
                ? 'Scan now'
                : 'Type or paste text',
            isFullWidth: true,
            icon: AppIcon(AppIconType.scan, size: 18, color: tokens.on),
            onPressed: _scanningFrame ? null : _onScanNow,
          ),
          const SizedBox(height: 10),
          Row(
            children: <Widget>[
              if (_cameraReady)
                Expanded(
                  child: AppButton(
                    text: 'Type text',
                    variant: AppButtonVariant.soft,
                    onPressed: () {
                      unawaited(_stopCameraStream());
                      setState(() {
                        _step = _ScanStep.textEntry;
                        _statusMessage = null;
                      });
                    },
                  ),
                ),
              if (_cameraReady) const SizedBox(width: 8),
              if (_permissionDenied)
                Expanded(
                  child: AppButton(
                    text: 'Retry camera',
                    variant: AppButtonVariant.soft,
                    onPressed: _initCamera,
                  ),
                ),
              if (_permissionDenied) const SizedBox(width: 8),
              Expanded(
                child: AppButton(
                  text: 'Try sample',
                  variant: AppButtonVariant.soft,
                  onPressed: () => _parseAndOpenReview(_samplePrescription),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFittedCameraPreview(CameraController ctrl) {
    final Size? previewSize = ctrl.value.previewSize;
    if (previewSize == null) {
      return CameraPreview(ctrl);
    }
    return FittedBox(
      fit: BoxFit.cover,
      clipBehavior: Clip.hardEdge,
      child: SizedBox(
        width: previewSize.height,
        height: previewSize.width,
        child: CameraPreview(ctrl),
      ),
    );
  }

  Widget _buildTextEntryBody(MediRemThemeTokens tokens) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            'Paste or type lines from a prescription or medicine strip.',
            style: AppTypography.small(tokens),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _manualTextCtrl,
            maxLines: 6,
            minLines: 4,
            decoration: InputDecoration(
              hintText:
                  'Tab Dolo 650 mg 1-0-1 After food x 5 days\nCap Pan-D 1-0-0 Before breakfast',
              filled: true,
              fillColor: tokens.bg,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(tokens.radiusCompartment),
                borderSide: BorderSide(color: tokens.line),
              ),
            ),
            style: AppTypography.body(tokens),
          ),
          const SizedBox(height: 14),
          Row(
            children: <Widget>[
              Expanded(
                child: AppButton(
                  text: 'Back',
                  variant: AppButtonVariant.soft,
                  onPressed: () {
                    setState(() => _step = _ScanStep.viewfinder);
                    unawaited(_resumeCameraStream());
                  },
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 2,
                child: AppButton(
                  text: 'Read prescription',
                  onPressed: () => _parseAndOpenReview(_manualTextCtrl.text),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildReviewBody(MediRemThemeTokens tokens) {
    if (_candidates.isEmpty) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              'We could not match medicine lines from that text. Try scanning again or enter the lines manually.',
              style: AppTypography.body(tokens),
            ),
            const SizedBox(height: 16),
            Row(
              children: <Widget>[
                Expanded(
                  child: AppButton(
                    text: 'Type or paste',
                    variant: AppButtonVariant.soft,
                    onPressed: () =>
                        setState(() => _step = _ScanStep.textEntry),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: AppButton(
                    text: 'Scan again',
                    onPressed: () {
                      setState(() => _step = _ScanStep.viewfinder);
                      if (!_cameraReady &&
                          !widget.disableCamera &&
                          !_cameraUnavailable) {
                        unawaited(_initCamera());
                      } else {
                        unawaited(_resumeCameraStream());
                      }
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    }

    final int personId = ref.watch(selectedPersonProvider);
    final List<Medicine> allMeds =
        ref.watch(todayMedicinesProvider).value ?? const <Medicine>[];
    final List<Medicine> activeForPerson = allMeds
        .where((Medicine m) => m.personId == personId && m.status == 'active')
        .toList();
    final List<DuplicateIngredientWarning> duplicates =
        _frozenDuplicatesDuringSave ??
        PrescriptionParser.detectDuplicateIngredients(
          candidates: _candidates,
          activeMedicines: activeForPerson,
          catalogEntries: _catalog,
        );

    final UserSetting? settings = ref.watch(userSettingsStreamProvider).value;
    final TimeFormatPreference timePref = TimeFormatPreference.fromStorage(
      settings?.timeFormat,
    );
    final bool system24 = MediaQuery.of(context).alwaysUse24HourFormat;
    String formatHm(String hm) => TimeFormatter.formatHm(
      hm,
      preference: timePref,
      systemUses24Hour: system24,
    );

    final int selectedCount = _candidates
        .where((ScannedMedicineCandidate c) => c.selected)
        .length;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Check each one, then fill your tray.',
              style: AppTypography.small(tokens),
            ),
          ),
        ),
        Flexible(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                if (duplicates.isNotEmpty) ...<Widget>[
                  _DuplicateWarningCard(warnings: duplicates),
                  const SizedBox(height: 12),
                ],
                for (final ScannedMedicineCandidate c
                    in _candidates) ...<Widget>[
                  _ScannedCandidateCard(
                    candidate: c,
                    formatHm: formatHm,
                    expanded: _expandedEditorIds.contains(c.id),
                    slotChoices: _slotChoices,
                    onToggleSelect: () => _updateCandidate(
                      c.id,
                      (ScannedMedicineCandidate cur) =>
                          cur.copyWith(selected: !cur.selected),
                    ),
                    onToggleExpand: () => setState(() {
                      if (_expandedEditorIds.contains(c.id)) {
                        _expandedEditorIds.remove(c.id);
                      } else {
                        _expandedEditorIds.add(c.id);
                      }
                    }),
                    onChanged: (ScannedMedicineCandidate updated) =>
                        _updateCandidate(c.id, (_) => updated),
                  ),
                  const SizedBox(height: 10),
                ],
              ],
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
          decoration: BoxDecoration(
            color: tokens.card,
            border: Border(top: BorderSide(color: tokens.line, width: 1)),
          ),
          child: Row(
            children: <Widget>[
              Expanded(
                flex: 3,
                child: AppButton(
                  text: 'Cancel',
                  variant: AppButtonVariant.soft,
                  onPressed: _saving
                      ? null
                      : () => Navigator.of(
                          context,
                          rootNavigator: true,
                        ).pop(false),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 4,
                child: AppButton(
                  text: _saving ? 'Filling...' : 'Fill my tray',
                  onPressed: selectedCount > 0 && !_saving ? _fillTray : null,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ViewfinderBrackets extends StatelessWidget {
  const _ViewfinderBrackets({required this.color});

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

    // Top-left
    canvas.drawPath(
      Path()
        ..moveTo(pad, pad + arm)
        ..lineTo(pad, pad)
        ..lineTo(pad + arm, pad),
      paint,
    );
    // Top-right
    canvas.drawPath(
      Path()
        ..moveTo(size.width - pad - arm, pad)
        ..lineTo(size.width - pad, pad)
        ..lineTo(size.width - pad, pad + arm),
      paint,
    );
    // Bottom-left
    canvas.drawPath(
      Path()
        ..moveTo(pad, size.height - pad - arm)
        ..lineTo(pad, size.height - pad)
        ..lineTo(pad + arm, size.height - pad),
      paint,
    );
    // Bottom-right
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

class _DuplicateWarningCard extends StatelessWidget {
  const _DuplicateWarningCard({required this.warnings});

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

class _ScannedCandidateCard extends StatelessWidget {
  const _ScannedCandidateCard({
    required this.candidate,
    required this.formatHm,
    required this.expanded,
    required this.slotChoices,
    required this.onToggleSelect,
    required this.onToggleExpand,
    required this.onChanged,
  });

  final ScannedMedicineCandidate candidate;
  final String Function(String hm) formatHm;
  final bool expanded;
  final List<({String hm, String label})> slotChoices;
  final VoidCallback onToggleSelect;
  final VoidCallback onToggleExpand;
  final ValueChanged<ScannedMedicineCandidate> onChanged;

  Color _parseColor(String hex) {
    final String clean = hex.replaceFirst('#', '');
    final int? value = int.tryParse('FF$clean', radix: 16);
    return Color(value ?? 0xFFE65100);
  }

  StatusTag _confidenceTag() {
    switch (candidate.confidenceLevel) {
      case ScanConfidenceLevel.high:
        return const StatusTag.ok('High match');
      case ScanConfidenceLevel.medium:
        return const StatusTag.warn('Check details');
      case ScanConfidenceLevel.low:
        return const StatusTag.alert('Needs review');
    }
  }

  @override
  Widget build(BuildContext context) {
    final MediRemThemeTokens tokens = context.tokens;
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
    final String schedule = candidate.scheduleSummary(formatHm);
    final String subtitle = candidate.instructions.isNotEmpty
        ? '$schedule · ${candidate.instructions}'
        : schedule;

    return Container(
      padding: const EdgeInsets.all(12),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              Semantics(
                toggled: candidate.selected,
                label: 'Include ${candidate.name}',
                child: InkWell(
                  onTap: onToggleSelect,
                  borderRadius: BorderRadius.circular(tokens.radiusCompartment),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      minWidth: 44,
                      minHeight: 44,
                    ),
                    child: Center(
                      child: Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          color: candidate.selected ? tokens.ink : tokens.card,
                          borderRadius: BorderRadius.circular(7),
                          border: Border.all(
                            color: candidate.selected
                                ? tokens.ink
                                : tokens.line,
                            width: tokens.borderWidth,
                          ),
                        ),
                        child: candidate.selected
                            ? Center(
                                child: AppIcon(
                                  AppIconType.check,
                                  size: 14,
                                  color: tokens.on,
                                ),
                              )
                            : null,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 4),
              PillView.swatch(
                color: _parseColor(candidate.colorHex),
                shape: candidate.shape,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(titleText, style: AppTypography.bodyBold(tokens)),
                    const SizedBox(height: 2),
                    Text(subtitle, style: AppTypography.small(tokens)),
                    const SizedBox(height: 6),
                    _confidenceTag(),
                  ],
                ),
              ),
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
          if (expanded) ...<Widget>[
            const SizedBox(height: 12),
            Divider(color: tokens.line, height: 1),
            const SizedBox(height: 12),
            Row(
              children: <Widget>[
                Expanded(
                  flex: 2,
                  child: TextFormField(
                    initialValue: candidate.name,
                    decoration: InputDecoration(
                      labelText: 'Medicine name',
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
                        onChanged(candidate.copyWith(name: v)),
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
                  _TimeChoiceChip(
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
                    ScannedMedicineCandidate(
                      id: candidate.id,
                      name: candidate.name,
                      strength: candidate.strength,
                      genericName: candidate.genericName,
                      ingredients: candidate.ingredients,
                      colorHex: candidate.colorHex,
                      shape: candidate.shape,
                      doseAmount: candidate.doseAmount,
                      unit: candidate.unit,
                      timesHm: candidate.timesHm,
                      isAsNeeded: candidate.isAsNeeded,
                      ruleType: days != null && days > 0
                          ? 'courseDays'
                          : 'daily',
                      courseDays: days != null && days > 0 ? days : null,
                      instructions: candidate.instructions,
                      stockCount: candidate.stockCount,
                      confidence: candidate.confidence,
                      rawLine: candidate.rawLine,
                      selected: candidate.selected,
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

class _TimeChoiceChip extends StatelessWidget {
  const _TimeChoiceChip({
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
