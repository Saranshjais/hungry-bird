# Picked up automatically by the Flutter Gradle plugin for release (R8) builds.

# Razorpay Checkout (razorpay_flutter) — rules from the plugin's README.
-keepattributes *Annotation*
-dontwarn com.razorpay.**
-keep class com.razorpay.** {*;}
-optimizations !method/inlining/
-keepclasseswithmembers class * {
  public void onPayment*(...);
}

# shared_preferences (Android) is called from Dart over JNI using Kotlin suspend signatures such as
# getAll(String, List, kotlin.coroutines.Continuation) and looks up coroutine classes by name. R8
# renamed/removed them, so the lookups failed and release builds froze on a black screen at startup.
-keep class kotlin.** { *; }
-keep class kotlinx.coroutines.** { *; }
-keep class com.github.dart_lang.jni.** { *; }
-keep class io.flutter.plugins.sharedpreferences.** { *; }
