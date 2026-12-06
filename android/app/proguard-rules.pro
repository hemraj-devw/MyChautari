-dontwarn com.stripe.android.pushProvisioning.PushProvisioningActivity$g
-dontwarn com.stripe.android.pushProvisioning.PushProvisioningActivityStarter$Args
-dontwarn com.stripe.android.pushProvisioning.PushProvisioningActivityStarter$Error
-dontwarn com.stripe.android.pushProvisioning.PushProvisioningActivityStarter
-dontwarn com.stripe.android.pushProvisioning.PushProvisioningEphemeralKeyProvider
-keepattributes *Annotation*
-optimizations !method/inlining/

# ---- Added for release minify (R8) ----
# Flutter: deferred components reference Play Core, which isn't bundled.
-dontwarn com.google.android.play.core.**

# WebView JavaScript interfaces (hosted checkout / webview screens)
-keepclassmembers class * {
    @android.webkit.JavascriptInterface <methods>;
}
-keep class proguard.annotation.Keep { *; }
-keep class proguard.annotation.KeepClassMembers { *; }
-dontwarn proguard.annotation.**

# Pusher Channels (pusher-java-client, uses Gson)
-keep class com.pusher.** { *; }
-dontwarn com.pusher.**
-dontwarn org.slf4j.**

# Gson (used by Pusher and flutter_local_notifications)
-keepattributes Signature
-keepattributes EnclosingMethod
-keepattributes InnerClasses
-keep class com.google.gson.reflect.TypeToken { *; }
-keep class * extends com.google.gson.reflect.TypeToken
-keep class * implements com.google.gson.TypeAdapterFactory
-keep class * implements com.google.gson.JsonSerializer
-keep class * implements com.google.gson.JsonDeserializer

# flutter_local_notifications
-keep class com.dexterous.** { *; }

# flutter_secure_storage (EncryptedSharedPreferences / Tink)
-keep class com.google.crypto.tink.** { *; }
-dontwarn com.google.errorprone.annotations.**
-dontwarn javax.annotation.**

# Stripe (only if flutter_stripe is added back)
-dontwarn com.stripe.android.**
