// Ortak dosya | Melike Çağıran & Buse Çaltepe
import 'package:flutter/material.dart';
import '../core/app_theme.dart';
import '../core/formatters.dart';
import 'models/models.dart';

/// Uygulamanın tek veri kaynağı. Veritabanı bağlanana kadar tüm kayıtlar
/// burada bellekte tutulur.
class AppStore extends ChangeNotifier {
  AppStore._();
  static final AppStore instance = AppStore._();

  AppUser user = const AppUser(
    fullName: 'Melike & Buse',
    email: 'melikebuse@networth.app',
    memberSince: 'Mart 2026',
  );

  bool isLoggedIn = false;
  bool notificationsEnabled = true;
  bool biometricEnabled = false;
  String currency = '₺ TRY';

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

  final List<CreditCard> cards = [
    CreditCard(
      id: 'c1',
      bankName: 'Yapı Kredi',
      nickname: 'World Kart',
      last4: '4821',
      holder: 'MELIKE CAGIRAN',
      brand: CardBrand.visa,
      limit: 45000,
      currentDebt: 14200,
      minPayment: 2130,
      statementDate: DateTime(DateTime.now().year, DateTime.now().month, 5),
      dueDate: DateTime(DateTime.now().year, DateTime.now().month, 15),
      gradient: [Color(0xFF1B3A6B), Color(0xFF2F6FB5)],
    ),
    CreditCard(
      id: 'c2',
      bankName: 'Garanti BBVA',
      nickname: 'Bonus',
      last4: '7390',
      holder: 'MELIKE CAGIRAN',
      brand: CardBrand.mastercard,
      limit: 60000,
      currentDebt: 8350,
      minPayment: 1253,
      statementDate: DateTime(DateTime.now().year, DateTime.now().month, 12),
      dueDate: DateTime(DateTime.now().year, DateTime.now().month, 22),
      gradient: [Color(0xFF4B2E83), Color(0xFF8257D9)],
    ),
    CreditCard(
      id: 'c3',
      bankName: 'Akbank',
      nickname: 'Axess',
      last4: '1546',
      holder: 'BUSE CALTEPE',
      brand: CardBrand.troy,
      limit: 25000,
      currentDebt: 21800,
      minPayment: 3270,
      statementDate: DateTime(DateTime.now().year, DateTime.now().month, 20),
      dueDate: DateTime(DateTime.now().year, DateTime.now().month + 1, 1),
      gradient: [Color(0xFF8A3B12), Color(0xFFD9772B)],
    ),
  ];

  final List<Expense> expenses = [
    Expense(
        id: 'e1',
        merchant: 'Migros',
        amount: 1247.80,
        category: ExpenseCategory.market,
        date: DateTime.now().subtract(const Duration(days: 1)),
        cardId: 'c1',
        fromReceipt: true),
    Expense(
        id: 'e2',
        merchant: 'Shell',
        amount: 2400.00,
        category: ExpenseCategory.ulasim,
        date: DateTime.now().subtract(const Duration(days: 2)),
        cardId: 'c2'),
    Expense(
        id: 'e3',
        merchant: 'Starbucks',
        amount: 178.00,
        category: ExpenseCategory.yemek,
        date: DateTime.now().subtract(const Duration(days: 2)),
        cardId: 'c1'),
    Expense(
        id: 'e4',
        merchant: 'Zara',
        amount: 1890.00,
        category: ExpenseCategory.giyim,
        date: DateTime.now().subtract(const Duration(days: 4)),
        cardId: 'c2'),
    Expense(
        id: 'e5',
        merchant: 'A101',
        amount: 672.30,
        category: ExpenseCategory.market,
        date: DateTime.now().subtract(const Duration(days: 5)),
        cardId: 'c3',
        fromReceipt: true),
    Expense(
        id: 'e6',
        merchant: 'BEDAŞ',
        amount: 742.50,
        category: ExpenseCategory.fatura,
        date: DateTime.now().subtract(const Duration(days: 6))),
    Expense(
        id: 'e7',
        merchant: 'Uber',
        amount: 312.40,
        category: ExpenseCategory.ulasim,
        date: DateTime.now().subtract(const Duration(days: 7)),
        cardId: 'c1'),
    Expense(
        id: 'e8',
        merchant: 'Yemeksepeti',
        amount: 285.00,
        category: ExpenseCategory.yemek,
        date: DateTime.now().subtract(const Duration(days: 8)),
        cardId: 'c3'),
    Expense(
        id: 'e9',
        merchant: 'Eczane Pelin',
        amount: 256.70,
        category: ExpenseCategory.saglik,
        date: DateTime.now().subtract(const Duration(days: 9))),
    Expense(
        id: 'e10',
        merchant: 'Steam',
        amount: 549.00,
        category: ExpenseCategory.eglence,
        date: DateTime.now().subtract(const Duration(days: 11)),
        cardId: 'c2'),
    Expense(
        id: 'e11',
        merchant: 'Şok Market',
        amount: 384.50,
        category: ExpenseCategory.market,
        date: DateTime.now().subtract(const Duration(days: 12)),
        cardId: 'c3',
        fromReceipt: true),
    Expense(
        id: 'e12',
        merchant: 'Decathlon',
        amount: 1150.00,
        category: ExpenseCategory.giyim,
        date: DateTime.now().subtract(const Duration(days: 14)),
        cardId: 'c1'),
    Expense(
        id: 'e13',
        merchant: 'Metro İstanbul',
        amount: 150.00,
        category: ExpenseCategory.ulasim,
        date: DateTime.now().subtract(const Duration(days: 15))),
    Expense(
        id: 'e14',
        merchant: 'Diş Hekimi',
        amount: 3500.00,
        category: ExpenseCategory.saglik,
        date: DateTime.now().subtract(const Duration(days: 18)),
        cardId: 'c2'),
    Expense(
        id: 'e15',
        merchant: 'Burger King',
        amount: 420.00,
        category: ExpenseCategory.yemek,
        date: DateTime.now().subtract(const Duration(days: 20)),
        cardId: 'c3'),
    Expense(
        id: 'e16',
        merchant: 'CarrefourSA',
        amount: 913.60,
        category: ExpenseCategory.market,
        date: DateTime.now().subtract(const Duration(days: 22)),
        cardId: 'c1',
        fromReceipt: true),
  ];

