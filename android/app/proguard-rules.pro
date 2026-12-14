# Flutter wrapper and engine
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }
-dontwarn io.flutter.embedding.**

# Google Play In-App Review (Play Core)
-keep class com.google.android.play.core.** { *; }
-keep class dev.britannio.in_app_review.** { *; }
-dontwarn com.google.android.gms.common.annotation.NoNullnessRewrite

# Audioplayers Android
-keep class xyz.luan.audioplayers.** { *; }

# Package Info Plus
-keep class dev.fluttercommunity.plus.packageinfo.** { *; }
