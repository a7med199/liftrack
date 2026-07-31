# Flutter wraps most of its own engine/plugin code and already ships
# consumer proguard rules for the plugins in pubspec.yaml, so this file is
# intentionally minimal. Add app-specific keep rules here if a future
# release build crashes with a ClassNotFoundException / NoSuchMethodError
# after enabling minifyEnabled.

# Keep sqflite's native method bridge (called via JNI, not visible to R8's
# static analysis).
-keep class com.tekartik.sqflite.** { *; }
