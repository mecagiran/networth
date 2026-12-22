// Modül 2 — Abonelik, Fatura ve Hesap | Buse Çaltepe
import 'dart:io' show Directory, File;
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show kIsWeb;

import 'package:flutter/services.dart' show rootBundle;
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

import 'models/models.dart';
import 'web_ocr.dart';

/// Fiş fotoğrafını okuyup tutar, tarih ve market adını çıkarır.
/// Metin tanıma Google ML Kit ile cihaz üzerinde yapılır, internet gerekmez.
class ReceiptOcr {
  ReceiptOcr._();
  static final ReceiptOcr instance = ReceiptOcr._();

  final _picker = ImagePicker();
  TextRecognizer? _recognizerCache;

  static bool _available = false;

  /// ML Kit, iOS simülatöründe çalışmaz ve çağrıldığında uygulamayı native
  /// seviyede kapatır. Bu yüzden gerçek cihaz olup olmadığını açılışta
  /// kontrol edip simülatörde hiç çağırmıyoruz.
  static bool get isAvailable => _available;

  /// Tarayıcıda metin tanıma Tesseract.js ile yapılır; mobilde ML Kit
  /// kullanılır ama iOS simülatöründe çalışmaz.
  static Future<void> init() async {
    if (kIsWeb) {
      _available = browserOcrSupported;
      return;
    }
    try {
      final dir = await getApplicationDocumentsDirectory();
      // Simülatörde uygulama klasörü Mac üzerinde /CoreSimulator/ altındadır.
      _available = !dir.path.contains('/CoreSimulator/');
    } catch (_) {
      _available = false;
    }
  }

  /// Tarayıcıda da kamera açılabiliyor (input capture), bu yüzden her
  /// platformda fotoğraf çekme sunulur.
  static bool get canPickPhoto => true;

  TextRecognizer get _recognizer =>
      _recognizerCache ??= TextRecognizer(script: TextRecognitionScript.latin);

  /// Kameradan veya galeriden bir fiş alır ve okur.
  /// Kullanıcı vazgeçerse null döner.
  Future<ReceiptResult?> scan({required bool fromCamera}) async {
    // Metin tanımanın küçük yazıları okuyabilmesi için çözünürlük yüksek
    // tutulur; JPEG sıkıştırması harf kenarlarını bozmasın diye kayıpsıza
    // yakın kalite seçilir.
    final shot = await _picker.pickImage(
      source: fromCamera ? ImageSource.camera : ImageSource.gallery,
      imageQuality: 100,
      maxWidth: 2400,
      preferredCameraDevice: CameraDevice.rear,
      requestFullMetadata: false,
    );
    if (shot == null) return null;

    // Tarayıcıda dosya sistemi yok: görsel baytlarla taşınır ve metin
    // tanıma Tesseract.js ile kullanıcının cihazında yapılır.
    if (kIsWeb) {
      final bytes = await shot.readAsBytes();
      if (!isAvailable) {
        return ReceiptResult(rawText: '', imagePath: '', imageBytes: bytes);
      }
      final text = await recognizeInBrowser(bytes);
      return parse(text, '', bytes: bytes);
    }

    final saved = await _persist(shot);
    if (!isAvailable) {
      // Metin tanıma yok: fotoğraf kaydedilir, alanları kullanıcı doldurur.
      return ReceiptResult(rawText: '', imagePath: saved);
    }
    final text = await _recognizer.processImage(InputImage.fromFilePath(saved));
    return parse(text.text, saved);
  }

  /// Örnek fiş görseliyle akışı çalıştırır. Önce gerçek metin tanımayı dener;
  /// ML Kit o platformda yoksa (örn. Apple Silicon simülatörü) fişin bilinen
  /// metnini kullanır. Ayrıştırma her iki durumda da aynı koddan geçer.
  Future<ReceiptResult> demo() async {
    // Web'de örnek fiş de gerçekten taranır: tarayıcı OCR'ı böylece
    // sunumda canlı olarak gösterilebiliyor.
    if (kIsWeb) {
      final data = await rootBundle.load('assets/ornek_fis.png');
      final bytes = data.buffer.asUint8List();
      if (isAvailable) {
        final text = await recognizeInBrowser(bytes);
        if (text.trim().isNotEmpty) return parse(text, '', bytes: bytes);
      }
      return parse(_sampleText, '', bytes: bytes);
    }

    final bytes = await rootBundle.load('assets/ornek_fis.png');
    final dir = await getApplicationDocumentsDirectory();
    final path = '${dir.path}/ornek_fis.png';
    await File(path).writeAsBytes(bytes.buffer.asUint8List(), flush: true);

    if (isAvailable) {
      try {
        final text =
            await _recognizer.processImage(InputImage.fromFilePath(path));
        if (text.text.trim().isNotEmpty) return parse(text.text, path);
      } catch (_) {
        // Metin tanıma başarısız; gömülü örnek metne düşülür.
      }
    }
    return parse(_sampleText, path);
  }

