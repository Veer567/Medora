import 'dart:convert';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../core/formatting/time_formatter.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/medirem_theme_tokens.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../data/notifications/notification_service.dart';
import '../../../../data/repositories/settings_repository.dart';
import '../../../../data/repositories/slot_calculator.dart';
import '../../../../data/security/backup_service.dart';
import '../../../today/application/today_providers.dart';

/// Abstracts native share sheet & file picker so Backup/Restore flows can be
/// exercised deterministically in widget tests.
abstract class BackupTransferGateway {
  Future<void> shareBytes({
    required Uint8List bytes,
    required String fileName,
    required String mimeType,
  });

  Future<String?> pickBackupText();
}

class PlatformBackupTransferGateway implements BackupTransferGateway {
  const PlatformBackupTransferGateway();

  @override
  Future<void> shareBytes({
    required Uint8List bytes,
    required String fileName,
    required String mimeType,
  }) async {
    await SharePlus.instance.share(
      ShareParams(
        files: <XFile>[
          XFile.fromData(bytes, name: fileName, mimeType: mimeType),
        ],
        fileNameOverrides: <String>[fileName],
      ),
    );
  }

  @override
  Future<String?> pickBackupText() async {
    final List<PlatformFile> files = await FilePicker.pickFiles(
      type: FileType.any,
    );
    if (files.isEmpty) {
      return null;
    }
    final PlatformFile picked = files.first;
    final Uint8List bytes = await picked.readAsBytes();
    if (bytes.length > BackupService.maxEncodedBytes) {
      throw const BackupException();
    }
    return utf8.decode(bytes, allowMalformed: false);
  }
}

final backupTransferGatewayProvider = Provider<BackupTransferGateway>((
  Ref ref,
) {
  return const PlatformBackupTransferGateway();
});

/// Encrypted passphrase backup sheet (Spec §3.15).
Future<void> showBackupSheet(
  BuildContext context,
  WidgetRef ref, {
  required DateTime now,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (BuildContext ctx) => _BackupSheetBody(ref: ref, now: now),
  );
}

class _BackupSheetBody extends StatefulWidget {
  const _BackupSheetBody({required this.ref, required this.now});

  final WidgetRef ref;
  final DateTime now;

  @override
  State<_BackupSheetBody> createState() => _BackupSheetBodyState();
}

class _BackupSheetBodyState extends State<_BackupSheetBody> {
  final TextEditingController _pass = TextEditingController();
  final TextEditingController _confirm = TextEditingController();
  String? _error;
  bool _locking = false;
  String? _readyEncrypted;