  double monthlyBudget = 20000;

  final List<double> netWorthHistory = [
    1180000,
    1215000,
    1268000,
    1301000,
    1372000,
    1448000
  ];
  final List<String> last6Months = ['Tem', 'Ağu', 'Eyl', 'Eki', 'Kas', 'Ara'];
  final List<double> monthlyIncome = [32000, 32000, 35000, 35000, 38000, 38000];
  final List<double> monthlyExpense = [
    24300,
    27100,
    22800,
    29400,
    25600,
    23900
  ];

  double get totalCardDebt => cards.fold(0.0, (s, c) => s + c.currentDebt);
  double get totalCardLimit => cards.fold(0.0, (s, c) => s + c.limit);
  double get cardUtilization =>
      totalCardLimit == 0 ? 0 : totalCardDebt / totalCardLimit;
  double get totalMinPayment => cards.fold(0.0, (s, c) => s + c.minPayment);

  /// Varlıklardan hem kredi/taksit borçları hem kart borçları düşülür.
  double get totalLiabilities => totalDebts + totalCardDebt;

  List<Expense> get recentExpenses {
    final list = [...expenses]..sort((a, b) => b.date.compareTo(a.date));
    return list;
  }

  double get expensesThisMonth {
    final now = DateTime.now();
    return expenses
        .where((e) => e.date.year == now.year && e.date.month == now.month)
        .fold(0.0, (s, e) => s + e.amount);
  }

  Map<ExpenseCategory, double> get expensesByCategory {
    final map = <ExpenseCategory, double>{};
    for (final e in expenses) {
      map[e.category] = (map[e.category] ?? 0) + e.amount;
    }
    final entries = map.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return {for (final e in entries) e.key: e.value};
  }

  double get budgetUsage =>
      monthlyBudget == 0 ? 0 : (expensesThisMonth / monthlyBudget);

  CreditCard? cardById(String? id) {
    if (id == null) return null;
    for (final c in cards) {
      if (c.id == id) return c;
    }
    return null;
  }

  List<Expense> expensesOfCard(String cardId) =>
      recentExpenses.where((e) => e.cardId == cardId).toList();

  double get totalAssets => assets.fold(0.0, (s, a) => s + a.value);
  double get totalDebts => debts.fold(0.0, (s, d) => s + d.remaining);
  double get netWorth => totalAssets - totalLiabilities;

  double get monthlySubscriptionCost => subscriptions
      .where((s) => s.active)
      .fold(0.0, (s, e) => s + e.monthlyCost);
  double get unpaidBillsTotal =>
      bills.where((b) => !b.isPaid).fold(0.0, (s, b) => s + b.amount);
  double get monthlyDebtPayment =>
      debts.fold(0.0, (s, d) => s + d.monthlyPayment);

  /// Okundu işaretlenen bildirimlerin kimlikleri.
  final Set<String> _readNotifications = {};

  /// Uygulama açıldığındaki toplam borç; azalma bildirimini üretmek için.
  double? _startLiabilities;

