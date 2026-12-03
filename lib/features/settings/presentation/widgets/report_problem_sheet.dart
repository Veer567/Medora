import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/platform/external_links.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/medirem_theme_tokens.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../data/notifications/notification_service.dart';

const List<String> kReportProblemCategories = <String>[
  'A reminder didn\'t ring',
  'Wrong time or wrong day',
  'The app crashed or froze',
  'Something looks wrong',
  'Something else',
];

class DiagnosticDeviceSummary {
  const DiagnosticDeviceSummary({
    required this.appVersionLine,
    required this.osLine,
    required this.deviceModel,
    required this.notificationsAllowed,
    required this.exactAlarmsAllowed,
    required this.batteryUnrestricted,
  });

  final String appVersionLine;
  final String osLine;
  final String deviceModel;
  final bool notificationsAllowed;
  final bool exactAlarmsAllowed;
  final bool batteryUnrestricted;

  String toPreviewLine() {
    final String notif = notificationsAllowed ? 'allowed' : 'not allowed';
    final String exact = exactAlarmsAllowed ? 'allowed' : 'not allowed';
    final String battery = batteryUnrestricted ? 'unrestricted' : 'optimised';
    return '$appVersionLine · $osLine · $deviceModel\n'
        'Notifications: $notif · Exact alarms: $exact · Battery: $battery';
  }
}

/// Abstracted diagnostics collector so tests never touch native channels.
abstract class DeviceDiagnosticsCollector {
  Future<DiagnosticDeviceSummary> collect();
}

class PlatformDiagnosticsCollector implements DeviceDiagnosticsCollector {
  PlatformDiagnosticsCollector(this._notifications);

  static const MethodChannel _channel = MethodChannel(
    'com.vir.medirem/platform_info',
  );

  final NotificationService _notifications;

  @override
  Future<DiagnosticDeviceSummary> collect() async {
    String versionLine = 'App 2.0.0 (1)';
    try {
      final PackageInfo pkg = await PackageInfo.fromPlatform();
      versionLine = 'App ${pkg.version} (${pkg.buildNumber})';
    } catch (_) {}

    String osLine = kIsWeb ? 'Web' : Platform.operatingSystem;
    String model = 'Device';
    try {
      final DeviceInfoPlugin info = DeviceInfoPlugin();
      if (!kIsWeb && Platform.isAndroid) {
        final AndroidDeviceInfo android = await info.androidInfo;
        osLine = 'Android ${android.version.release}';
        model = android.model;
      } else if (!kIsWeb && Platform.isIOS) {
        final IosDeviceInfo ios = await info.iosInfo;
        osLine = 'iOS ${ios.systemVersion}';
        model = ios.utsname.machine;
      }
    } catch (_) {}

    bool notifAllowed = true;
    bool exactAllowed = false;
    try {
      notifAllowed = await _notifications.areNotificationsEnabled();
      exactAllowed = await _notifications.canScheduleExact();
    } catch (_) {}

    bool batteryOk = true;
    if (!kIsWeb && Platform.isAndroid) {
      try {
        batteryOk =
            await _channel.invokeMethod<bool>(
              'isIgnoringBatteryOptimizations',
            ) ??
            false;
      } catch (_) {
        batteryOk = false;
      }
    }

    return DiagnosticDeviceSummary(
      appVersionLine: versionLine,
      osLine: osLine,
      deviceModel: model,
      notificationsAllowed: notifAllowed,
      exactAlarmsAllowed: exactAllowed,
      batteryUnrestricted: batteryOk,
    );
  }
}

final deviceDiagnosticsCollectorProvider = Provider<DeviceDiagnosticsCollector>(
  (Ref ref) {
    return PlatformDiagnosticsCollector(ref.watch(notificationServiceProvider));
  },
);

/// Report a problem sheet (MEDIREM_SPEC.md §3.18):
/// Category picker, 10..1000 char description, transparent non-PII device-info
/// preview, and launches the user's email app (never sends silently).
Future<void> showReportProblemSheet(BuildContext context, WidgetRef ref) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (BuildContext ctx) => _ReportProblemSheetBody(ref: ref),
  );
}

class _ReportProblemSheetBody extends StatefulWidget {
  const _ReportProblemSheetBody({required this.ref});

