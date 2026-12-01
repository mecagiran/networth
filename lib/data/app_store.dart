import 'package:flutter/material.dart';
import '../core/app_theme.dart';
import 'models/models.dart';

/// ---------------------------------------------------------------
/// APP STORE  (basit state yonetimi)
/// Veritabani entegrasyonu henuz yok; bu sinif tum mock verileri
/// bellekte tutar ve ChangeNotifier sayesinde ekranlari gunceller.
/// Ekle / sil / odendi isaretle islemleri gercekten calisir.
/// Ileride sadece bu dosyanin govdesi Firestore cagrilariyla
/// degistirilecek, ekranlara dokunulmayacak.
/// ---------------------------------------------------------------
class AppStore extends ChangeNotifier {
  AppStore._();
  static final AppStore instance = AppStore._();

  /// InheritedNotifier yerine statik erisim: her ekran AppStore.instance
  /// uzerinden ayni veri kaynagini okur.
  AppUser user = const AppUser(
    fullName: 'Melike & Buse',
    email: 'melikebuse@networth.app',
    memberSince: 'Mart 2026',
  );

  bool isLoggedIn = false;
  bool notificationsEnabled = true;
  bool biometricEnabled = false;
  String currency = '₺ TRY';

  // ------------------------- VARLIKLAR -------------------------
  final List<Asset> assets = [
    Asset(
      id: 'a1',
      name: 'Ziraat Vadesiz',
      type: AssetType.bank,
      value: 48250,
      changePct: 2.4,
      note: 'Maaş hesabı',
      history: [32000, 35500, 39000, 41200, 45800, 48250],
    ),
    Asset(
      id: 'a2',
      name: 'Cüzdandaki Nakit',
      type: AssetType.cash,
      value: 3200,
      changePct: -12.5,
      note: 'Günlük harcama',
      history: [5200, 4800, 4100, 3900, 3650, 3200],
    ),
    Asset(
      id: 'a3',
      name: 'BIST Hisse Portföyü',
      type: AssetType.investment,
      value: 126400,
      changePct: 8.1,
      note: 'THYAO, ASELS, TUPRS',
      history: [92000, 98500, 104000, 112000, 117000, 126400],
    ),
    Asset(
      id: 'a4',
      name: 'Bitcoin (0.11 BTC)',
      type: AssetType.crypto,
      value: 41800,
      changePct: -4.3,
      note: 'Binance',
      history: [38000, 44000, 47500, 45000, 43700, 41800],
    ),
    Asset(
      id: 'a5',
      name: 'Kadıköy Daire (1/4 hisse)',
      type: AssetType.realEstate,
      value: 820000,
      changePct: 1.2,
      note: 'Miras payı',
      history: [760000, 770000, 785000, 795000, 810000, 820000],
    ),
    Asset(
      id: 'a6',
      name: 'Fiat Egea 2019',
      type: AssetType.vehicle,
      value: 615000,
      changePct: -0.8,
      note: '82.000 km',
      history: [650000, 645000, 638000, 630000, 620000, 615000],
    ),
  ];

  // -------------------------- BORÇLAR --------------------------
  final List<Debt> debts = [
    Debt(
      id: 'd1',
      name: 'Taşıt Kredisi',
      creditor: 'Garanti BBVA',
      totalAmount: 240000,
      paidAmount: 96000,
      totalInstallments: 36,
      paidInstallments: 14,
      monthlyPayment: 6800,
      nextDueDate: DateTime.now().add(const Duration(days: 4)),
      interestRate: 2.19,
    ),
    Debt(
      id: 'd2',
      name: 'Kredi Kartı Ekstresi',
      creditor: 'Yapı Kredi World',
      totalAmount: 18400,
      paidAmount: 4200,
      totalInstallments: 1,
      paidInstallments: 0,
      monthlyPayment: 18400,
      nextDueDate: DateTime.now().add(const Duration(days: 9)),
      interestRate: 4.25,
    ),
    Debt(
      id: 'd3',
      name: 'Telefon Taksiti',
      creditor: 'Vatan Bilgisayar',
      totalAmount: 36000,
      paidAmount: 24000,
      totalInstallments: 12,
      paidInstallments: 8,
      monthlyPayment: 3000,
      nextDueDate: DateTime.now().add(const Duration(days: 17)),
    ),
    Debt(
      id: 'd4',
      name: 'Arkadaş Borcu (Mert)',
      creditor: 'Kişisel',
      totalAmount: 5000,
      paidAmount: 2000,
      totalInstallments: 5,
      paidInstallments: 2,
      monthlyPayment: 1000,
      nextDueDate: DateTime.now().add(const Duration(days: 23)),
    ),
  ];

