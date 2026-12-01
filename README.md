# NetWorth — Kişisel Varlık ve Bütçe Yönetim Uygulaması

Flutter ile geliştirilen; **varlık, borç, dijital abonelik ve fatura** takibini tek
ekranda birleştiren kişisel finans uygulamasıdır. Bu sürüm **Ara Rapor 2** teslimidir:
tüm ekranlar ve sayfa geçişleri tamamlanmıştır, veriler mock (örnek) veri katmanından gelir.

## Nasıl Çalıştırılır

```bash
flutter pub get
flutter run
```

Cihaz seçilmezse bağlı emülatör/simülatör kullanılır. Tarayıcıda çalıştırmak için:

```bash
flutter run -d chrome
```

**Gereksinim:** Flutter 3.27 veya üzeri (geliştirme Flutter 3.50.1 / Dart 3.14 ile yapılmıştır).

## Giriş Bilgileri

Giriş ekranı örnek bilgilerle hazır gelir; doğrudan **Giriş Yap**'a basmanız yeterlidir.

| Alan | Değer |
|------|-------|
| E-posta | demo@networth.app |
| Şifre | 123456 |

## Klasör Yapısı

```
lib/
├── main.dart                 # Uygulama girişi, tema ve dil ayarları
├── core/
│   ├── app_theme.dart        # Renk paleti ve tüm bileşen stilleri
│   ├── app_router.dart       # İsimli rota tablosu (named routes)
│   └── formatters.dart       # Para ve tarih biçimlendirme (tr_TR)
├── data/
│   ├── models/models.dart    # Asset, Debt, Subscription, Bill modelleri
│   └── app_store.dart        # Mock veri + ChangeNotifier tabanlı durum yönetimi
├── widgets/
│   ├── common.dart           # Kart, rozet, ilerleme çubuğu gibi ortak parçalar
│   └── charts.dart           # Halka, çizgi ve çubuk grafik bileşenleri
└── screens/                  # 18 ekran (aşağıdaki modül dağılımına göre)
```

## Modüller

**Modül 1 — Varlık ve Borç Yönetimi**
Ana Sayfa (Dashboard), Varlıklarım, Varlık Detayı, Varlık Ekle,
Borçlarım, Borç Detayı (taksit planı), Borç Ekle, Raporlar

**Modül 2 — Abonelik, Fatura ve Hesap Yönetimi**
Açılış, Giriş, Kayıt, Aboneliklerim, Abonelik Detayı, Abonelik Ekle,
Faturalarım, Fatura Detayı, Ödeme Takvimi, Bildirimler, Profil, Ayarlar

## Kullanılan Paketler

| Paket | Amaç |
|-------|------|
| `fl_chart` | Halka, çizgi ve çubuk grafikler |
| `intl` | Türkçe para (₺) ve tarih biçimlendirme |
| `flutter_localizations` | Takvim ve diyalogların Türkçeleştirilmesi |

## Bu Sürümde Olmayanlar (Final Teslimde Eklenecek)

- Veritabanı entegrasyonu (şu an veriler bellekte tutulur)
- Oturumun kalıcı tutulması (uygulama her açıldığında giriş istenir)
- Bildirim, kamera ve GPS gibi cihaz özellikleri