  /// Bildirimler sabit bir listeden değil, o anki verilerden üretilir:
  /// gecikmiş fatura, dolan kart limiti, aşılan bütçe, yaklaşan ödemeler,
  /// azalan borç ve kayıt hatırlatmaları.
  List<AppNotification> get notifications {
    _startLiabilities ??= totalLiabilities;
    final now = DateTime.now();
    final list = <AppNotification>[];

    void add(String id, String title, String body, IconData icon, Color color,
        DateTime date) {
      list.add(AppNotification(
        id: id,
        title: title,
        body: body,
        date: date,
        icon: icon,
        color: color,
        unread: !_readNotifications.contains(id),
      ));
    }

    // Gecikmiş faturalar
    for (final b in bills.where((b) => b.isOverdue)) {
      add(
          'bill-late-${b.id}',
          '${b.name} faturası gecikti',
          '${b.provider} faturasının son ödeme tarihi '
              '${Fmt.relativeDays(b.dueDate).toLowerCase()}. Tutar ${Fmt.money(b.amount)}.',
          Icons.warning_amber_rounded,
          AppColors.danger,
          b.dueDate);
    }

    // Borç azalması
    final start = _startLiabilities!;
    if (totalLiabilities < start - 1) {
      add(
          'debt-down',
          'Borcun azalıyor',
          'Bu oturumda ${Fmt.money(start - totalLiabilities)} ödedin. '
              'Toplam borcun ${Fmt.money(totalLiabilities)}.',
          Icons.trending_down,
          AppColors.primary,
          now);
    }

    // Kart limiti dolmak üzere
    for (final c in cards.where((c) => c.utilization > 0.8)) {
      add(
          'card-full-${c.id}',
          '${c.nickname} limitine yaklaştın',
          'Limitin %${(c.utilization * 100).toStringAsFixed(0)} kadarı kullanıldı. '
              'Kalan ${Fmt.money(c.available)}.',
          Icons.credit_card_off_outlined,
          AppColors.danger,
          now);
    }

    // Bütçe durumu
    final usage = budgetUsage;
    if (usage > 1) {
      add(
          'budget-over',
          'Aylık bütçeyi aştın',
          'Bu ay ${Fmt.money(expensesThisMonth)} harcadın, bütçen ${Fmt.money(monthlyBudget)}.',
          Icons.error_outline,
          AppColors.danger,
          now);
    } else if (usage > 0.8) {
      add(
          'budget-near',
          'Bütçenin sonuna yaklaştın',
          'Bütçenin %${(usage * 100).toStringAsFixed(0)} kadarını kullandın. '
              'Kalan ${Fmt.money(monthlyBudget - expensesThisMonth)}.',
          Icons.pie_chart_outline,
          AppColors.warning,
          now);
    }

    // Yaklaşan kart ekstresi
    for (final c in cards.where((c) => c.currentDebt > 0)) {
      final days = c.dueDate.difference(now).inDays;
      if (days >= 0 && days <= 3) {
        add(
            'card-due-${c.id}',
            '${c.nickname} son ödeme yaklaşıyor',
            'Ekstre ${Fmt.money(c.currentDebt)}, asgari ${Fmt.money(c.minPayment)}. '
                'Son ödemeye ${Fmt.relativeDays(c.dueDate).toLowerCase()}.',
            Icons.event_outlined,
            AppColors.warning,
            c.dueDate);
      }
    }

    // Yaklaşan kredi taksiti
    for (final d in debts) {
      final days = d.nextDueDate.difference(now).inDays;
      if (days >= 0 && days <= 5) {
        add(
            'debt-due-${d.id}',
            '${d.name} taksiti yaklaşıyor',
            '${Fmt.money(d.monthlyPayment)} tutarındaki taksit için '
                '${Fmt.relativeDays(d.nextDueDate).toLowerCase()}.',
            Icons.schedule,
            AppColors.warning,
            d.nextDueDate);
      }
    }

    // Yenilenecek abonelikler
    for (final sub in subscriptions.where((s) => s.active)) {
      final days = sub.nextRenewal.difference(now).inDays;
      if (days >= 0 && days <= 3) {
        add(
            'sub-${sub.id}',
            '${sub.name} yenilenecek',
            '${Fmt.money(sub.price)} tutarındaki aboneliğin yenilenmesine '
                '${Fmt.relativeDays(sub.nextRenewal).toLowerCase()}.',
            Icons.autorenew,
            AppColors.info,
            sub.nextRenewal);
      }
    }

    // Harcama kaydı hatırlatması
    final today = expenses.where((e) =>
        e.date.year == now.year &&
        e.date.month == now.month &&
        e.date.day == now.day);
    if (today.isEmpty) {
      add(
          'log-today',
          'Harcamalarını kaydetmeyi unutma',
          'Bugün için kayıtlı harcaman yok. Fişini tarayarak saniyeler içinde ekleyebilirsin.',
          Icons.note_add_outlined,
          AppColors.info,
          now);
    }

    // Fiş tarama ipucu
    final scanned = expenses.where((e) =>
        e.fromReceipt && e.date.isAfter(now.subtract(const Duration(days: 7))));
    if (scanned.isEmpty) {
      add(
          'scan-tip',
          'Fiş tarama çok daha hızlı',
          'Bu hafta hiç fiş taramadın. Market fişini çek, tutar ve tarih kendiliğinden dolsun.',
          Icons.document_scanner_outlined,
          AppColors.primary,
          now);
    }

    // Portföy hareketi
    final first = netWorthHistory.first;
    final last = netWorthHistory.last;
    if (last > first) {
      add(
          'nw-up',
          'Net değerin arttı',
          'Son 6 ayda ${Fmt.money(last - first)} arttı '
              '(%${((last - first) / first * 100).toStringAsFixed(1)}).',
          Icons.trending_up,
          AppColors.primary,
          now);
    }

    list.sort((a, b) {
      if (a.unread != b.unread) return a.unread ? -1 : 1;
      return b.date.compareTo(a.date);
    });
    return list;
  }