  // ------------------------ ABONELİKLER ------------------------
  final List<Subscription> subscriptions = [
    Subscription(
      id: 's1',
      name: 'Netflix Standart',
      category: 'Eğlence',
      price: 229.99,
      period: 'Aylık',
      nextRenewal: DateTime.now().add(const Duration(days: 3)),
      color: Color(0xFFE50914),
      icon: Icons.movie_outlined,
    ),
    Subscription(
      id: 's2',
      name: 'Spotify Premium',
      category: 'Müzik',
      price: 99.99,
      period: 'Aylık',
      nextRenewal: DateTime.now().add(const Duration(days: 11)),
      color: Color(0xFF1DB954),
      icon: Icons.headphones_outlined,
    ),
    Subscription(
      id: 's3',
      name: 'iCloud+ 200GB',
      category: 'Depolama',
      price: 59.99,
      period: 'Aylık',
      nextRenewal: DateTime.now().add(const Duration(days: 6)),
      color: Color(0xFF5B8CFF),
      icon: Icons.cloud_outlined,
    ),
    Subscription(
      id: 's4',
      name: 'YouTube Premium',
      category: 'Eğlence',
      price: 119.99,
      period: 'Aylık',
      nextRenewal: DateTime.now().add(const Duration(days: 19)),
      color: Color(0xFFFF0000),
      icon: Icons.play_circle_outline,
    ),
    Subscription(
      id: 's5',
      name: 'GitHub Copilot',
      category: 'Yazılım',
      price: 3600,
      period: 'Yıllık',
      nextRenewal: DateTime.now().add(const Duration(days: 142)),
      color: Color(0xFFA78BFA),
      icon: Icons.code,
    ),
    Subscription(
      id: 's6',
      name: 'Spor Salonu',
      category: 'Sağlık',
      price: 850,
      period: 'Aylık',
      nextRenewal: DateTime.now().add(const Duration(days: 14)),
      color: Color(0xFFFFB454),
      icon: Icons.fitness_center,
      active: false,
    ),
  ];

  // ------------------------- FATURALAR -------------------------
  final List<Bill> bills = [
    Bill(
      id: 'b1',
      name: 'Elektrik',
      provider: 'BEDAŞ',
      amount: 742.50,
      dueDate: DateTime.now().add(const Duration(days: 2)),
      isPaid: false,
      icon: Icons.bolt_outlined,
    ),
    Bill(
      id: 'b2',
      name: 'Su',
      provider: 'İSKİ',
      amount: 318.20,
      dueDate: DateTime.now().add(const Duration(days: 5)),
      isPaid: false,
      icon: Icons.water_drop_outlined,
    ),
    Bill(
      id: 'b3',
      name: 'İnternet',
      provider: 'Türk Telekom',
      amount: 529.00,
      dueDate: DateTime.now().subtract(const Duration(days: 2)),
      isPaid: false,
      icon: Icons.wifi,
    ),
    Bill(
      id: 'b4',
      name: 'Doğalgaz',
      provider: 'İGDAŞ',
      amount: 1240.80,
      dueDate: DateTime.now().add(const Duration(days: 12)),
      isPaid: false,
      icon: Icons.local_fire_department_outlined,
    ),
    Bill(
      id: 'b5',
      name: 'Cep Telefonu',
      provider: 'Turkcell',
      amount: 389.90,
      dueDate: DateTime.now().subtract(const Duration(days: 8)),
      isPaid: true,
      icon: Icons.smartphone_outlined,
    ),
    Bill(
      id: 'b6',
      name: 'Aidat',
      provider: 'Site Yönetimi',
      amount: 1500.00,
      dueDate: DateTime.now().subtract(const Duration(days: 15)),
      isPaid: true,
      icon: Icons.apartment_outlined,
    ),
  ];

  // ------------------------ BİLDİRİMLER ------------------------
  final List<AppNotification> notifications = [
    AppNotification(
      title: 'İnternet faturası gecikti',
      body: 'Türk Telekom faturanızın son ödeme tarihi 2 gün önce doldu.',
      date: DateTime.now().subtract(const Duration(hours: 3)),
      icon: Icons.warning_amber_rounded,
      color: AppColors.danger,
      unread: true,
    ),
    AppNotification(
      title: 'Netflix 3 gün sonra yenilenecek',
      body: '229,99 ₺ tutarındaki abonelik otomatik yenilenecek.',
      date: DateTime.now().subtract(const Duration(hours: 9)),
      icon: Icons.autorenew,
      color: AppColors.info,
      unread: true,
    ),
    AppNotification(
      title: 'Portföyünüz %8,1 arttı',
      body: 'BIST hisse portföyünüz bu ay 9.400 ₺ değer kazandı.',
      date: DateTime.now().subtract(const Duration(days: 1)),
      icon: Icons.trending_up,
      color: AppColors.primary,
      unread: false,
    ),
    AppNotification(
      title: 'Taşıt kredisi taksiti yaklaşıyor',
      body: '4 gün içinde 6.800 ₺ ödemeniz bulunuyor.',
      date: DateTime.now().subtract(const Duration(days: 2)),
      icon: Icons.event_outlined,
      color: AppColors.warning,
      unread: false,
    ),
  ];

