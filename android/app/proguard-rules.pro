# FFmpegKit uses JNI callbacks into these classes.
-keep class com.antonkarpenko.ffmpegkit.** { *; }
-dontwarn com.antonkarpenko.ffmpegkit.**
# App native bridge (reached through the Flutter method channel / manifest).
-keep class com.mediaconvert.app.** { *; }
# Flutter deferred components reference Play Core; not used by this app.
-dontwarn com.google.android.play.core.**
