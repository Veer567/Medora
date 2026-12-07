# Flutter / Android R8 ProGuard configuration for MediRem
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }
-dontwarn io.flutter.embedding.**

# flutter_local_notifications: keep the plugin's scheduled-notification model
# classes (serialized via GSON) so rescheduling after reboot survives R8.
# v19+ ships consumer rules via GSON, but keep these as a belt-and-braces guard.
-keep class com.dexterous.** { *; }
-keep class com.google.gson.** { *; }
-dontwarn com.google.gson.**
-keepattributes Signature
-keepattributes *Annotation*

# Google ML Kit on-device text recognition (Phase 9)
-keep class com.google.mlkit.** { *; }
-dontwarn com.google.mlkit.**

# Home-screen widget + background callback receiver (Phase 11)
-keep class es.antonborri.home_widget.** { *; }
-keep class com.vir.medirem.MediRemWidgetProvider { *; }
