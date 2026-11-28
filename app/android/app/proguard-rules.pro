# App-level R8 rules (release). See the comment in build.gradle.kts.

# Readable stack traces once Play applies the mapping file.
-keepattributes SourceFile,LineNumberTable

# Our own Kotlin (MainActivity, SAF folder import/linked roots): small, and
# reached from Flutter method channels and the manifest. Kept whole so a
# reflective or by-name access added later cannot break silently in release.
-keep class com.rewamp.app.** { *; }