  int get unreadNotificationCount =>
      notifications.where((n) => n.unread).length;

  Map<AssetType, double> get assetBreakdown {
    final map = <AssetType, double>{};
    for (final a in assets) {
      map[a.type] = (map[a.type] ?? 0) + a.value;
    }
    return map;
  }

  /// Fatura, abonelik ve kredi taksitlerini tek listede toplayıp tarihe göre sıralar.
  List<UpcomingPayment> get upcomingPayments {
    final list = <UpcomingPayment>[];
    for (final b in bills.where((b) => !b.isPaid)) {
      list.add(UpcomingPayment(
          b.name, b.provider, b.amount, b.dueDate, b.icon, AppColors.purple));
    }
    for (final s in subscriptions.where((s) => s.active)) {
      list.add(UpcomingPayment(
          s.name, 'Abonelik', s.price, s.nextRenewal, s.icon, s.color));
    }
    for (final d in debts) {
      list.add(UpcomingPayment(d.name, d.creditor, d.monthlyPayment,
          d.nextDueDate, Icons.credit_card, AppColors.danger));
    }
    list.sort((a, b) => a.date.compareTo(b.date));
    return list;
  }

  void login() {
    isLoggedIn = true;
    notifyListeners();
  }

  void logout() {
    isLoggedIn = false;
    notifyListeners();
  }

  void addCard(CreditCard c) {
    cards.add(c);
    notifyListeners();
  }

  void removeCard(String id) {
    cards.removeWhere((c) => c.id == id);
    for (var i = expenses.length - 1; i >= 0; i--) {
      if (expenses[i].cardId == id) expenses.removeAt(i);
    }
    notifyListeners();
  }

  /// Karta ödeme yapar; borç azalır, kullanılabilir limit artar.
  void payCard(String id, double amount) {
    final i = cards.indexWhere((c) => c.id == id);
    if (i == -1) return;
    final c = cards[i];
    final newDebt = (c.currentDebt - amount).clamp(0.0, c.limit);
    cards[i] = c.copyWith(
      currentDebt: newDebt,
      minPayment: newDebt == 0 ? 0 : c.minPayment,
    );
    notifyListeners();
  }

  void addExpense(Expense e) {
    expenses.add(e);
    final card = cardById(e.cardId);
    if (card != null) {
      final i = cards.indexOf(card);
      cards[i] = card.copyWith(
          currentDebt: (card.currentDebt + e.amount).clamp(0.0, card.limit));
    }
    notifyListeners();
  }

  void removeExpense(String id) {
    expenses.removeWhere((e) => e.id == id);
    notifyListeners();
  }

  void setBudget(double v) {
    monthlyBudget = v;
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

  /// Bir taksiti ödenmiş sayar: ödenen tutarı ve taksit sayısını artırıp
  /// sonraki ödeme tarihini bir ay ileri alır.
  void payInstallment(String id) {
    final i = debts.indexWhere((d) => d.id == id);
    if (i == -1) return;
    final d = debts[i];
    if (d.paidInstallments >= d.totalInstallments) return;
    debts[i] = Debt(
      id: d.id,
      name: d.name,
      creditor: d.creditor,
      totalAmount: d.totalAmount,
      paidAmount: (d.paidAmount + d.monthlyPayment).clamp(0, d.totalAmount),
      totalInstallments: d.totalInstallments,
      paidInstallments: d.paidInstallments + 1,
      monthlyPayment: d.monthlyPayment,
      nextDueDate: DateTime(
          d.nextDueDate.year, d.nextDueDate.month + 1, d.nextDueDate.day),
      interestRate: d.interestRate,
    );
    notifyListeners();
  }

  void markAllNotificationsRead() {
    _readNotifications.addAll(notifications.map((n) => n.id));
    notifyListeners();
  }

  void markNotificationRead(String id) {
    _readNotifications.add(id);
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
