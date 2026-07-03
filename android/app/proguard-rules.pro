# ML Kit Proguard Rules
-keep class com.google.mlkit.** { *; }
-keep class com.google.android.gms.** { *; }

# Chinese Text Recognition
-dontwarn com.google.mlkit.vision.text.chinese.**
-keep class com.google.mlkit.vision.text.chinese.** { *; }

# Devanagari Text Recognition
-dontwarn com.google.mlkit.vision.text.devanagari.**
-keep class com.google.mlkit.vision.text.devanagari.** { *; }

# Japanese Text Recognition
-dontwarn com.google.mlkit.vision.text.japanese.**
-keep class com.google.mlkit.vision.text.japanese.** { *; }

# Korean Text Recognition
-dontwarn com.google.mlkit.vision.text.korean.**
-keep class com.google.mlkit.vision.text.korean.** { *; }

# Vision API
-keep class com.google.mlkit.vision.** { *; }
-dontwarn com.google.mlkit.vision.**

# Generic rules for third party libraries
-dontwarn javax.annotation.**
-dontwarn com.google.android.**
-dontwarn org.apache.**
-dontwarn android.support.**
-dontwarn com.android.**

# TensorFlow Lite
-keep class org.tensorflow.** { *; }
-dontwarn org.tensorflow.**