  final WidgetRef ref;

  @override
  State<_ReportProblemSheetBody> createState() =>
      _ReportProblemSheetBodyState();
}

class _ReportProblemSheetBodyState extends State<_ReportProblemSheetBody> {
  final TextEditingController _descCtrl = TextEditingController();
  int _selectedCategory = -1;
  bool _includeDeviceInfo = true;
  String? _error;
  DiagnosticDeviceSummary? _summary;

  @override
  void initState() {
    super.initState();
    _loadDiagnostics();
  }

  Future<void> _loadDiagnostics() async {
    final DiagnosticDeviceSummary summary = await widget.ref
        .read(deviceDiagnosticsCollectorProvider)
        .collect();
    if (mounted) {
      setState(() => _summary = summary);
    }
  }

  @override
  void dispose() {
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (_selectedCategory < 0) {
      setState(() => _error = 'Pick what went wrong');
      return;
    }
    final String text = _descCtrl.text.trim();
    if (text.length < 10) {
      setState(() => _error = 'Tell us a little more (10 characters or more)');
      return;
    }
    final String category = kReportProblemCategories[_selectedCategory];
    final StringBuffer body = StringBuffer()
      ..writeln('Category: $category')
      ..writeln()
      ..writeln(text);
    if (_includeDeviceInfo && _summary != null) {
      body
        ..writeln()
        ..writeln('--- Device info ---')
        ..writeln(_summary!.toPreviewLine());
    }

    final bool launched = await composeEmail(
      links: widget.ref.read(externalLinksGatewayProvider),
      toEmail: AppConstants.supportEmail,
      subject: 'MediRem problem: $category',
      body: body.toString(),
    );
    if (!mounted) return;
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text(
            launched
                ? 'Your email app opens with this report, ready to send'
                : 'No email app found. Send details to ${AppConstants.supportEmail}.',
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        20,
        20,
        20,
        20 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text('Report a problem', style: AppTypography.serifHeader(tokens)),
          const SizedBox(height: 6),
          Text(
            'Tell us what went wrong. Nothing is sent until you press the button in your email app, and you see everything first.',
            style: AppTypography.small(tokens),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              for (int i = 0; i < kReportProblemCategories.length; i++)
                InkWell(
                  onTap: () => setState(() {
                    _selectedCategory = i;
                    _error = null;
                  }),
                  borderRadius: BorderRadius.circular(tokens.radiusButton),
                  child: Container(
                    constraints: const BoxConstraints(minHeight: 44),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: tokens.card,
                      borderRadius: BorderRadius.circular(tokens.radiusButton),
                      border: Border.all(
                        color: _selectedCategory == i
                            ? tokens.ink
                            : tokens.line,
                        width: _selectedCategory == i
                            ? tokens.selectedBorderWidth
                            : tokens.borderWidth,
                      ),
                    ),
                    child: Text(
                      kReportProblemCategories[i],
                      style: AppTypography.smallBold(tokens),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _descCtrl,
            maxLength: 1000,
            maxLines: 4,
            style: AppTypography.body(tokens),
            onChanged: (_) => setState(() => _error = null),
            decoration: InputDecoration(
              hintText: 'What happened? What did you expect?',
              errorText: _error,
              filled: true,
              fillColor: tokens.card,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(tokens.radiusCompartment),
              ),
            ),
          ),
          const SizedBox(height: 6),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(
              'Include device info',
              style: AppTypography.bodyBold(tokens),
            ),
            value: _includeDeviceInfo,
            onChanged: (bool v) => setState(() => _includeDeviceInfo = v),
          ),
          if (_includeDeviceInfo) ...<Widget>[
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
                _summary?.toPreviewLine() ?? 'Checking device details...',
                style: AppTypography.small(tokens),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Never included: medicine names, people, doses or history.',
              style: AppTypography.small(tokens),
            ),
          ],
          const SizedBox(height: 16),
          Row(
            children: <Widget>[
              Expanded(
                child: AppButton(text: 'Review and send', onPressed: _send),
              ),
              const SizedBox(width: 10),
              AppButton(
                text: 'Cancel',
                variant: AppButtonVariant.soft,
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
