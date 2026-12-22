# ML Kit metin tanima, Turkce disindaki alfabeler icin ayri paketler sunuyor.
# Bunlari kullanmadigimiz icin derlemeye dahil etmiyoruz; R8'in eksik sinif
# uyarisi vermesini engelliyoruz.
-dontwarn com.google.mlkit.vision.text.chinese.**
-dontwarn com.google.mlkit.vision.text.devanagari.**
-dontwarn com.google.mlkit.vision.text.japanese.**
-dontwarn com.google.mlkit.vision.text.korean.**

# ML Kit sinif adlarini calisma aninda yansima ile cozuyor; adlari
# degistirilirse metin tanima NullPointerException ile cokuyor.
-keep class com.google.mlkit.** { *; }
-keep class com.google.android.gms.internal.mlkit_** { *; }
-keep class com.google.android.odml.** { *; }
