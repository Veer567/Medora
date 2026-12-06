import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/platform/external_links.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/theme/medirem_theme_tokens.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_icons.dart';
import '../../../core/widgets/status_tag.dart';
import '../../../data/database/app_database.dart';
import '../../today/application/today_providers.dart';
import '../data/family_models.dart';
import '../data/family_repository.dart';
import 'widgets/account_sheets.dart';
import 'widgets/family_link_sheets.dart';

/// Family & caregiver screen (MEDIREM_SPEC.md §3.5, §3.16, §3.17).
class FamilyScreen extends ConsumerStatefulWidget {
  const FamilyScreen({super.key});

  @override
  ConsumerState<FamilyScreen> createState() => _FamilyScreenState();
}

class _FamilyScreenState extends ConsumerState<FamilyScreen> {
  static const List<int> _thresholds = <int>[10, 15, 30];
  int _fallbackThreshold = 15;
  bool _signingIn = false;

  @override
  Widget build(BuildContext context) {
    final MediRemThemeTokens tokens = context.tokens;
    final AccountSession? session = ref.watch(accountSessionProvider).value;
    final List<CareLink> links =
        ref.watch(careLinksStreamProvider).value ?? const <CareLink>[];
    final UserSetting? settings = ref.watch(userSettingsStreamProvider).value;
    final List<Person> localPeople =
        ref.watch(personsStreamProvider).value ?? const <Person>[];
    final int onPhoneExtras = localPeople
        .where((Person p) => !p.isOwner)
        .length;

    final List<CareLink> caringForLinks = session == null
        ? const <CareLink>[]
        : links
              .where((CareLink l) => l.isCaregiverFor(session.uid))
              .toList(growable: false);
    final List<CareLink> sharingWithLinks = session == null
        ? const <CareLink>[]
        : links
              .where((CareLink l) => l.isPatientFor(session.uid))
              .toList(growable: false);

    final int totalCaring = caringForLinks.length + onPhoneExtras;
    final String subtitle = totalCaring == 0
        ? 'Guest mode works offline without an account'
        : 'You are caring for $totalCaring ${totalCaring == 1 ? 'person' : 'people'}';
    final String ownerName = (settings?.ownerName ?? 'Me').trim();

    return Scaffold(
      backgroundColor: tokens.bg,
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
          children: <Widget>[
            Text('Family', style: AppTypography.title(tokens)),
            const SizedBox(height: 2),
            Text(subtitle, style: AppTypography.small(tokens)),
            const SizedBox(height: 16),

            // Spec §3.16 explainer card.
            _FamilyCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'On this phone, or on their own phone?',
                    style: AppTypography.bodyBold(tokens),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'If they don\'t use a smartphone, add them from the people row on Today and their reminders ring here. If they have their own phone, link it below to see live status.',
                    style: AppTypography.small(tokens),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            if (session == null) ...<Widget>[
              _FamilyCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Text(
                      'Link with a family member\'s phone',
                      style: AppTypography.bodyBold(tokens),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Sign in only when you want to share live dose status or watch over a loved one remotely.',
                      style: AppTypography.small(tokens),
                    ),
                    const SizedBox(height: 12),
                    AppButton(
                      text: _signingIn
                          ? 'Signing in...'
                          : 'Sign in with Google',
                      isFullWidth: true,
                      onPressed: _signingIn
                          ? null
                          : () async {
                              setState(() => _signingIn = true);
                              try {
                                await performGoogleSignIn(context, ref);
                              } finally {
                                if (mounted) {
                                  setState(() => _signingIn = false);
                                }
                              }
                            },
                    ),
                  ],
                ),
              ),
            ] else ...<Widget>[
              // Caregiver cards for each linked patient (Demo vFam structure).
              for (final CareLink link in caringForLinks) ...<Widget>[
                _LinkedPatientSection(
                  link: link,
                  onSendNudge: () => _handleNudge(link),
                  onCall: () => _handleCall(link),
                  onThresholdChanged: (int mins) => ref
                      .read(familyGatewayProvider)
                      .setLateThreshold(link.id, mins),
                  onRevoke: () =>
                      _confirmRevoke(link, partnerName: link.patientName),
                ),
                const SizedBox(height: 12),
              ],

              // Patient-side sharing controls (Spec §3.5: patient decides medicine names).
              for (final CareLink link in sharingWithLinks) ...<Widget>[
                _FamilyCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: Text(
                              'Shared with ${link.caregiverName}',
                              style: AppTypography.bodyBold(tokens),
                            ),
                          ),
                          const StatusTag.ok('Live'),
                        ],
                      ),
                      const SizedBox(height: 6),
                      SwitchListTile.adaptive(
                        contentPadding: EdgeInsets.zero,
                        value: link.shareMedicineNames,
                        onChanged: (bool v) => ref
                            .read(familyGatewayProvider)
                            .setShareMedicineNames(link.id, v),
                        title: Text(
                          'Share medicine names',
                          style: AppTypography.body(tokens),
                        ),
                        subtitle: Text(
                          link.shareMedicineNames
                              ? 'They see medicine names and dose status.'
                              : 'They see only doses taken and missed.',
                          style: AppTypography.small(tokens),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          style: TextButton.styleFrom(
                            minimumSize: const Size(44, 44),
                            foregroundColor: tokens.miss,
                          ),
                          onPressed: () => _confirmRevoke(
                            link,
                            partnerName: link.caregiverName,
                          ),
                          child: const Text('Revoke link'),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
              ],

              _FamilyCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            'Link phones with an invite code',
                            style: AppTypography.bodyBold(tokens),
                          ),
                        ),
                        const StatusTag.ok('Signed in'),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Share a code so someone can view your status, or enter a code they shared with you.',
                      style: AppTypography.small(tokens),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: AppButton(
                            text: 'Share invite',
                            onPressed: () => showCreateInviteSheet(
                              context,
                              creatorName: ownerName.isEmpty
                                  ? session.displayName
                                  : ownerName,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: AppButton(
                            text: 'Enter code',
                            variant: AppButtonVariant.soft,
                            onPressed: () => showAcceptInviteSheet(
                              context,
                              caregiverName: ownerName.isEmpty
                                  ? session.displayName
                                  : ownerName,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              if (caringForLinks.isEmpty &&
                  sharingWithLinks.isEmpty) ...<Widget>[
                _FamilyCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'Alert me when a dose is late by',
                        style: AppTypography.bodyBold(tokens),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: <Widget>[
                          for (final int m in _thresholds) ...<Widget>[
                            AppButton(
                              text: '$m min',
                              variant: _fallbackThreshold == m
                                  ? AppButtonVariant.primary
                                  : AppButtonVariant.soft,
                              onPressed: () =>
                                  setState(() => _fallbackThreshold = m),
                            ),
                            if (m != _thresholds.last) const SizedBox(width: 8),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
              ],
            ],

            // "Who can see what" card (Spec §3.5).
            _FamilyCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'Who can see what',
                    style: AppTypography.bodyBold(tokens),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    caringForLinks.isNotEmpty
                        ? 'You see doses taken and missed. ${caringForLinks.first.patientName} decides whether medicine names are shared.'
                        : 'Caregivers see doses taken and missed. The person taking the medicines decides whether medicine names are shared.',
                    style: AppTypography.small(tokens),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _handleNudge(CareLink link) async {
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(familyGatewayProvider).sendNudge(link.id);
      if (!mounted) return;
      messenger
        ..clearSnackBars()
        ..showSnackBar(
          SnackBar(content: Text('Nudge sent to ${link.patientName}\'s phone')),
        );
    } catch (_) {
      if (!mounted) return;
      messenger
        ..clearSnackBars()
        ..showSnackBar(
          const SnackBar(
            content: Text(
              'Could not send nudge right now. Try calling instead.',
            ),
          ),
        );
    }
  }

  Future<void> _handleCall(CareLink link) async {
    if (link.patientPhone.trim().isEmpty) {
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(
          SnackBar(
            content: Text('No phone number saved for ${link.patientName}.'),
          ),
        );
      return;
    }
    await callPhoneNumber(
      ref.read(externalLinksGatewayProvider),
      link.patientPhone,
    );
  }

  Future<void> _confirmRevoke(
    CareLink link, {
    required String partnerName,
  }) async {
    final bool? confirmed = await showModalBottomSheet<bool>(
      context: context,
      useRootNavigator: true,
      backgroundColor: Colors.transparent,
      builder: (BuildContext sheetContext) {
        final MediRemThemeTokens tokens = sheetContext.tokens;
        return SafeArea(
          top: false,
          child: Container(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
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
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Text(
                  'Revoke link with $partnerName?',
                  style: AppTypography.serifHeader(tokens),
                ),
                const SizedBox(height: 6),
                Text(
                  'They will no longer see synced updates. Either side can link again later with a new code.',
                  style: AppTypography.body(tokens),
                ),
                const SizedBox(height: 16),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: AppButton(
                        text: 'Cancel',
                        variant: AppButtonVariant.soft,
                        onPressed: () => Navigator.of(sheetContext).pop(false),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: AppButton(
                        text: 'Revoke',
                        variant: AppButtonVariant.danger,
                        onPressed: () => Navigator.of(sheetContext).pop(true),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
    if (confirmed == true) {
      await ref.read(familyGatewayProvider).revokeLink(link.id);
    }
  }
}

class _LinkedPatientSection extends StatelessWidget {
  const _LinkedPatientSection({
    required this.link,
    required this.onSendNudge,
    required this.onCall,
    required this.onThresholdChanged,
    required this.onRevoke,
  });

  final CareLink link;
  final VoidCallback onSendNudge;
  final VoidCallback onCall;
  final ValueChanged<int> onThresholdChanged;
  final VoidCallback onRevoke;

  static const List<FamilyTraySlotStatus> _defaultSlots =
      <FamilyTraySlotStatus>[
        FamilyTraySlotStatus(
          slotKey: 'morn',
          label: 'Morn',
          state: FamilySlotState.pending,
          timeLabel: '8:00 AM',
        ),
        FamilyTraySlotStatus(
          slotKey: 'aft',
          label: 'Aft',
          state: FamilySlotState.pending,
          timeLabel: '1:30 PM',
        ),
        FamilyTraySlotStatus(
          slotKey: 'eve',
          label: 'Eve',
          state: FamilySlotState.pending,
          timeLabel: '8:00 PM',
        ),
        FamilyTraySlotStatus(
          slotKey: 'night',
          label: 'Night',
          state: FamilySlotState.pending,
          timeLabel: '9:30 PM',
        ),
      ];

  @override
  Widget build(BuildContext context) {
    final MediRemThemeTokens tokens = context.tokens;
    final List<FamilyTraySlotStatus> slots = link.slots.isEmpty
        ? _defaultSlots
        : link.slots;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        // Live mini tray card (Spec §3.5 / Demo vFam).
        _FamilyCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      "${link.patientName}'s tray",
                      style: AppTypography.serifHeader(tokens),
                    ),
                  ),
                  const StatusTag.ok('Live'),
                ],
              ),
              const SizedBox(height: 2),
              Text(
                link.lastDoseLoggedLabel.isEmpty
                    ? 'Waiting for today\'s first update'
                    : link.lastDoseLoggedLabel,
                style: AppTypography.small(tokens),
              ),
              const SizedBox(height: 12),
              Row(
                children: <Widget>[
                  for (int i = 0; i < slots.length; i++) ...<Widget>[
                    Expanded(child: _MiniSlotTile(slot: slots[i])),
                    if (i < slots.length - 1) const SizedBox(width: 6),
                  ],
                ],
              ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  style: TextButton.styleFrom(
                    minimumSize: const Size(44, 44),
                    foregroundColor: tokens.mute,
                  ),
                  onPressed: onRevoke,
                  child: const Text('Revoke link'),
                ),
              ),
            ],
          ),
        ),

        // Missed / Overdue dose card (Spec §3.5).
        if (link.hasOverdueAlert) ...<Widget>[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: tokens.card,
              borderRadius: BorderRadius.circular(tokens.radiusCard),
              border: Border.all(
                color: tokens.miss,
                width: tokens.selectedBorderWidth,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    AppIcon(AppIconType.alert, size: 18, color: tokens.miss),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        link.overdueHeadline,
                        style: AppTypography.bodyBold(
                          tokens,
                        ).copyWith(color: tokens.miss),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(link.overdueDetail, style: AppTypography.body(tokens)),
                const SizedBox(height: 12),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: AppButton(
                        text: 'Send a nudge',
                        onPressed: onSendNudge,
                      ),
                    ),
                    const SizedBox(width: 8),
                    AppButton(
                      text: 'Call',
                      variant: AppButtonVariant.soft,
                      icon: AppIcon(
                        AppIconType.phone,
                        size: 16,
                        color: tokens.ink,
                      ),
                      onPressed: onCall,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],

        // Late-alert threshold selector card (Spec §3.5: 10, 15, or 30 min).
        const SizedBox(height: 12),
        _FamilyCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                'Alert me when a dose is late by',
                style: AppTypography.bodyBold(tokens),
              ),
              const SizedBox(height: 10),
              Row(
                children: <Widget>[
                  for (final int m in const <int>[10, 15, 30]) ...<Widget>[
                    Expanded(
                      child: AppButton(
                        text: '$m min',
                        variant: link.lateThresholdMinutes == m
                            ? AppButtonVariant.primary
                            : AppButtonVariant.soft,
                        onPressed: () => onThresholdChanged(m),
                      ),
                    ),
                    if (m != 30) const SizedBox(width: 8),
                  ],
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _MiniSlotTile extends StatelessWidget {
  const _MiniSlotTile({required this.slot});

  final FamilyTraySlotStatus slot;

  @override
  Widget build(BuildContext context) {
    final MediRemThemeTokens tokens = context.tokens;
    final bool isMissed = slot.state == FamilySlotState.missed;
    final bool isDone = slot.state == FamilySlotState.done;

    return Semantics(
      label:
          '${slot.label}: ${isDone
              ? 'done'
              : isMissed
              ? 'missed'
              : slot.timeLabel}',
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
        decoration: BoxDecoration(
          color: isMissed ? Colors.transparent : tokens.lid,
          borderRadius: BorderRadius.circular(13),
          border: Border.all(
            color: isMissed ? tokens.miss : tokens.line,
            width: isMissed ? tokens.selectedBorderWidth : tokens.borderWidth,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              slot.label.toUpperCase(),
              style: AppTypography.micro(tokens).copyWith(
                fontWeight: FontWeight.w700,
                color: isMissed ? tokens.miss : tokens.mute,
              ),
            ),
            const SizedBox(height: 6),
            if (isDone)
              AppIcon(AppIconType.check, size: 18, color: tokens.ink)
            else if (isMissed)
              AppIcon(AppIconType.alert, size: 18, color: tokens.miss)
            else
              Text(
                slot.timeLabel,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.smallBold(tokens),
              ),
          ],
        ),
      ),
    );
  }
}

class _FamilyCard extends StatelessWidget {
  const _FamilyCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final MediRemThemeTokens tokens = context.tokens;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: tokens.card,
        borderRadius: BorderRadius.circular(tokens.radiusCard),
        border: Border.all(color: tokens.line, width: tokens.borderWidth),
      ),
      child: child,
    );
  }
}
