// Modül 1 — Varlık, Borç ve Raporlama | Melike Çağıran
import 'package:flutter/material.dart';

import '../core/app_router.dart';
import '../core/app_theme.dart';
import '../core/formatters.dart';
import '../data/app_store.dart';
import '../data/models/models.dart';
import '../widgets/charts.dart';
import '../widgets/common.dart';
import '../widgets/credit_card_view.dart';
import 'bills/bill_list_screen.dart';
import 'cards/card_detail_screen.dart';
import 'expenses/expense_detail_screen.dart';

/// Ana sayfa: net değer, kartlar, bu ayın bütçesi, varlık dağılımı,
/// yaklaşan ödemeler, hızlı erişim ve son harcamalar.
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = AppStore.instance;
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        final upcoming = store.upcomingPayments.take(3).toList();
        final breakdown = {
          for (final e in store.assetBreakdown.entries) e.key.label: e.value
        };
        final usage = store.budgetUsage;
        final budgetColor = usage > 1
            ? AppColors.danger
            : (usage > 0.8 ? AppColors.warning : AppColors.primary);

        return Scaffold(
          appBar: AppBar(
            automaticallyImplyLeading: false,
            titleSpacing: 20,
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('Merhaba 👋',
                    style: TextStyle(
                        fontSize: 13, color: AppColors.textSecondary)),
                Text(store.user.fullName,
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.w700)),
              ],
            ),
            actions: [
              Stack(children: [
                IconButton(
                  icon: const Icon(Icons.notifications_outlined),
                  onPressed: () =>
                      Navigator.pushNamed(context, AppRoutes.notifications),
                ),
                if (store.unreadNotificationCount > 0)
                  Positioned(
                    right: 10,
                    top: 10,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(
                          color: AppColors.danger, shape: BoxShape.circle),
                      child: Text('${store.unreadNotificationCount}',
                          style: const TextStyle(
                              fontSize: 9,
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              height: 1)),
                    ),
                  ),
              ]),
              IconButton(
                icon: const Icon(Icons.pie_chart_outline),
                onPressed: () =>
                    Navigator.pushNamed(context, AppRoutes.reports),
              ),
              const SizedBox(width: 8),
            ],
          ),
          body: RefreshIndicator(
            color: AppColors.primary,
            backgroundColor: AppColors.surface,
            onRefresh: () => Future.delayed(const Duration(milliseconds: 700)),
            child: ListView(
              // Alt menü içeriğin üstüne bindiği için son kart
              // görünür kalsın diye çentik ve menü payı bırakılıyor.
              padding: EdgeInsets.only(
                  bottom: 96 + MediaQuery.paddingOf(context).bottom),
              children: _stagger([
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: _NetWorthCard(store: store),
                ),
                const SizedBox(height: 22),

                // --- Kartlar ---
                if (store.cards.isNotEmpty) ...[
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: SectionHeader(
                      title: 'Kartlarım',
                      actionLabel: 'Tümü',
                      onAction: () =>
                          Navigator.pushNamed(context, AppRoutes.cards),
                    ),
                  ),
                  SizedBox(
                    height: 154,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: store.cards.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 12),
                      itemBuilder: (_, i) => SizedBox(
                        width: 242,
                        child: CreditCardView(
                          card: store.cards[i],
                          compact: true,
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) =>
                                    CardDetailScreen(card: store.cards[i])),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 22),
                ],

                // --- Özet kutuları ---
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: Column(children: [
                    Row(children: [
                      Expanded(
                        child: StatTile(
                          label: 'Toplam Varlık',
                          value: Fmt.money(store.totalAssets),
                          icon: Icons.savings_outlined,
                          color: AppColors.primary,
                          sub: '${store.assets.length} kalem',
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: StatTile(
                          label: 'Toplam Borç',
                          value: Fmt.money(store.totalLiabilities),
                          icon: Icons.credit_card_outlined,
                          color: AppColors.danger,
                          sub: 'kredi + kart',
                        ),
                      ),
                    ]),
                    const SizedBox(height: 12),
                    Row(children: [
                      Expanded(
                        child: StatTile(
                          label: 'Bu Ay Harcama',
                          value: Fmt.money(store.expensesThisMonth),
                          icon: Icons.shopping_bag_outlined,
                          color: AppColors.warning,
                          sub: '${store.expenses.length} kayıt',
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: StatTile(
                          label: 'Aylık Abonelik',
                          value: Fmt.money(store.monthlySubscriptionCost),
                          icon: Icons.autorenew,
                          color: AppColors.info,
                          sub:
                              '${store.subscriptions.where((s) => s.active).length} aktif',
                        ),
                      ),
                    ]),
                  ]),
                ),
                const SizedBox(height: 22),

                // --- Bütçe ---
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: SectionHeader(
                    title: 'Aylık Bütçe',
                    actionLabel: 'Harcamalar',
                    onAction: () =>
                        Navigator.pushNamed(context, AppRoutes.expenses),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: AppCard(
                    padding: const EdgeInsets.all(18),
                    child: Column(children: [
                      Row(children: [
                        Text(Fmt.money(store.expensesThisMonth),
                            style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                                color: budgetColor)),
                        Text('  / ${Fmt.money(store.monthlyBudget)}',
                            style: const TextStyle(
                                color: AppColors.textMuted, fontSize: 13)),
                        const Spacer(),
                        Text('%${(usage * 100).toStringAsFixed(0)}',
                            style: TextStyle(
                                color: budgetColor,
                                fontSize: 15,
                                fontWeight: FontWeight.w800)),
                      ]),
                      const SizedBox(height: 12),
                      ProgressBar(value: usage, color: budgetColor, height: 9),
                    ]),
                  ),
                ),
                const SizedBox(height: 22),

                // --- Varlık dağılımı ---
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: SectionHeader(
                    title: 'Varlık Dağılımı',
                    actionLabel: 'Tümü',
                    onAction: () =>
                        Navigator.pushNamed(context, AppRoutes.assets),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: AppCard(
                    child: Column(children: [
                      DonutChart(
                        data: breakdown,
                        colors: AppColors.chartPalette,
                        centerLabel: 'Toplam',
                        centerValue: Fmt.compact(store.totalAssets),
                      ),
                      const SizedBox(height: 8),
                      const Divider(),
                      const SizedBox(height: 8),
                      ChartLegend(
                          data: breakdown, colors: AppColors.chartPalette),
                    ]),
                  ),
                ),
                const SizedBox(height: 22),

                // --- Yaklaşan ödemeler ---
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: SectionHeader(
                    title: 'Yaklaşan Ödemeler',
                    actionLabel: 'Takvim',
                    onAction: () =>
                        Navigator.pushNamed(context, AppRoutes.calendar),
                  ),
                ),
                ...upcoming.map((p) => Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                      child: PaymentRow(
                        icon: p.icon,
                        color: p.color,
                        title: p.title,
                        subtitle: p.subtitle,
                        amount: p.amount,
                        trailingNote: Fmt.relativeDays(p.date),
                      ),
                    )),
                const SizedBox(height: 14),

                // --- Hızlı erişim ---
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: SectionHeader(title: 'Hızlı Erişim'),
                ),
                // Sabit yükseklikli iki satır: GridView'ın hesapladığı fazla
                // boşluk olmadan dört sütunlu düzen.
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: Column(children: [
                    Row(children: [
                      _QuickAction(
                        icon: Icons.document_scanner_outlined,
                        label: 'Fiş Tara',
                        color: AppColors.primary,
                        onTap: () =>
                            Navigator.pushNamed(context, AppRoutes.receiptScan),
                      ),
                      _QuickAction(
                        icon: Icons.savings_outlined,
                        label: 'Varlıklar',
                        color: AppColors.primary,
                        onTap: () =>
                            Navigator.pushNamed(context, AppRoutes.assets),
                      ),
                      _QuickAction(
                        icon: Icons.credit_score_outlined,
                        label: 'Borçlar',
                        color: AppColors.danger,
                        onTap: () =>
                            Navigator.pushNamed(context, AppRoutes.debts),
                      ),
                      _QuickAction(
                        icon: Icons.autorenew,
                        label: 'Abonelik',
                        color: AppColors.info,
                        onTap: () =>
                            Navigator.pushNamed(context, AppRoutes.subs),
                      ),
                    ]),
                    const SizedBox(height: 12),
                    Row(children: [
                      _QuickAction(
                        icon: Icons.receipt_long_outlined,
                        label: 'Faturalar',
                        color: AppColors.purple,
                        onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const BillListScreen())),
                      ),
                      _QuickAction(
                        icon: Icons.insert_chart_outlined,
                        label: 'Raporlar',
                        color: AppColors.info,
                        onTap: () =>
                            Navigator.pushNamed(context, AppRoutes.reports),
                      ),
                      _QuickAction(
                        icon: Icons.calendar_month_outlined,
                        label: 'Takvim',
                        color: AppColors.warning,
                        onTap: () =>
                            Navigator.pushNamed(context, AppRoutes.calendar),
                      ),
                      _QuickAction(
                        icon: Icons.add_card,
                        label: 'Kart Ekle',
                        color: AppColors.purple,
                        onTap: () =>
                            Navigator.pushNamed(context, AppRoutes.cardForm),
                      ),
                    ]),
                  ]),
                ),
                const SizedBox(height: 22),

                // --- Son harcamalar ---
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: SectionHeader(
                    title: 'Son Harcamalar',
                    actionLabel: 'Tümü',
                    onAction: () =>
                        Navigator.pushNamed(context, AppRoutes.expenses),
                  ),
                ),
                ...store.recentExpenses.take(4).map((e) => Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                      child: PaymentRow(
                        icon: e.category.icon,
                        color: e.category.color,
                        title: e.merchant,
                        subtitle:
                            '${e.category.label} · ${Fmt.shortDate(e.date)}',
                        amount: e.amount,
                        trailingNote: e.fromReceipt ? 'fişten' : null,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => ExpenseDetailScreen(expense: e)),
                        ),
                      ),
                    )),
              ]),
            ),
          ),
        );
      },
    );
  }
}