  static const _sampleText = '''MIGROS TICARET A.S.
KADIKOY SUBESI
Caferaga Mah. Moda Cad. No:42
VD: KADIKOY  VKN: 6220084339
TARIH: 20.12.2026  SAAT: 14:32
FIS NO: 0147  KASA: 03
SUT 1L 2 x 34,50   69,00
EKMEK TAM BUGDAY   12,50
YUMURTA 15 LI      89,90
DOMATES KG 1,250   62,40
TAVUK GOGUS       184,75
DETERJAN 3KG      129,90
ARA TOPLAM        548,45
KDV %10            54,85
TOPLAM            603,30
KREDI KARTI       603,30
BIZI TERCIH ETTIGINIZ ICIN TESEKKURLER''';

  /// Fotoğrafı uygulamanın kendi klasörüne kopyalar; geçici dosya silinse de
  /// fiş görseli gider kaydında kalsın diye.
  Future<String> _persist(XFile shot) async {
    final dir = await getApplicationDocumentsDirectory();
    final folder = Directory('${dir.path}/fisler');
    if (!folder.existsSync()) folder.createSync(recursive: true);
    final target =
        '${folder.path}/${DateTime.now().millisecondsSinceEpoch}.jpg';
    await File(shot.path).copy(target);
    return target;
  }

  /// Ham OCR metnini ayrıştırır. Ayrı bir fonksiyon olduğu için
  /// fotoğraf olmadan da test edilebilir.
  ReceiptResult parse(String raw, String imagePath, {Uint8List? bytes}) {
    final lines = raw
        .split('\n')
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .toList();

    return ReceiptResult(
      merchant: _findMerchant(lines),
      total: _findTotal(lines),
      date: _findDate(raw),
      rawText: raw,
      imagePath: imagePath,
      imageBytes: bytes,
    );
  }

  static final _amount = RegExp(r'(\d{1,3}(?:\.\d{3})*,\d{2}|\d+[.,]\d{2})');

  double? _toDouble(String s) {
    var t = s.trim();
    if (t.contains(',')) {
      t = t.replaceAll('.', '').replaceAll(',', '.');
    }
    return double.tryParse(t);
  }

  /// "TOPLAM" geçen satırdaki tutarı arar. Ara toplam ve KDV satırları
  /// atlanır; bulunamazsa fişteki en büyük tutar kullanılır.
  double? _findTotal(List<String> lines) {
    final skip = RegExp(r'ARA\s*TOPLAM|KDV|TOPKDV|İSKONTO|INDIRIM');
    for (var i = 0; i < lines.length; i++) {
      final up = _upper(lines[i]);
      if (!up.contains('TOPLAM') && !up.contains('TUTAR')) continue;
      if (skip.hasMatch(up)) continue;

      final here = _amount.allMatches(lines[i]).toList();
      if (here.isNotEmpty) return _toDouble(here.last.group(0)!);
      if (i + 1 < lines.length) {
        final next = _amount.allMatches(lines[i + 1]).toList();
        if (next.isNotEmpty) return _toDouble(next.last.group(0)!);
      }
    }

    final all = <double>[];
    for (final l in lines) {
      for (final m in _amount.allMatches(l)) {
        final v = _toDouble(m.group(0)!);
        if (v != null) all.add(v);
      }
    }
    if (all.isEmpty) return null;
    all.sort();
    return all.last;
  }

  static final _dateRe = RegExp(r'(\d{1,2})[./-](\d{1,2})[./-](\d{2,4})');

  DateTime? _findDate(String raw) {
    final m = _dateRe.firstMatch(raw);
    if (m == null) return null;
    final d = int.tryParse(m.group(1)!) ?? 1;
    final mo = int.tryParse(m.group(2)!) ?? 1;
    var y = int.tryParse(m.group(3)!) ?? DateTime.now().year;
    if (y < 100) y += 2000;
    if (mo < 1 || mo > 12 || d < 1 || d > 31) return null;
    return DateTime(y, mo, d);
  }

