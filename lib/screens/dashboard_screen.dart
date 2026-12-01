import 'package:flutter/material.dart';

import '../core/app_router.dart';
import '../core/app_theme.dart';
import '../core/formatters.dart';
import '../data/app_store.dart';
import '../data/models/models.dart';
import '../widgets/charts.dart';
import '../widgets/common.dart';
import 'bills/bill_list_screen.dart';

/// EKRAN 4 - ANA SAYFA (DASHBOARD)
/// Kullanicinin finansal durumunun tek bakista ozeti:
///  - Net deger karti (varlik - borc) ve 6 aylik trend
///  - Toplam varlik / toplam borc / aylik abonelik / odenmemis fatura
///  - Varlik dagilimi halka grafigi
///  - Yaklasan odemeler (fatura + abonelik + taksit birlesik)
///  - Hizli erisim kisayollari
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = AppStore.instance;
    // AppStore bir ChangeNotifier; veri degisince bu ekran kendini yeniler.
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        final upcoming = store.upcomingPayments.take(4).toList();
        final breakdown = {
          for (final e in store.assetBreakdown.entries) e.key.label: e.value
        };
        return Scaffold(
          appBar: AppBar(
            automaticallyImplyLeading: false,
            titleSpacing: 20,
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('Merhaba 👋',
                    style: TextStyle(fontSize: 13, color: AppColors.textSecondary)),
                Text(store.user.fullName,
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
              ],
            ),
            actions: [
              // Okunmamis bildirim sayisini rozet olarak gosterir.
              Stack(children: [
                IconButton(
                  icon: const Icon(Icons.notifications_outlined),
                  onPressed: () => Navigator.pushNamed(context, AppRoutes.notifications),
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
                              fontSize: 9, fontWeight: FontWeight.w800, height: 1)),
                    ),
                  ),
              ]),
              IconButton(
                icon: const Icon(Icons.pie_chart_outline),
                onPressed: () => Navigator.pushNamed(context, AppRoutes.reports),
              ),
              const SizedBox(width: 8),
            ],
          ),
          body: RefreshIndicator(
            color: AppColors.primary,
            backgroundColor: AppColors.surface,
            onRefresh: () => Future.delayed(const Duration(milliseconds: 700)),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
              children: [
                _NetWorthCard(store: store),
                const SizedBox(height: 16),
                // --- 2x2 ozet kutulari ---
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
                      value: Fmt.money(store.totalDebts),
                      icon: Icons.credit_card_outlined,
                      color: AppColors.danger,
                      sub: '${store.debts.length} kredi/taksit',
                    ),
                  ),
                ]),
                const SizedBox(height: 12),
                Row(children: [
                  Expanded(
                    child: StatTile(
                      label: 'Aylık Abonelik',
                      value: Fmt.money(store.monthlySubscriptionCost),
                      icon: Icons.autorenew,
                      color: AppColors.info,
                      sub: '${store.subscriptions.where((s) => s.active).length} aktif',
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: StatTile(
                      label: 'Ödenmemiş Fatura',
                      value: Fmt.money(store.unpaidBillsTotal),
                      icon: Icons.receipt_long_outlined,
                      color: AppColors.purple,
                      sub: '${store.bills.where((b) => !b.isPaid).length} fatura',
                    ),
                  ),
                ]),
                const SizedBox(height: 24),

                // --- Varlik dagilimi ---
                SectionHeader(
                  title: 'Varlık Dağılımı',
                  actionLabel: 'Tümü',
                  onAction: () => Navigator.pushNamed(context, AppRoutes.assets),
                ),
                AppCard(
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
                    ChartLegend(data: breakdown, colors: AppColors.chartPalette),
                  ]),
                ),
                const SizedBox(height: 24),

                // --- Yaklasan odemeler ---
                SectionHeader(
                  title: 'Yaklaşan Ödemeler',
                  actionLabel: 'Takvim',
                  onAction: () => Navigator.pushNamed(context, AppRoutes.calendar),
                ),
                ...upcoming.map((p) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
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

                // --- Hizli erisim ---
                const SectionHeader(title: 'Hızlı Erişim'),
                GridView.count(
                  crossAxisCount: 4,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 0.78,
                  children: [
                    _QuickAction(
                      icon: Icons.add_card,
                      label: 'Varlık\nEkle',
                      color: AppColors.primary,
                      onTap: () => Navigator.pushNamed(context, AppRoutes.assetForm),
                    ),
                    _QuickAction(
                      icon: Icons.receipt_long_outlined,
                      label: 'Faturalar',
                      color: AppColors.purple,
                      onTap: () => Navigator.push(context,
                          MaterialPageRoute(builder: (_) => const BillListScreen())),
                    ),
                    _QuickAction(
                      icon: Icons.insert_chart_outlined,
                      label: 'Raporlar',
                      color: AppColors.info,
                      onTap: () => Navigator.pushNamed(context, AppRoutes.reports),
                    ),
                    _QuickAction(
                      icon: Icons.calendar_month_outlined,
                      label: 'Takvim',
                      color: AppColors.warning,
                      onTap: () => Navigator.pushNamed(context, AppRoutes.calendar),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // --- Aylik gelir / gider ---
                SectionHeader(
                  title: 'Bu Ayın Özeti',
                  actionLabel: 'Detay',
                  onAction: () => Navigator.pushNamed(context, AppRoutes.reports),
                ),
                AppCard(
                  child: Column(children: [
                    _SummaryRow(
                      label: 'Gelir',
                      value: Fmt.money(store.monthlyIncome.last),
                      color: AppColors.primary,
                      icon: Icons.arrow_downward,
                    ),
                    const Divider(height: 20),
                    _SummaryRow(
                      label: 'Gider',
                      value: Fmt.money(store.monthlyExpense.last),
                      color: AppColors.danger,
                      icon: Icons.arrow_upward,
                    ),
                    const Divider(height: 20),
                    _SummaryRow(
                      label: 'Kalan',
                      value: Fmt.money(store.monthlyIncome.last - store.monthlyExpense.last),
                      color: AppColors.info,
                      icon: Icons.savings_outlined,
                      bold: true,
                    ),
                    const SizedBox(height: 14),
                    ProgressBar(
                      value: store.monthlyExpense.last / store.monthlyIncome.last,
                      color: AppColors.warning,
                    ),
                    const SizedBox(height: 8),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Gelirinin ${Fmt.percent(store.monthlyExpense.last / store.monthlyIncome.last)}'
                        ' kadarını harcadın.',
                        style: const TextStyle(color: AppColors.textSecondary, fontSize: 12.5),
                      ),
                    ),
                  ]),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Dashboard'in en ustundeki net deger karti (gradyanli).
class _NetWorthCard extends StatelessWidget {
  final AppStore store;
  const _NetWorthCard({required this.store});

  @override
  Widget build(BuildContext context) {
    final first = store.netWorthHistory.first;
    final last = store.netWorthHistory.last;
    final growth = (last - first) / first * 100;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: AppColors.heroGradient,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.25)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const Text('NET DEĞER',
              style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 11,
                  letterSpacing: 1.4,
                  fontWeight: FontWeight.w700)),
          const Spacer(),
          ChangeChip(pct: growth),
        ]),
        const SizedBox(height: 10),
        Text(Fmt.money(store.netWorth),
            style: const TextStyle(
                fontSize: 34, fontWeight: FontWeight.w800, letterSpacing: -1)),
        const SizedBox(height: 4),
        Text('Son 6 ayda ${Fmt.money(last - first)} arttı',
            style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
        const SizedBox(height: 8),
        TrendLineChart(
          values: store.netWorthHistory,
          labels: store.last6Months,
          height: 150,
        ),
      ]),
    );
  }
}

/// Hizli erisim kutusu.
class _QuickAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  const _QuickAction(
      {required this.icon, required this.label, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        IconBadge(icon: icon, color: color, size: 38),
        const SizedBox(height: 8),
        Text(label,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary, height: 1.25)),
      ]),
    );
  }
}

/// "Gelir / Gider / Kalan" satiri.
class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final IconData icon;
  final bool bold;
  const _SummaryRow({
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
    this.bold = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      IconBadge(icon: icon, color: color, size: 34),
      const SizedBox(width: 12),
      Text(label, style: const TextStyle(fontSize: 14, color: AppColors.textSecondary)),
      const Spacer(),
      Text(value,
          style: TextStyle(
              fontSize: bold ? 17 : 15,
              fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
              color: bold ? color : AppColors.textPrimary)),
    ]);
  }
}