  @override
  void dispose() {
    _pass.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _create() async {
    if (_locking) return;
    final String pw = _pass.text;
    final String cf = _confirm.text;
    if (pw.length < BackupService.minPassphraseLength) {
      setState(() => _error = 'Use at least 8 characters.');
      return;
    }
    if (pw != cf) {
      setState(() => _error = 'The two passphrases don\'t match.');
      return;
    }
    setState(() {
      _locking = true;
      _error = null;
    });

    try {
      final String encrypted = await widget.ref
          .read(backupServiceProvider)
          .createEncryptedBackup(pw, now: widget.now);
      await widget.ref
          .read(settingsRepositoryProvider)
          .setLastBackupDate(widget.now);
      if (!mounted) return;
      setState(() {
        _locking = false;
        _readyEncrypted = encrypted;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _locking = false;
        _error = 'Couldn\'t create the backup on this device.';
      });
    }
  }

  Future<void> _shareFile() async {
    final String? encoded = _readyEncrypted;
    if (encoded == null) return;
    final String dateKey = SlotCalculator.formatDateKey(widget.now);
    final String fileName = 'medirem-backup-$dateKey.mrbackup';
    await widget.ref
        .read(backupTransferGatewayProvider)
        .shareBytes(
          bytes: Uint8List.fromList(utf8.encode(encoded)),
          fileName: fileName,
          mimeType: 'application/octet-stream',
        );
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;

    if (_readyEncrypted != null) {
      final String dateKey = SlotCalculator.formatDateKey(widget.now);
      return Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text('Backup ready', style: AppTypography.serifHeader(tokens)),
            const SizedBox(height: 8),
            Text(
              'Save `medirem-backup-$dateKey.mrbackup` somewhere you can reach from a new phone, such as email to yourself or your drive.',
              style: AppTypography.body(tokens),
            ),
            const SizedBox(height: 16),
            Row(
              children: <Widget>[
                Expanded(
                  child: AppButton(
                    text: 'Save backup file',
                    onPressed: _shareFile,
                  ),
                ),
                const SizedBox(width: 10),
                AppButton(
                  text: 'Done',
                  variant: AppButtonVariant.soft,
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ],
        ),
      );
    }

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
          Text('Back up your tray', style: AppTypography.serifHeader(tokens)),
          const SizedBox(height: 8),
          Text.rich(
            TextSpan(
              style: AppTypography.body(tokens),
              children: <InlineSpan>[
                const TextSpan(
                  text:
                      'Your backup is locked with a passphrase that only you know. ',
                ),
                TextSpan(
                  text:
                      'If you forget it, nobody can open the backup, including us.',
                  style: AppTypography.bodyBold(tokens),
                ),
                const TextSpan(text: ' Write it down somewhere safe.'),
              ],
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _pass,
            obscureText: true,
            enableSuggestions: false,
            autocorrect: false,
            style: AppTypography.body(tokens),
            decoration: InputDecoration(
              labelText: 'Passphrase (at least 8 characters)',
              filled: true,
              fillColor: tokens.card,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(tokens.radiusCompartment),
              ),
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _confirm,
            obscureText: true,
            enableSuggestions: false,
            autocorrect: false,
            style: AppTypography.body(tokens),
            decoration: InputDecoration(
              labelText: 'Type it again',
              errorText: _error,
              filled: true,
              fillColor: tokens.card,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(tokens.radiusCompartment),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Tip: a few random words are easier to remember than symbols.',
            style: AppTypography.small(tokens),
          ),
          const SizedBox(height: 14),
          Row(
            children: <Widget>[
              Expanded(
                child: AppButton(
                  text: _locking ? 'Locking...' : 'Create backup',
                  onPressed: _locking ? null : _create,
                ),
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

/// Encrypted backup restore sheet with two-step preview before replace
/// (Spec §3.15).
Future<void> showRestoreSheet(
  BuildContext context,
  WidgetRef ref, {
  required DateTime now,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (BuildContext ctx) => _RestoreSheetBody(ref: ref, now: now),
  );
}

class _RestoreSheetBody extends StatefulWidget {
  const _RestoreSheetBody({required this.ref, required this.now});

  final WidgetRef ref;
  final DateTime now;

  @override
  State<_RestoreSheetBody> createState() => _RestoreSheetBodyState();
}

class _RestoreSheetBodyState extends State<_RestoreSheetBody> {
  final TextEditingController _pass = TextEditingController();
  String? _rawBackupText;
  String? _fileLabel;
  bool _checking = false;
  bool _applying = false;
  String? _error;
  BackupPreview? _preview;

  @override
  void dispose() {
    _pass.dispose();
    super.dispose();
  }

  Future<void> _pickFile() async {
    setState(() => _error = null);
    try {
      final String? picked = await widget.ref
          .read(backupTransferGatewayProvider)
          .pickBackupText();
      if (picked == null || !mounted) return;
      setState(() {
        _rawBackupText = picked;
        _fileLabel = 'Backup file ready';
      });
    } on BackupException catch (e) {
      if (mounted) {
        setState(() => _error = e.message);
      }
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'That passphrase or backup didn\'t work.');
      }
    }
  }

  Future<void> _checkBackup() async {
    if (_checking) return;
    if (_rawBackupText == null || _pass.text.isEmpty) {
      setState(
        () => _error = 'Choose a backup file and enter your passphrase.',
      );
      return;
    }
    setState(() {
      _checking = true;
      _error = null;
    });
    try {
      final BackupPreview preview = await widget.ref
          .read(backupServiceProvider)
          .previewRestore(_rawBackupText!, _pass.text);
      if (!mounted) return;
      setState(() {
        _checking = false;
        _preview = preview;
      });
    } on BackupException catch (e) {
      if (!mounted) return;
      setState(() {
        _checking = false;
        _error = e.message;
      });
    }
  }

  Future<void> _applyRestore() async {
    final BackupPreview? preview = _preview;
    if (preview == null || _applying) return;
    setState(() => _applying = true);
    try {
      await widget.ref
          .read(backupServiceProvider)
          .applyRestore(preview, now: widget.now);
      widget.ref.read(selectedPersonProvider.notifier).select(1);
      try {
        await widget.ref
            .read(notificationServiceProvider)
            .reconcileAll(now: widget.now);
      } catch (_) {}
      if (!mounted) return;
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(const SnackBar(content: Text('Backup restored')));
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _applying = false;
        _error = 'That passphrase or backup didn\'t work.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final BackupPreview? preview = _preview;

    if (preview != null) {
      final String dateLabel = TimeFormatter.formatLongDate(preview.exportedAt);
      final String peopleStr = preview.personCount == 1
          ? '1 person'
          : '${preview.personCount} people';
      return Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text('Backup opened', style: AppTypography.serifHeader(tokens)),
            const SizedBox(height: 8),
            Text(
              'Found ${preview.medicineCount} medicines and ${preview.doseCount} doses for $peopleStr from $dateLabel. Restoring replaces what is on this phone now.',
              style: AppTypography.body(tokens),
            ),
            const SizedBox(height: 16),
            Row(
              children: <Widget>[
                Expanded(
                  child: AppButton(
                    text: 'Replace this phone\'s data',
                    variant: AppButtonVariant.danger,
                    onPressed: _applying ? null : _applyRestore,
                  ),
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
          Text('Restore from backup', style: AppTypography.serifHeader(tokens)),
          const SizedBox(height: 6),
          Text(
            'Choose the .mrbackup file you saved, then enter the passphrase you picked.',
            style: AppTypography.small(tokens),
          ),
          const SizedBox(height: 12),
          AppButton(
            text: _fileLabel ?? 'Choose .mrbackup file',
            variant: AppButtonVariant.soft,
            isFullWidth: true,
            onPressed: _pickFile,
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _pass,
            obscureText: true,
            enableSuggestions: false,
            autocorrect: false,
            style: AppTypography.body(tokens),
            decoration: InputDecoration(
              labelText: 'Passphrase',
              errorText: _error,
              filled: true,
              fillColor: tokens.card,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(tokens.radiusCompartment),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: <Widget>[
              Expanded(
                child: AppButton(
                  text: _checking ? 'Checking...' : 'Check backup',
                  onPressed: _checking ? null : _checkBackup,
                ),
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
