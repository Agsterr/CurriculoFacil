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

# ML Kit (OCR): o R8 removia/renomeava componentes que o MlKitInitProvider monta por reflexão
# e o app fechava ao abrir ("Unsatisfied dependency for component ... mlkit.vision.text").
-keep class com.google.mlkit.** { *; }
-keep class com.google.android.gms.internal.mlkit_** { *; }
-keep class * implements com.google.firebase.components.ComponentRegistrar { *; }
-keep class com.google.firebase.components.** { *; }
-keep class com.google.android.odml.** { *; }
-keepattributes *Annotation*,Signature,InnerClasses,EnclosingMethod

# 2ª queda na abertura: o R8 removia o WorkDatabase_Impl (Room) usado pelo WorkManager das bibliotecas.
# Várias bibliotecas (ML Kit, WorkManager, anúncios) usam reflexão; em vez de caçar uma a uma, não encolhe as delas.
-keep class androidx.** { *; }
-keep class com.google.** { *; }
-keep class * extends androidx.room.RoomDatabase { *; }
-dontwarn androidx.**
-dontwarn com.google.**
