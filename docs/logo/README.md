# MediRem logo kit

Palette: amber #E8A33D, ink #1A1A18, bone #F2EFE7. Working name: edit the <text> in lockup-*.svg if the app is renamed.

| File | Use |
|---|---|
| icon-master.svg | 1024 px master for the Play Store / App Store icon (full-bleed square, stores apply their own mask) |
| android-adaptive-background.svg / -foreground.svg / -monochrome.svg | Android adaptive icon layers (108 dp canvas, artwork inside the 66 dp safe zone) and Android 13+ themed icon |
| notification-icon.svg | Status-bar icon: white on transparent, flat. Convert to a vector drawable (drawable/ic_stat_medirem) |
| lockup-light.svg / lockup-dark.svg | Splash screen, README header, portfolio. Text uses Fraunces; convert the text to outlines (or embed the font) before shipping |

Suggested Flutter tooling: flutter_launcher_icons (adaptive + monochrome) and flutter_native_splash. Check pub.dev for current versions and config keys.
Check at 48 px and 24 px on a real launcher after generating the PNGs.
