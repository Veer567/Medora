import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/theme/medirem_theme_tokens.dart';
import '../../../core/theme/theme_mode_provider.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_icons.dart';
import '../../../core/widgets/medirem_logo.dart';
import '../../../core/widgets/pill_view.dart';
import '../../../core/widgets/scan_capsule_button.dart';
import '../../../core/widgets/status_tag.dart';

final textScaleFactorProvider = NotifierProvider<TextScaleNotifier, double>(
  TextScaleNotifier.new,
);

class TextScaleNotifier extends Notifier<double> {
  @override
  double build() => 1.0;

  void toggleScale() {
    state = state == 1.0 ? 2.0 : 1.0;
  }
}

/// Dev-only component gallery screen displaying all tokens, typography,
/// pill variations, spec widgets, and line icons in light/dark and 1.0x/2.0x scale.
class GalleryScreen extends ConsumerWidget {
  const GalleryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final themeMode = ref.watch(themeModeProvider);
    final textScale = ref.watch(textScaleFactorProvider);
    final isDark =
        themeMode == ThemeMode.dark ||
        (themeMode == ThemeMode.system &&
            MediaQuery.of(context).platformBrightness == Brightness.dark);

    return MediaQuery(
      data: MediaQuery.of(
        context,
      ).copyWith(textScaler: TextScaler.linear(textScale)),
      child: Scaffold(
        backgroundColor: tokens.bg,
        appBar: AppBar(
          backgroundColor: tokens.card,
          elevation: 0,
          title: Text(
            'Design System Gallery',
            style: AppTypography.serifHeader(tokens),
          ),
          actions: <Widget>[
            IconButton(
              icon: Icon(
                isDark ? Icons.light_mode : Icons.dark_mode,
                color: tokens.ink,
              ),
              tooltip: 'Toggle Theme',
              onPressed: () {
                ref.read(themeModeProvider.notifier).toggleDark(!isDark);
              },
            ),
            TextButton(
              onPressed: () {
                ref.read(textScaleFactorProvider.notifier).toggleScale();
              },
              child: Text(
                '${textScale.toStringAsFixed(1)}x',
                style: AppTypography.bodyBold(
                  tokens,
                ).copyWith(color: textScale == 2.0 ? tokens.soon : tokens.ink),
              ),
            ),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.all(16.0),
          children: <Widget>[
            // 1. Logo Lockup
            _buildSectionHeader('Logo Lockup', tokens),
            const AppCard(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[MediRemLogo()],
              ),
            ),
            const SizedBox(height: 24.0),

            // 2. Color Tokens
            _buildSectionHeader('Theme Tokens', tokens),
            _buildColorTokenGrid(tokens),
            const SizedBox(height: 24.0),

            // 3. Typography Scale
            _buildSectionHeader('Typography Scale', tokens),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'Title 30 (Fraunces 700)',
                    style: AppTypography.title(tokens),
                  ),
                  const SizedBox(height: 8.0),
                  Text(
                    'Serif Header 18 (Fraunces 700)',
                    style: AppTypography.serifHeader(tokens),
                  ),
                  const SizedBox(height: 8.0),
                  Text(
                    'Section 17 (DM Sans 700)',
                    style: AppTypography.section(tokens),
                  ),
                  const SizedBox(height: 8.0),
                  Text(
                    'Body 15 (DM Sans 500)',
                    style: AppTypography.body(tokens),
                  ),
                  const SizedBox(height: 8.0),
                  Text(
                    'Body Bold 15 (DM Sans 700)',
                    style: AppTypography.bodyBold(tokens),
                  ),
                  const SizedBox(height: 8.0),
                  Text(
                    'Small 13 (DM Sans 500)',
                    style: AppTypography.small(tokens),
                  ),
                  const SizedBox(height: 8.0),
                  Text(
                    'MICRO 10 (DM SANS 700 ALL-CAPS)',
                    style: AppTypography.micro(tokens),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24.0),

            // 4. Pills (Shapes & Colors)
            _buildSectionHeader('Pill Variations', tokens),
            _buildPillGrid(tokens),
            const SizedBox(height: 24.0),

            // 5. Buttons
            _buildSectionHeader('App Buttons', tokens),
            AppCard(
              child: Column(
                children: <Widget>[
                  AppButton(text: 'Taken', isFullWidth: true, onPressed: () {}),
                  const SizedBox(height: 10.0),
                  AppButton(
                    text: 'Snooze 10m',
                    variant: AppButtonVariant.soft,
                    isFullWidth: true,
                    onPressed: () {},
                  ),
                  const SizedBox(height: 10.0),
                  AppButton(
                    text: 'Delete Forever',
                    variant: AppButtonVariant.danger,
                    isFullWidth: true,
                    onPressed: () {},
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24.0),

            // 6. Cards & Tints
            _buildSectionHeader('App Cards & Tints', tokens),
            AppCard(
              child: Text(
                'Standard Card (bg: card, border: 1.5 dp line)',
                style: AppTypography.body(tokens),
              ),
            ),
            const SizedBox(height: 12.0),
            AppCard(
              tintColor: AppColors.pillAmber,
              child: Text(
                'Dose Card Tint (Amber 20% over card)',
                style: AppTypography.body(tokens),
              ),
            ),
            const SizedBox(height: 12.0),
            AppCard(
              borderType: AppCardBorderType.warn,
              child: Text(
                'Warning Card (border: soon)',
                style: AppTypography.body(tokens),
              ),
            ),
            const SizedBox(height: 12.0),
            AppCard(
              borderType: AppCardBorderType.alert,
              child: Text(
                'Alert Card (border: miss)',
                style: AppTypography.body(tokens),
              ),
            ),
            const SizedBox(height: 24.0),

            // 7. Status Tags
            _buildSectionHeader('Status Tags', tokens),
            const AppCard(
              child: Wrap(
                spacing: 8.0,
                runSpacing: 8.0,
                children: <Widget>[
                  StatusTag.ok('OK'),
                  StatusTag.warn('Low'),
                  StatusTag.warn('Now'),
                  StatusTag.alert('Missed'),
                  StatusTag('Paused'),
                  StatusTag('Finished'),
                ],
              ),
            ),
            const SizedBox(height: 24.0),

            // 8. Scan Capsule Floating Button
            _buildSectionHeader('Scan Capsule Button (76x52)', tokens),
            AppCard(
              child: Center(child: ScanCapsuleButton(onTap: () {})),
            ),
            const SizedBox(height: 24.0),

            // 9. Line Icon Set
            _buildSectionHeader('Line Icons (14 Demo Icons)', tokens),
            _buildIconGrid(tokens),
            const SizedBox(height: 32.0),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, MediRemThemeTokens tokens) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0, left: 4.0),
      child: Text(title, style: AppTypography.serifHeader(tokens)),
    );
  }

  Widget _buildColorTokenGrid(MediRemThemeTokens tokens) {
    final List<Map<String, dynamic>> tokenItems = <Map<String, dynamic>>[
      <String, dynamic>{
        'name': 'bg',
        'color': tokens.bg,
        'hex':
            '#${tokens.bg.toARGB32().toRadixString(16).substring(2).toUpperCase()}',
      },
      <String, dynamic>{
        'name': 'card',
        'color': tokens.card,
        'hex':
            '#${tokens.card.toARGB32().toRadixString(16).substring(2).toUpperCase()}',
      },
      <String, dynamic>{
        'name': 'ink',
        'color': tokens.ink,
        'hex':
            '#${tokens.ink.toARGB32().toRadixString(16).substring(2).toUpperCase()}',
      },
      <String, dynamic>{
        'name': 'mute',
        'color': tokens.mute,
        'hex':
            '#${tokens.mute.toARGB32().toRadixString(16).substring(2).toUpperCase()}',
      },
      <String, dynamic>{
        'name': 'line',
        'color': tokens.line,
        'hex':
            '#${tokens.line.toARGB32().toRadixString(16).substring(2).toUpperCase()}',
      },
      <String, dynamic>{
        'name': 'tray',
        'color': tokens.tray,
        'hex':
            '#${tokens.tray.toARGB32().toRadixString(16).substring(2).toUpperCase()}',
      },
      <String, dynamic>{
        'name': 'lid',
        'color': tokens.lid,
        'hex':
            '#${tokens.lid.toARGB32().toRadixString(16).substring(2).toUpperCase()}',
      },
      <String, dynamic>{
        'name': 'on',
        'color': tokens.on,
        'hex':
            '#${tokens.on.toARGB32().toRadixString(16).substring(2).toUpperCase()}',
      },
      <String, dynamic>{
        'name': 'ok',
        'color': tokens.ok,
        'hex':
            '#${tokens.ok.toARGB32().toRadixString(16).substring(2).toUpperCase()}',
      },
      <String, dynamic>{
        'name': 'soon',
        'color': tokens.soon,
        'hex':
            '#${tokens.soon.toARGB32().toRadixString(16).substring(2).toUpperCase()}',
      },
      <String, dynamic>{
        'name': 'miss',
        'color': tokens.miss,
        'hex':
            '#${tokens.miss.toARGB32().toRadixString(16).substring(2).toUpperCase()}',
      },
      <String, dynamic>{
        'name': 'mark',
        'color': tokens.mark,
        'hex':
            '#${tokens.mark.toARGB32().toRadixString(16).substring(2).toUpperCase()}',
      },
    ];

    return AppCard(
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          crossAxisSpacing: 8.0,
          mainAxisSpacing: 8.0,
          childAspectRatio: 1.8,
        ),
        itemCount: tokenItems.length,
        itemBuilder: (BuildContext context, int index) {
          final item = tokenItems[index];
          final Color color = item['color'] as Color;
          final String name = item['name'] as String;
          final String hex = item['hex'] as String;

          final bool isDarkColor =
              ThemeData.estimateBrightnessForColor(color) == Brightness.dark;

          return Container(
            padding: const EdgeInsets.all(6.0),
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(8.0),
              border: Border.all(color: tokens.line),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Text(
                  name,
                  style: TextStyle(
                    fontFamily: AppTypography.fontDMSans,
                    fontSize: 12.0,
                    fontWeight: FontWeight.w700,
                    color: isDarkColor ? Colors.white : Colors.black,
                  ),
                ),
                Text(
                  hex,
                  style: TextStyle(
                    fontFamily: AppTypography.fontDMSans,
                    fontSize: 10.0,
                    color: isDarkColor ? Colors.white70 : Colors.black54,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildPillGrid(MediRemThemeTokens tokens) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            '7 Colors x 3 Shapes (-35° rotation):',
            style: AppTypography.small(tokens),
          ),
          const SizedBox(height: 12.0),
          ...AppColors.pillColorNames.entries.map((
            MapEntry<String, Color> entry,
          ) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 4.0),
              child: Row(
                children: <Widget>[
                  SizedBox(
                    width: 60.0,
                    child: Text(entry.key, style: AppTypography.small(tokens)),
                  ),
                  PillView(color: entry.value, shape: PillShape.capsule),
                  const SizedBox(width: 12.0),
                  PillView(color: entry.value, shape: PillShape.tablet),
                  const SizedBox(width: 12.0),
                  PillView(color: entry.value, shape: PillShape.oval),
                  const SizedBox(width: 16.0),
                  // Mini stock dot
                  PillView.mini(color: entry.value),
                  const SizedBox(width: 6.0),
                  PillView.mini(color: entry.value),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildIconGrid(MediRemThemeTokens tokens) {
    const List<AppIconType> icons = AppIconType.values;

    return AppCard(
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 4,
          crossAxisSpacing: 12.0,
          mainAxisSpacing: 16.0,
          childAspectRatio: 1.2,
        ),
        itemCount: icons.length,
        itemBuilder: (BuildContext context, int index) {
          final icon = icons[index];
          return Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              AppIcon(icon, size: 24.0, color: tokens.ink),
              const SizedBox(height: 4.0),
              Text(
                icon.name,
                style: AppTypography.micro(
                  tokens,
                ).copyWith(letterSpacing: 0, fontSize: 10.0),
                overflow: TextOverflow.ellipsis,
              ),
            ],
          );
        },
      ),
    );
  }
}
