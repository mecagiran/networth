// Modül 2 — Abonelik, Fatura ve Hesap | Buse Çaltepe
import 'dart:convert';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';
import 'dart:typed_data';

/// index.html içindeki Tesseract.js sarmalayıcısı yüklendi mi?
bool get browserOcrSupported => globalContext.has('networthOcr');

/// Fiş görselini tarayıcıda okur. Metin tanıma kullanıcının cihazında
/// çalışır; görsel hiçbir sunucuya gönderilmez.
Future<String> recognizeInBrowser(Uint8List bytes) async {
  final dataUrl = 'data:image/jpeg;base64,${base64Encode(bytes)}';
  final promise =
      globalContext.callMethod('networthOcr'.toJS, dataUrl.toJS) as JSPromise;
  final result = await promise.toDart;
  return (result as JSString?)?.toDart ?? '';
}