  /// Bilinen zincirleri önce arar; bulamazsa fişin üst kısmındaki
  /// ilk anlamlı satırı mağaza adı kabul eder.
  String? _findMerchant(List<String> lines) {
    for (final l in lines.take(8)) {
      final up = _upper(l);
      for (final name in _knownStores.keys) {
        if (up.contains(name)) return _knownStores[name];
      }
    }
    for (final l in lines.take(5)) {
      final clean = l.replaceAll(RegExp(r'[^A-Za-zÇĞİÖŞÜçğıöşü ]'), '').trim();
      if (clean.length >= 3 && !_upper(clean).contains('FIS')) {
        return _titleCase(clean);
      }
    }
    return null;
  }

  static const _knownStores = {
    'MIGROS': 'Migros',
    'MİGROS': 'Migros',
    'A101': 'A101',
    'BIM': 'BİM',
    'BİM': 'BİM',
    'SOK': 'Şok Market',
    'ŞOK': 'Şok Market',
    'CARREFOUR': 'CarrefourSA',
    'MACRO': 'Macrocenter',
    'FILE': 'File Market',
    'SHELL': 'Shell',
    'OPET': 'Opet',
    'PETROL OFISI': 'Petrol Ofisi',
    'ECZANE': 'Eczane',
    'STARBUCKS': 'Starbucks',
    'MCDONALD': "McDonald's",
    'BURGER KING': 'Burger King',
    'DECATHLON': 'Decathlon',
    'TEKNOSA': 'Teknosa',
    'MEDIA MARKT': 'MediaMarkt',
    'LC WAIKIKI': 'LC Waikiki',
    'ZARA': 'Zara',
    'DEFACTO': 'DeFacto',
    'WATSONS': 'Watsons',
    'GRATIS': 'Gratis',
  };

  /// Mağaza adından harcama kategorisini tahmin eder.
  static ExpenseCategory guessCategory(String? merchant) {
    final m = _upper(merchant ?? '');
    bool has(List<String> keys) => keys.any(m.contains);

    if (has([
      'MIGROS',
      'MİGROS',
      'A101',
      'BIM',
      'BİM',
      'ŞOK',
      'SOK',
      'CARREFOUR',
      'MACRO',
      'FILE',
      'MARKET'
    ])) {
      return ExpenseCategory.market;
    }
    if (has([
      'SHELL',
      'OPET',
      'PETROL',
      'BP',
      'TOTAL',
      'OTOPARK',
      'UBER',
      'TAKSI',
      'METRO İSTANBUL',
      'İETT'
    ])) {
      return ExpenseCategory.ulasim;
    }
    if (has([
      'STARBUCKS',
      'MCDONALD',
      'BURGER',
      'KAHVE',
      'CAFE',
      'RESTAURANT',
      'LOKANTA',
      'PIZZA',
      'YEMEK',
      'DOMINO'
    ])) {
      return ExpenseCategory.yemek;
    }
    if (has(['ECZANE', 'HASTANE', 'DIS', 'DİŞ', 'KLINIK', 'OPTIK'])) {
      return ExpenseCategory.saglik;
    }
    if (has([
      'ZARA',
      'LC WAIKIKI',
      'DEFACTO',
      'KOTON',
      'MAVI',
      'DECATHLON',
      'BERSHKA',
      'PULL'
    ])) {
      return ExpenseCategory.giyim;
    }
    if (has([
      'BEDAS',
      'BEDAŞ',
      'İSKİ',
      'ISKI',
      'IGDAS',
      'İGDAŞ',
      'TURKCELL',
      'VODAFONE',
      'TELEKOM',
      'FATURA'
    ])) {
      return ExpenseCategory.fatura;
    }
    if (has(['SINEMA', 'STEAM', 'NETFLIX', 'SPOTIFY', 'OYUN'])) {
      return ExpenseCategory.eglence;
    }
    return ExpenseCategory.diger;
  }

  static String _upper(String s) =>
      s.toUpperCase().replaceAll('i', 'İ').replaceAll('ı', 'I');

  String _titleCase(String s) => s
      .split(' ')
      .where((w) => w.isNotEmpty)
      .map((w) => w[0].toUpperCase() + w.substring(1).toLowerCase())
      .join(' ');

  void dispose() => _recognizerCache?.close();
}