  /// Son 6 ayin net deger gecmisi -> Dashboard ve Raporlar grafikleri.
  final List<double> netWorthHistory = [1180000, 1215000, 1268000, 1301000, 1372000, 1448000];
  final List<String> last6Months = ['Tem', 'Ağu', 'Eyl', 'Eki', 'Kas', 'Ara'];
  final List<double> monthlyIncome = [32000, 32000, 35000, 35000, 38000, 38000];
  final List<double> monthlyExpense = [24300, 27100, 22800, 29400, 25600, 23900];

  // ------------------------ HESAPLAMALAR ------------------------
  double get totalAssets => assets.fold(0.0, (s, a) => s + a.value);
  double get totalDebts => debts.fold(0.0, (s, d) => s + d.remaining);
  double get netWorth => totalAssets - totalDebts;

  double get monthlySubscriptionCost =>
      subscriptions.where((s) => s.active).fold(0.0, (s, e) => s + e.monthlyCost);
  double get unpaidBillsTotal =>
      bills.where((b) => !b.isPaid).fold(0.0, (s, b) => s + b.amount);
  double get monthlyDebtPayment => debts.fold(0.0, (s, d) => s + d.monthlyPayment);
  int get unreadNotificationCount => notifications.where((n) => n.unread).length;

  /// Varlik turune gore toplam -> pasta grafik verisi.
  Map<AssetType, double> get assetBreakdown {
    final map = <AssetType, double>{};
    for (final a in assets) {
      map[a.type] = (map[a.type] ?? 0) + a.value;
    }
    return map;
  }

  /// Onumuzdeki 30 gun icinde odenecek her sey (fatura + abonelik + taksit),
  /// tarihe gore sirali. Dashboard'daki "Yaklasan Odemeler" listesi.
  List<UpcomingPayment> get upcomingPayments {
    final list = <UpcomingPayment>[];
    for (final b in bills.where((b) => !b.isPaid)) {
      list.add(UpcomingPayment(b.name, b.provider, b.amount, b.dueDate, b.icon, AppColors.purple));
    }
    for (final s in subscriptions.where((s) => s.active)) {
      list.add(UpcomingPayment(s.name, 'Abonelik', s.price, s.nextRenewal, s.icon, s.color));
    }
    for (final d in debts) {
      list.add(UpcomingPayment(
          d.name, d.creditor, d.monthlyPayment, d.nextDueDate, Icons.credit_card, AppColors.danger));
    }
    list.sort((a, b) => a.date.compareTo(b.date));
    return list;
  }

  // -------------------------- İŞLEMLER --------------------------
  void login() {
    isLoggedIn = true;
    notifyListeners();
  }

  void logout() {
    isLoggedIn = false;
    notifyListeners();
  }

  void addAsset(Asset a) {
    assets.add(a);
    notifyListeners();
  }

  void removeAsset(String id) {
    assets.removeWhere((a) => a.id == id);
    notifyListeners();
  }

  void addDebt(Debt d) {
    debts.add(d);
    notifyListeners();
  }

  void removeDebt(String id) {
    debts.removeWhere((d) => d.id == id);
    notifyListeners();
  }

  void addSubscription(Subscription s) {
    subscriptions.add(s);
    notifyListeners();
  }

  void removeSubscription(String id) {
    subscriptions.removeWhere((s) => s.id == id);
    notifyListeners();
  }

  void markBillPaid(String id) {
    final i = bills.indexWhere((b) => b.id == id);
    if (i != -1) bills[i] = bills[i].copyWith(isPaid: true);
    notifyListeners();
  }

  void toggleNotifications(bool v) {
    notificationsEnabled = v;
    notifyListeners();
  }

  void toggleBiometric(bool v) {
    biometricEnabled = v;
    notifyListeners();
  }

  String newId() => DateTime.now().microsecondsSinceEpoch.toString();
}

/// Dashboard'daki birlesik odeme takvimi satiri.
class UpcomingPayment {
  final String title;
  final String subtitle;
  final double amount;
  final DateTime date;
  final IconData icon;
  final Color color;
  const UpcomingPayment(
      this.title, this.subtitle, this.amount, this.date, this.icon, this.color);
}
