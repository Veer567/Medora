import 'dart:async';
import 'dart:io' show Platform;
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/formatting/time_formatter.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/medirem_theme_tokens.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_icons.dart';
import '../../../../data/database/app_database.dart';
import '../../../../data/repositories/medicine_lifecycle_service.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../medicines/data/indian_medicine_catalog.dart';
import '../../../pharmacies/presentation/widgets/nearby_pharmacies_l10n.dart';
import '../../../today/application/today_providers.dart';
import '../../../week/application/week_providers.dart';
import '../../data/handwriting_ai_gateway.dart';
import '../../data/ocr_service.dart';
import '../../data/prescription_parser.dart';
import '../../data/prescription_triage.dart';
import '../../data/scan_image_processor.dart';
import 'scan_review_widgets.dart';

enum _ScanStep {
  viewfinder,
  cropper,
  triage,
  consent,
  aiUnavailable,
  typeSearch,
  review,
}

/// Opens the Phase 9 Scan v2 modal bottom sheet over the root navigator so the
/// raised bottom-nav Scan capsule never overlaps it.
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
  static const String _samplePrintedPrescription = '''
Rx
1. Tab Dolo 650 mg  1-0-1  After food x 5 days
2. Cap Pan-D  1-0-0  Before breakfast x 7 days
3. Tab Azithral 500 mg  OD x 3 days
''';

  static const String _sampleHandwrittenOcr =
      'Dr Verma clinic notes monday morning please check ? ?? '
      'rx scribble xyz123 take warm water evening';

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

  final TextEditingController _searchCtrl = TextEditingController();
  final TextEditingController _pasteCtrl = TextEditingController();

  _ScanStep _step = _ScanStep.viewfinder;
  CameraController? _cameraController;
  CameraDescription? _cameraDesc;
  bool _cameraReady = false;
  bool _cameraUnavailable = false;
  bool _permissionDenied = false;
  bool _scanningFrame = false;
  bool _saving = false;
  String? _statusMessage;

  CameraImage? _latestCameraImage;
  ScanRawFrame? _capturedFrame;
  ProcessedScanImage? _processedPreview;
  ScanCropRect _cropRect = const ScanCropRect();
  bool _enhanceContrast = true;

  TriageAssessment? _lastTriage;
  String? _editingCandidateId;
  bool _showPasteLines = false;
  List<DuplicateIngredientWarning>? _frozenDuplicatesDuringSave;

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
      _parseTextAndOpenReview(widget.initialOcrText!);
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
    _latestCameraImage = image;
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

  void _clearInMemoryImages() {
    _capturedFrame?.wipe();
    _capturedFrame = null;
    _processedPreview?.dispose();
    _processedPreview = null;
    for (final ScannedMedicineCandidate c in _candidates) {
      final Uint8List? snip = c.snippetPngBytes;
      if (snip != null && snip.isNotEmpty) {
        snip.fillRange(0, snip.length, 0);
      }
    }
  }

  @override
  void dispose() {
    _beamController.dispose();
    _searchCtrl.dispose();
    _pasteCtrl.dispose();
    _clearInMemoryImages();
    final CameraController? ctrl = _cameraController;
    _cameraController = null;
    if (ctrl != null) {
      unawaited(ctrl.dispose());
    }
    super.dispose();
  }

  Future<void> _captureToCropper() async {
    if (_scanningFrame) return;
    final CameraImage? frame = _latestCameraImage;
    final CameraDescription? desc = _cameraDesc;
    if (frame == null || desc == null) {
      setState(() {
        _step = _ScanStep.typeSearch;
        _statusMessage = null;
      });
      return;
    }

    setState(() {
      _scanningFrame = true;
      _statusMessage = null;
    });

    try {
      await _stopCameraStream();
      final ScanRawFrame? decoded = ScanImageProcessor.frameFromCameraImage(
        frame,
        sensorOrientation: desc.sensorOrientation,
      );
      if (decoded == null) {
        if (mounted) {
          setState(() => _step = _ScanStep.typeSearch);
        }
        return;
      }
      _capturedFrame?.wipe();
      _capturedFrame = decoded;
      _cropRect = const ScanCropRect();
      await _rebuildProcessedPreview();
      if (!mounted) return;
      setState(() {
        _step = _ScanStep.cropper;
      });
    } finally {
      if (mounted) {
        setState(() => _scanningFrame = false);
      }
    }
  }

  Future<void> _rebuildProcessedPreview() async {
    final ScanRawFrame? raw = _capturedFrame;
    if (raw == null) return;
    final ProcessedScanImage next = await ScanImageProcessor.preprocessRgba(
      raw,
      cropRect: _cropRect,
      grayscaleEnhance: _enhanceContrast,
    );
    _processedPreview?.dispose();
    _processedPreview = next;
  }

  Future<void> _readCroppedPhoto() async {
    final ProcessedScanImage? preview = _processedPreview;
    if (preview == null || _scanningFrame) return;

    setState(() {
      _scanningFrame = true;
      _statusMessage = null;
    });

    try {
      final ByteData? rgbaData = await preview.uiImage.toByteData();
      if (rgbaData == null) return;
      final Uint8List rgba = rgbaData.buffer.asUint8List();
      final Uint8List bgra = Uint8List(rgba.length);
      for (int i = 0; i + 3 < rgba.length; i += 4) {
        bgra[i] = rgba[i + 2];
        bgra[i + 1] = rgba[i + 1];
        bgra[i + 2] = rgba[i];
        bgra[i + 3] = rgba[i + 3];
      }

      final OcrRecognitionResult ocr = await ref
          .read(ocrGatewayProvider)
          .recognizeBgraBytes(
            bgraBytes: bgra,
            width: preview.width,
            height: preview.height,
          );
      bgra.fillRange(0, bgra.length, 0);

      if (!mounted) return;

      final TriageAssessment triage = PrescriptionTriage.evaluate(
        ocr.fullText,
        catalog: _catalog,
        lineConfidences: ocr.lines
            .map((OcrTextLine l) => l.confidence)
            .toList(growable: false),
      );

      final List<ScannedMedicineCandidate> parsed =
          PrescriptionParser.parseOcrLines(ocr.lines, catalogEntries: _catalog);

      // Attach cropped line snippets strictly in memory.
      final List<ScannedMedicineCandidate> withSnippets =
          <ScannedMedicineCandidate>[];
      for (final ScannedMedicineCandidate cand in parsed) {
        Uint8List? snippet;
        if (cand.boundingBox != null) {
          snippet = await ScanImageProcessor.extractLineSnippetPng(
            preview.uiImage,
            cand.boundingBox!,
          );
        }
        withSnippets.add(cand.copyWith(snippetPngBytes: snippet));
      }

      if (!mounted) return;
      if (triage.isLikelyHandwritten && withSnippets.isEmpty) {
        setState(() {
          _lastTriage = triage;
          _step = _ScanStep.triage;
        });
        return;
      }

      if (triage.isLikelyHandwritten) {
        setState(() {
          _candidates = withSnippets;
          _lastTriage = triage;
          _step = _ScanStep.triage;
        });
        return;
      }

      _applyCandidates(withSnippets);
    } finally {
      if (mounted) {
        setState(() => _scanningFrame = false);
      }
    }
  }

  void _runSampleScan({required bool handwritten}) {
    unawaited(_stopCameraStream());
    if (handwritten) {
      final TriageAssessment triage = PrescriptionTriage.evaluate(
        _sampleHandwrittenOcr,
        catalog: _catalog,
      );
      setState(() {
        _lastTriage = triage;
        _step = _ScanStep.triage;
      });
      return;
    }
    _parseTextAndOpenReview(_samplePrintedPrescription);
  }

  void _parseTextAndOpenReview(String rawText) {
    final List<ScannedMedicineCandidate> parsed =
        PrescriptionParser.parseOcrText(rawText, catalogEntries: _catalog);
    _applyCandidates(parsed);
  }

  void _applyCandidates(List<ScannedMedicineCandidate> parsed) {
    unawaited(_stopCameraStream());
    final Set<String> autoExpand = <String>{
      for (final ScannedMedicineCandidate c in parsed)
        if (c.status == ScanLineStatus.couldntRead) c.id,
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

  void _onReadWithAiPressed() {
    final bool askEveryTime =
        ref.read(userSettingsStreamProvider).value?.scanAskBeforeUpload ?? true;
    if (askEveryTime) {
      setState(() => _step = _ScanStep.consent);
    } else {
      unawaited(
        _invokeAiWithConsent(
          ScanUploadConsent(
            granted: true,
            grantedAtUtc: DateTime.now().toUtc(),
          ),
        ),
      );
    }
  }

  Future<void> _invokeAiWithConsent(ScanUploadConsent consent) async {
    final Uint8List croppedBytes = _processedPreview?.pngBytes ?? Uint8List(0);
    final AiScanParseResult result = await ref
        .read(handwritingAiGatewayProvider)
        .readHandwriting(croppedPngBytes: croppedBytes, consent: consent);
    if (!mounted) return;
    if (!result.isAvailable) {
      setState(() => _step = _ScanStep.aiUnavailable);
      return;
    }
    if (result.lines.isEmpty) {
      setState(() {
        _statusMessage = result.errorMessage;
        _step = _ScanStep.typeSearch;
      });
    }
  }

  void _openTypeSearch({String? editingCandidateId}) {
    unawaited(_stopCameraStream());
    _editingCandidateId = editingCandidateId;
    _searchCtrl.clear();
    _showPasteLines = false;
    setState(() {
      _step = _ScanStep.typeSearch;
      _statusMessage = null;
    });
  }

  void _pickTypedMedicine(String rawName) {
    final String sanitized = PrescriptionParser.sanitizeTypedMedicineName(
      rawName,
    );
    if (sanitized.isEmpty) return;

    final int editIdx = _editingCandidateId == null
        ? -1
        : _candidates.indexWhere(
            (ScannedMedicineCandidate c) => c.id == _editingCandidateId,
          );
    final ScannedMedicineCandidate built =
        PrescriptionParser.buildTypedCandidate(
          sanitized,
          catalogEntries: _catalog,
          existingSnippet: editIdx >= 0
              ? _candidates[editIdx].snippetPngBytes
              : null,
          rawLine: editIdx >= 0 ? _candidates[editIdx].rawLine : sanitized,
          colorSeed: editIdx >= 0 ? editIdx : _candidates.length,
        );

    setState(() {
      if (editIdx >= 0) {
        final ScannedMedicineCandidate prev = _candidates[editIdx];
        _candidates[editIdx] = built.copyWith(
          timesHm: prev.timesHm,
          isAsNeeded: prev.isAsNeeded,
          ruleType: prev.ruleType,
          courseDays: prev.courseDays,
          instructions: prev.instructions,
          doseAmount: prev.doseAmount,
          unit: prev.unit,
          shape: prev.shape,
        );
      } else {
        _candidates = <ScannedMedicineCandidate>[..._candidates, built];
      }
      _editingCandidateId = null;
      _step = _ScanStep.review;
    });
  }

  Future<void> _fillTray() async {
    if (_saving) return;
    // Enforce Spec §3.28: an unticked line is NEVER added.
    final List<ScannedMedicineCandidate> readyToAdd = _candidates
        .where((ScannedMedicineCandidate c) => c.isReadyToAdd)
        .toList();
    if (readyToAdd.isEmpty) return;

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
        for (final ScannedMedicineCandidate c in readyToAdd)
          MedicineSaveInput(
            personId: personId,
            name: c.name.trim(),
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
      await lifecycle.saveMedicinesBatch(batchInputs, reconcile: false);

      ref.read(todayViewModeProvider.notifier).select(TodayViewMode.week);
      ref.read(weekRefillTriggerProvider.notifier).trigger();

      if (!mounted) return;
      final NavigatorState nav = Navigator.of(context, rootNavigator: true);
      final bool isModal = ModalRoute.of(context) is PopupRoute;
      if (isModal && nav.canPop()) {
        nav.pop(true);
      }
      GoRouter.maybeOf(context)?.go('/today');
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

  void _selectCandidateName(String id, int candIndex) {
    _updateCandidate(id, (ScannedMedicineCandidate cur) {
      if (candIndex < 0 || candIndex >= cur.candidateNames.length) {
        return cur;
      }
      final String pickedName = cur.candidateNames[candIndex];
      final IndianMedicineEntry? entry = IndianMedicineCatalog.matchFromEntries(
        _catalog,
        pickedName,
      );
      final String norm = IndianMedicineCatalog.normalize(pickedName);
      return cur.copyWith(
        name: pickedName,
        genericName: entry?.genericName ?? pickedName,
        ingredients: entry?.ingredients ?? <String>[norm],
        selectedCandidateIndex: candIndex,
        // Changing candidate requires re-ticking "I checked this".
        selected: false,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final MediRemThemeTokens tokens = context.tokens;
    final AppLocalizations l10n = pharmacyL10n(context);
    final bool reducedMotion = ref.watch(reducedMotionProvider);
    if (reducedMotion || _step != _ScanStep.viewfinder) {
      if (_beamController.isAnimating) {
        _beamController.stop();
      }
    } else if (!_beamController.isAnimating) {
      _beamController.repeat(reverse: true);
    }
    final double bottomInset = MediaQuery.of(context).viewInsets.bottom;

    final String headerTitle = switch (_step) {
      _ScanStep.viewfinder => l10n.scanSheetTitle,
      _ScanStep.cropper => l10n.scanCropTitle,
      _ScanStep.triage => l10n.scanTriageTitle,
      _ScanStep.consent => l10n.scanConsentTitle,
      _ScanStep.aiUnavailable => l10n.scanAiUnavailableTitle,
      _ScanStep.typeSearch => l10n.scanTypeTitle,
      _ScanStep.review =>
        _candidates.isEmpty ? l10n.scanReviewNoMeds : l10n.scanReviewTitle,
    };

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
                        headerTitle,
                        style: AppTypography.serifHeader(tokens),
                      ),
                    ),
                    Semantics(
                      button: true,
                      label: l10n.scanCloseLabel,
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
                    l10n,
                    reducedMotion,
                  ),
                  _ScanStep.cropper => _buildCropperBody(tokens, l10n),
                  _ScanStep.triage => _buildTriageBody(tokens, l10n),
                  _ScanStep.consent => _buildConsentBody(tokens, l10n),
                  _ScanStep.aiUnavailable => _buildAiUnavailableBody(
                    tokens,
                    l10n,
                  ),
                  _ScanStep.typeSearch => _buildTypeSearchBody(tokens, l10n),
                  _ScanStep.review => _buildReviewBody(tokens, l10n),
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildViewfinderBody(
    MediRemThemeTokens tokens,
    AppLocalizations l10n,
    bool reducedMotion,
  ) {
    final double screenHeight = MediaQuery.of(context).size.height;
    final double viewfinderHeight = (screenHeight * 0.42).clamp(210.0, 440.0);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(l10n.scanPrivacyOnDevice, style: AppTypography.small(tokens)),
          const SizedBox(height: 10),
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
                                  ? l10n.scanCameraDenied
                                  : _cameraUnavailable
                                  ? l10n.scanCameraUnavailable
                                  : l10n.scanStartingCamera,
                              textAlign: TextAlign.center,
                              style: AppTypography.small(
                                tokens,
                              ).copyWith(color: MediRemThemeTokens.light.on),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ViewfinderBrackets(color: tokens.mark),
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
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(l10n.scanCaptureTips, style: AppTypography.small(tokens)),
          if (_statusMessage != null) ...<Widget>[
            const SizedBox(height: 8),
            Text(
              _statusMessage!,
              style: AppTypography.small(tokens).copyWith(color: tokens.soon),
            ),
          ],
          const SizedBox(height: 14),
          if (_cameraReady) ...<Widget>[
            AppButton(
              text: l10n.scanCaptureAndCrop,
              isFullWidth: true,
              icon: AppIcon(AppIconType.scan, size: 18, color: tokens.on),
              onPressed: _scanningFrame ? null : _captureToCropper,
            ),
            const SizedBox(height: 10),
          ],
          Row(
            children: <Widget>[
              Expanded(
                child: AppButton(
                  text: l10n.scanTryPrinted,
                  variant: AppButtonVariant.soft,
                  onPressed: () => _runSampleScan(handwritten: false),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: AppButton(
                  text: l10n.scanTryHandwritten,
                  variant: AppButtonVariant.soft,
                  onPressed: () => _runSampleScan(handwritten: true),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: <Widget>[
              if (_permissionDenied) ...<Widget>[
                Expanded(
                  child: AppButton(
                    text: l10n.scanRetryCamera,
                    variant: AppButtonVariant.soft,
                    onPressed: _initCamera,
                  ),
                ),
                const SizedBox(width: 8),
              ],
              Expanded(
                child: AppButton(
                  text: l10n.scanTypeInstead,
                  variant: AppButtonVariant.soft,
                  onPressed: () => _openTypeSearch(),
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

  Widget _buildCropperBody(MediRemThemeTokens tokens, AppLocalizations l10n) {
    final ProcessedScanImage? preview = _processedPreview;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(l10n.scanCropHint, style: AppTypography.small(tokens)),
          const SizedBox(height: 10),
          if (preview != null && preview.pngBytes.isNotEmpty)
            ClipRRect(
              borderRadius: BorderRadius.circular(tokens.radiusCard),
              child: Container(
                height: 220,
                decoration: BoxDecoration(
                  color: tokens.bg,
                  borderRadius: BorderRadius.circular(tokens.radiusCard),
                  border: Border.all(
                    color: tokens.line,
                    width: tokens.borderWidth,
                  ),
                ),
                child: Image.memory(
                  preview.pngBytes,
                  fit: BoxFit.contain,
                  gaplessPlayback: true,
                ),
              ),
            ),
          const SizedBox(height: 10),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(
              l10n.scanEnhanceToggle,
              style: AppTypography.body(tokens),
            ),
            value: _enhanceContrast,
            onChanged: (bool v) async {
              setState(() => _enhanceContrast = v);
              await _rebuildProcessedPreview();
              if (mounted) setState(() {});
            },
          ),
          Row(
            children: <Widget>[
              Text('Top', style: AppTypography.small(tokens)),
              Expanded(
                child: Slider(
                  value: _cropRect.top,
                  min: 0.0,
                  max: (_cropRect.bottom - 0.12).clamp(0.0, 0.85),
                  onChanged: (double v) async {
                    setState(() {
                      _cropRect = _cropRect.copyWith(top: v);
                    });
                    await _rebuildProcessedPreview();
                    if (mounted) setState(() {});
                  },
                ),
              ),
              Text('Bottom', style: AppTypography.small(tokens)),
              Expanded(
                child: Slider(
                  value: _cropRect.bottom,
                  min: (_cropRect.top + 0.12).clamp(0.15, 1.0),
                  max: 1.0,
                  onChanged: (double v) async {
                    setState(() {
                      _cropRect = _cropRect.copyWith(bottom: v);
                    });
                    await _rebuildProcessedPreview();
                    if (mounted) setState(() {});
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: <Widget>[
              Expanded(
                child: AppButton(
                  text: l10n.actionBack,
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
                  text: l10n.scanReadCropped,
                  onPressed: _scanningFrame ? null : _readCroppedPhoto,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTriageBody(MediRemThemeTokens tokens, AppLocalizations l10n) {
    final TriageAssessment triage =
        _lastTriage ??
        const TriageAssessment(
          isLikelyHandwritten: true,
          matchedWords: 0,
          totalWords: 1,
          matchRatio: 0.0,
        );
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            l10n.scanTriageBody(triage.matchedWords, triage.totalWords),
            style: AppTypography.body(tokens).copyWith(color: tokens.mute),
          ),
          const SizedBox(height: 14),
          _InfoChoiceCard(
            title: l10n.scanTriageReadAiTitle,
            body: l10n.scanTriageReadAiSub,
          ),
          const SizedBox(height: 10),
          _InfoChoiceCard(
            title: l10n.scanTriageTypeTitle,
            body: l10n.scanTriageTypeSub,
          ),
          const SizedBox(height: 16),
          Row(
            children: <Widget>[
              Expanded(
                child: AppButton(
                  text: l10n.scanTriageReadAiButton,
                  onPressed: _onReadWithAiPressed,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: AppButton(
                  text: l10n.scanTriageTypeButton,
                  variant: AppButtonVariant.soft,
                  onPressed: () => _openTypeSearch(),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          AppButton(
            text: l10n.easyWizardCancel,
            variant: AppButtonVariant.soft,
            isFullWidth: true,
            onPressed: () =>
                Navigator.of(context, rootNavigator: true).pop(false),
          ),
        ],
      ),
    );
  }

  Widget _buildConsentBody(MediRemThemeTokens tokens, AppLocalizations l10n) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          for (final String bullet in <String>[
            l10n.scanConsentBullet1,
            l10n.scanConsentBullet2,
            l10n.scanConsentBullet3,
            l10n.scanConsentBullet4,
          ])
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text('• ', style: AppTypography.bodyBold(tokens)),
                  Expanded(
                    child: Text(bullet, style: AppTypography.body(tokens)),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 14),
          Row(
            children: <Widget>[
              Expanded(
                child: AppButton(
                  text: l10n.scanConsentSend,
                  onPressed: () => _invokeAiWithConsent(
                    ScanUploadConsent(
                      granted: true,
                      grantedAtUtc: DateTime.now().toUtc(),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: AppButton(
                  text: l10n.scanConsentDontSend,
                  variant: AppButtonVariant.soft,
                  onPressed: () => setState(() => _step = _ScanStep.triage),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAiUnavailableBody(
    MediRemThemeTokens tokens,
    AppLocalizations l10n,
  ) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(l10n.scanAiUnavailableBody, style: AppTypography.body(tokens)),
          const SizedBox(height: 16),
          Row(
            children: <Widget>[
              Expanded(
                child: AppButton(
                  text: l10n.actionBack,
                  variant: AppButtonVariant.soft,
                  onPressed: () => setState(() => _step = _ScanStep.triage),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 2,
                child: AppButton(
                  text: l10n.scanTriageTypeButton,
                  onPressed: () => _openTypeSearch(),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTypeSearchBody(
    MediRemThemeTokens tokens,
    AppLocalizations l10n,
  ) {
    final String querySanitized = PrescriptionParser.sanitizeTypedMedicineName(
      _searchCtrl.text,
    );
    final List<IndianMedicineEntry> suggestions =
        IndianMedicineCatalog.searchEntries(_catalog, querySanitized, limit: 6);
    final bool hasExactMatch = suggestions.any(
      (IndianMedicineEntry e) =>
          e.brand.toLowerCase() == querySanitized.toLowerCase(),
    );

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(l10n.scanTypeSub, style: AppTypography.small(tokens)),
          const SizedBox(height: 10),
          TextField(
            controller: _searchCtrl,
            maxLength: PrescriptionParser.maxTypedNameLength,
            decoration: InputDecoration(
              hintText: l10n.scanTypeSearchHint,
              counterText: '',
              filled: true,
              fillColor: tokens.bg,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(tokens.radiusCompartment),
                borderSide: BorderSide(color: tokens.line),
              ),
            ),
            style: AppTypography.body(tokens),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 10),
          for (final IndianMedicineEntry entry in suggestions) ...<Widget>[
            _SuggestionRow(
              label: entry.brand,
              subtitle: entry.genericName,
              onTap: () => _pickTypedMedicine(entry.brand),
            ),
            const SizedBox(height: 6),
          ],
          if (querySanitized.isNotEmpty && !hasExactMatch) ...<Widget>[
            _SuggestionRow(
              label: l10n.scanUseAsTyped(querySanitized),
              onTap: () => _pickTypedMedicine(querySanitized),
            ),
            const SizedBox(height: 6),
          ],
          TextButton(
            style: TextButton.styleFrom(
              minimumSize: const Size(44, 44),
              alignment: Alignment.centerLeft,
              foregroundColor: tokens.ink,
            ),
            onPressed: () => setState(() => _showPasteLines = !_showPasteLines),
            child: Text(
              l10n.scanPasteLinesToggle,
              style: AppTypography.smallBold(
                tokens,
              ).copyWith(decoration: TextDecoration.underline),
            ),
          ),
          if (_showPasteLines) ...<Widget>[
            TextField(
              controller: _pasteCtrl,
              maxLines: 4,
              minLines: 3,
              decoration: InputDecoration(
                hintText: 'Tab Telma 40 mg 1-0-0 x 10 days',
                filled: true,
                fillColor: tokens.bg,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(tokens.radiusCompartment),
                ),
              ),
              style: AppTypography.body(tokens),
            ),
            const SizedBox(height: 10),
            AppButton(
              text: l10n.scanReadPrescription,
              isFullWidth: true,
              onPressed: () => _parseTextAndOpenReview(_pasteCtrl.text),
            ),
            const SizedBox(height: 10),
          ],
          AppButton(
            text: l10n.actionBack,
            variant: AppButtonVariant.soft,
            isFullWidth: true,
            onPressed: () {
              setState(() {
                _step = _candidates.isNotEmpty
                    ? _ScanStep.review
                    : _ScanStep.viewfinder;
              });
              if (_step == _ScanStep.viewfinder) {
                unawaited(_resumeCameraStream());
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildReviewBody(MediRemThemeTokens tokens, AppLocalizations l10n) {
    if (_candidates.isEmpty) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(l10n.scanReviewEmptyBody, style: AppTypography.body(tokens)),
            const SizedBox(height: 16),
            Row(
              children: <Widget>[
                Expanded(
                  child: AppButton(
                    text: l10n.scanTypeInstead,
                    variant: AppButtonVariant.soft,
                    onPressed: () => _openTypeSearch(),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: AppButton(
                    text: l10n.scanScanAgain,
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

    final int checkedCount = _candidates
        .where((ScannedMedicineCandidate c) => c.isReadyToAdd)
        .length;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(
              l10n.scanReviewWarning,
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
                  ScanDuplicateWarningCard(warnings: duplicates),
                  const SizedBox(height: 12),
                ],
                for (final ScannedMedicineCandidate c
                    in _candidates) ...<Widget>[
                  ScanCandidateCard(
                    candidate: c,
                    catalog: _catalog,
                    formatHm: formatHm,
                    expanded: _expandedEditorIds.contains(c.id),
                    slotChoices: _slotChoices,
                    onSelectCandidateName: (int j) =>
                        _selectCandidateName(c.id, j),
                    onTypeName: () => _openTypeSearch(editingCandidateId: c.id),
                    onToggleChecked: () => _updateCandidate(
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
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              AppButton(
                text: _saving
                    ? '...'
                    : checkedCount == 0
                    ? l10n.scanTickLinesPrompt
                    : l10n.scanAddNMedicines(checkedCount),
                isFullWidth: true,
                onPressed: checkedCount > 0 && !_saving ? _fillTray : null,
              ),
              const SizedBox(height: 8),
              Row(
                children: <Widget>[
                  Expanded(
                    child: AppButton(
                      text: l10n.scanPlusTypeOne,
                      variant: AppButtonVariant.soft,
                      onPressed: _saving ? null : () => _openTypeSearch(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: AppButton(
                      text: l10n.easyWizardCancel,
                      variant: AppButtonVariant.soft,
                      onPressed: _saving
                          ? null
                          : () => Navigator.of(
                              context,
                              rootNavigator: true,
                            ).pop(false),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _InfoChoiceCard extends StatelessWidget {
  const _InfoChoiceCard({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final MediRemThemeTokens tokens = context.tokens;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: tokens.bg,
        borderRadius: BorderRadius.circular(tokens.radiusCard),
        border: Border.all(color: tokens.line, width: tokens.borderWidth),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(title, style: AppTypography.bodyBold(tokens)),
          const SizedBox(height: 4),
          Text(body, style: AppTypography.small(tokens)),
        ],
      ),
    );
  }
}

class _SuggestionRow extends StatelessWidget {
  const _SuggestionRow({
    required this.label,
    this.subtitle,
    required this.onTap,
  });

  final String label;
  final String? subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final MediRemThemeTokens tokens = context.tokens;
    return Semantics(
      button: true,
      label: label,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(tokens.radiusCompartment),
        child: Container(
          constraints: const BoxConstraints(minHeight: 48),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: tokens.bg,
            borderRadius: BorderRadius.circular(tokens.radiusCompartment),
            border: Border.all(color: tokens.line, width: tokens.borderWidth),
          ),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(label, style: AppTypography.bodyBold(tokens)),
                    if (subtitle != null && subtitle!.isNotEmpty)
                      Text(subtitle!, style: AppTypography.small(tokens)),
                  ],
                ),
              ),
              AppIcon(AppIconType.chevron, size: 18, color: tokens.mute),
            ],
          ),
        ),
      ),
    );
  }
}
