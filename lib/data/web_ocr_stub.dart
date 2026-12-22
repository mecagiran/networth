// Modül 2 — Abonelik, Fatura ve Hesap | Buse Çaltepe
import 'dart:typed_data';

/// Mobil derlemede kullanılmaz; tarayıcı sürümünde web_ocr_web.dart devreye girer.
bool get browserOcrSupported => false;

Future<String> recognizeInBrowser(Uint8List bytes) async =>
    throw UnsupportedError(
        'Tarayıcı metin tanıma yalnızca web sürümünde çalışır.');
