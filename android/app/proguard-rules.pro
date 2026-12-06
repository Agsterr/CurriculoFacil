# Add project specific ProGuard rules here.
# By default, the flags in this file are appended to flags specified
# in C:\Users\User\AppData\Local\Android\Sdk/tools/proguard/proguard-android.txt
# You can edit the include path and order by changing the proguardFiles
# directive in build.gradle.
#
# For more details, see
#   http://developer.android.com/guide/developing/tools/proguard.html

# Add any project specific keep options here:

# If your project uses WebView with JS, uncomment the following
# and specify the fully qualified class name to the JavaScript interface
# class:
# -keepclassmembers class fqcn.of.javascript.interface.for.webview {
#   public *;
# }

# Flutter Wrapper
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.**  { *; }
-keep class io.flutter.util.**  { *; }
-keep class io.flutter.view.**  { *; }
-keep class io.flutter.**  { *; }
-keep class io.flutter.plugins.**  { *; }

# ML Kit Text Recognition
# Prevent R8 from complaining about missing optional language dependencies
-dontwarn com.google.mlkit.vision.text.chinese.**
-dontwarn com.google.mlkit.vision.text.devanagari.**
-dontwarn com.google.mlkit.vision.text.japanese.**
-dontwarn com.google.mlkit.vision.text.korean.**
-keep class com.google.mlkit.vision.text.** { *; }

# Google Play Core
# Prevent R8 from complaining about missing Play Core classes (SplitInstall, etc.)
# referenced by Flutter but not used if deferred components are not enabled.
-dontwarn com.google.android.play.core.**

# ML Kit: o registrador de componentes liga as classes por reflexao. Sem estas regras o R8 as remove
# e o app cai na abertura (MlKitInitProvider: "Unsatisfied dependency for component").
-keep class com.google.mlkit.** { *; }
-keep class com.google.android.gms.internal.mlkit_** { *; }
-keep class com.google.android.gms.vision.** { *; }
-keep class * implements com.google.firebase.components.ComponentRegistrar { *; }
-keep class * implements com.google.firebase.components.ComponentRegistrarProcessor { *; }
-keepclassmembers class * { @com.google.android.gms.common.annotation.KeepName *; }
-keep @com.google.android.gms.common.annotation.KeepName class * { *; }

# WorkManager / Room (usados pelo ML Kit e pelos anuncios): o banco e criado por reflexao
# (WorkDatabase_Impl). Sem estas regras o R8 o remove e o app cai na abertura.
-keep class * extends androidx.room.RoomDatabase { *; }
-keep class androidx.work.** { *; }
-keep class androidx.room.** { *; }
-keep class androidx.startup.** { *; }
-keep class * extends androidx.startup.Initializer { *; }
-keep class * extends androidx.work.Worker { *; }
-keep class * extends androidx.work.ListenableWorker { *; }
-keepclassmembers class * extends androidx.work.ListenableWorker { public <init>(...); }
-dontwarn androidx.work.**
