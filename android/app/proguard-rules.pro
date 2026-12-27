# Flutter & R8/ProGuard keep rules
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.** { *; }
-keep class io.flutter.embedding.** { *; }
-keep class androidx.window.** { *; }
-keep class androidx.window.** { *; }
-dontwarn io.flutter.embedding.**

# Firebase (Auth, Firestore, Messaging, Analytics, Crashlytics)
-keep class com.google.firebase.** { *; }
-keep class com.google.android.gms.** { *; }
-dontwarn com.google.firebase.**
-dontwarn com.google.android.gms.**

# Crashlytics / NDK native symbols helper
-keepattributes SourceFile,LineNumberTable
