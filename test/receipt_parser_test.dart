// Modül 2 — Abonelik, Fatura ve Hesap | Buse Çaltepe
import 'package:flutter_test/flutter_test.dart';
import 'package:networth/data/models/models.dart';
import 'package:networth/data/receipt_ocr.dart';

void main() {
  final ocr = ReceiptOcr.instance;

  group('Fiş ayrıştırma', () {
    test('TOPLAM satırını bulur, ARA TOPLAM ve KDV satırlarını atlar', () {
      const text = '''
MIGROS TICARET A.S.
TARIH: 20.12.2026
SUT 1L            69,00
ARA TOPLAM       548,45
KDV %10           54,85
TOPLAM           603,30
''';
      final r = ocr.parse(text, '/tmp/x.jpg');
      expect(r.total, 603.30);
      expect(r.merchant, 'Migros');
      expect(r.date, DateTime(2026, 12, 20));
    });

    test('binlik ayraçlı tutarı doğru okur', () {
      final r = ocr.parse('CARREFOUR\nTOPLAM 1.247,80', '/tmp/x.jpg');
      expect(r.total, 1247.80);
      expect(r.merchant, 'CarrefourSA');
    });

    test('TOPLAM satırı yoksa en büyük tutarı seçer', () {
      final r = ocr.parse('BIM\nEKMEK 12,50\nSUT 34,90\nPEYNIR 128,75', '/tmp/x.jpg');
      expect(r.total, 128.75);
      expect(r.merchant, 'BİM');
    });

    test('tutar bir sonraki satırdaysa onu alır', () {
      final r = ocr.parse('A101\nTOPLAM\n250,00', '/tmp/x.jpg');
      expect(r.total, 250.00);
    });

    test('iki haneli yılı 2000li yıllara çevirir', () {
      final r = ocr.parse('SOK\n05.03.26\nTOPLAM 99,90', '/tmp/x.jpg');
      expect(r.date, DateTime(2026, 3, 5));
    });

    test('geçersiz tarihi yok sayar', () {
      final r = ocr.parse('TOPLAM 10,00\n45.99.2026', '/tmp/x.jpg');
      expect(r.date, isNull);
    });

    test('bilinmeyen mağazada ilk anlamlı satırı kullanır', () {
      final r = ocr.parse('Mahalle Bakkali\nTOPLAM 45,00', '/tmp/x.jpg');
      expect(r.merchant, 'Mahalle Bakkali');
    });

    test('boş metinde tutar ve mağaza bulunamaz', () {
      final r = ocr.parse('', '/tmp/x.jpg');
      expect(r.total, isNull);
      expect(r.merchant, isNull);
      expect(r.isEmpty, isTrue);
    });
  });

  group('Kategori tahmini', () {
    test('market zincirleri Market kategorisine düşer', () {
      expect(ReceiptOcr.guessCategory('Migros'), ExpenseCategory.market);
      expect(ReceiptOcr.guessCategory('A101'), ExpenseCategory.market);
      expect(ReceiptOcr.guessCategory('CarrefourSA'), ExpenseCategory.market);
    });

    test('akaryakıt ve ulaşım Ulaşım kategorisine düşer', () {
      expect(ReceiptOcr.guessCategory('Shell'), ExpenseCategory.ulasim);
      expect(ReceiptOcr.guessCategory('Uber'), ExpenseCategory.ulasim);
    });

    test('eczane Sağlık, Starbucks Yeme & İçme olur', () {
      expect(ReceiptOcr.guessCategory('Eczane Pelin'), ExpenseCategory.saglik);
      expect(ReceiptOcr.guessCategory('Starbucks'), ExpenseCategory.yemek);
    });

    test('tanınmayan mağaza Diğer olur', () {
      expect(ReceiptOcr.guessCategory('Mahalle Bakkali'), ExpenseCategory.diger);
      expect(ReceiptOcr.guessCategory(null), ExpenseCategory.diger);
    });
  });
}