/// Ana sayfanın en üstündeki net değer kartı.
class _NetWorthCard extends StatelessWidget {
  final AppStore store;
  const _NetWorthCard({required this.store});

  @override
  Widget build(BuildContext context) {
    final first = store.netWorthHistory.first;
    final last = store.netWorthHistory.last;
    final growth = (last - first) / first * 100;
    return Container(
      padding: const EdgeInsets.fromLTRB(22, 20, 22, 18),
      decoration: BoxDecoration(
        gradient: AppColors.heroGradient,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        boxShadow: AppShadows.tinted(AppColors.primaryDark),
      ),
      child: Stack(children: [
        // Zemindeki yumuşak ışık halkası
        Positioned(
          right: -46,
          top: -64,
          child: Container(
            width: 172,
            height: 172,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withValues(alpha: 0.07),
            ),
          ),
        ),
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            const Text('NET DEĞER',
                style: TextStyle(
                    color: AppColors.onHeroMuted,
                    fontSize: 10.5,
                    letterSpacing: 1.4,
                    fontWeight: FontWeight.w700)),
            const Spacer(),
            ChangeChip(pct: growth, onDark: true),
          ]),
          const SizedBox(height: 8),
          AnimatedMoney(
            value: store.netWorth,
            style: AppText.display.copyWith(color: AppColors.onHero),
          ),
          const SizedBox(height: 10),
          Row(children: [
            _heroPill('Varlık', Fmt.compact(store.totalAssets)),
            const SizedBox(width: 8),
            _heroPill('Borç', Fmt.compact(store.totalLiabilities)),
          ]),
          const SizedBox(height: 10),
          TrendLineChart(
            values: store.netWorthHistory,
            labels: store.last6Months,
            height: 144,
            color: AppColors.onHero,
            labelColor: AppColors.onHeroMuted,
            gridColor: AppColors.onHero.withValues(alpha: 0.18),
          ),
        ]),
      ]),
    );
  }

  Widget _heroPill(String label, String value) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.16),
          borderRadius: BorderRadius.circular(99),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Text('$label ',
              style: const TextStyle(
                  color: AppColors.onHeroMuted, fontSize: 11.5)),
          Text(value,
              style: AppText.money
                  .copyWith(color: AppColors.onHero, fontSize: 12.5)),
        ]),
      );
}

/// Bölümleri sırayla aşağıdan yukarı getirir; ekran tek seferde değil
/// kademeli olarak belirir.
/// Gecikme ilk birkaç bölümle sınırlı: aşağı hızlı kaydırıldığında alttaki
/// kartların "henüz belirmemiş" görünmesini önler.
List<Widget> _stagger(List<Widget> items) => [
      for (var i = 0; i < items.length; i++)
        FadeSlideIn(index: i > 5 ? 5 : i, child: items[i]),
    ];

class _QuickAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  const _QuickAction(
      {required this.icon,
      required this.label,
      required this.color,
      required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6),
        child: SizedBox(
          height: 96,
          child: AppCard(
            onTap: onTap,
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
            child:
                Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              IconBadge(icon: icon, color: color, size: 38),
              const SizedBox(height: 7),
              Text(label,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      fontSize: 10.5, color: AppColors.textSecondary)),
            ]),
          ),
        ),
      ),
    );
  }
}
