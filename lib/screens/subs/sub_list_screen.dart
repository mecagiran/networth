import 'package:flutter/material.dart';

import '../../core/app_router.dart';
import '../../core/app_theme.dart';
import '../../core/formatters.dart';
import '../../data/app_store.dart';
import '../../data/models/models.dart';
import '../../widgets/charts.dart';
import '../../widgets/common.dart';
import 'sub_detail_screen.dart';

/// EKRAN 11 - ABONELİKLERİM
/// Dijital abonelikleri (Netflix, Spotify, iCloud...) listeler.
/// Ustte aylik ve yillik toplam maliyet, altta kategori dagilimi
/// halka grafigi bulunur. Pasif abonelikler soluk gosterilir.
class SubListScreen extends StatefulWidget {
  final bool embedded;
  const SubListScreen({super.key, this.embedded = false});

  @override
  State<SubListScreen> createState() => _SubListScreenState();
}

class _SubListScreenState extends State<SubListScreen> {
  int _filter = 0;
  final _filters = ['Tümü', 'Aktif', 'Pasif', 'Yıllık'];

  @override
  Widget build(BuildContext context) {
    final store = AppStore.instance;
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        // Filtreleme: aktif / pasif / yillik odeme periyodu.
        final all = store.subscriptions;
        final list = switch (_filter) {
          1 => all.where((s) => s.active).toList(),
          2 => all.where((s) => !s.active).toList(),
          3 => all.where((s) => s.period == 'Yıllık').toList(),
          _ => all,
        };

        // Kategori bazli aylik maliyet -> halka grafik verisi.
        final byCategory = <String, double>{};
        for (final s in all.where((s) => s.active)) {
          byCategory[s.category] = (byCategory[s.category] ?? 0) + s.monthlyCost;
        }

        return Scaffold(
          appBar: AppBar(
            automaticallyImplyLeading: !widget.embedded,
            title: const Text('Aboneliklerim'),
            actions: [
              IconButton(
                icon: const Icon(Icons.add_circle_outline),
                tooltip: 'Abonelik ekle',
                onPressed: () => Navigator.pushNamed(context, AppRoutes.subForm),
              ),
              const SizedBox(width: 8),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
            children: [
              Row(children: [
                Expanded(
                  child: StatTile(
                    label: 'Aylık Toplam',
                    value: Fmt.money(store.monthlySubscriptionCost),
                    icon: Icons.autorenew,
                    color: AppColors.info,
                    sub: '${all.where((s) => s.active).length} aktif abonelik',
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: StatTile(
                    label: 'Yıllık Maliyet',
                    value: Fmt.money(store.monthlySubscriptionCost * 12),
                    icon: Icons.calendar_today_outlined,
                    color: AppColors.purple,
                    sub: '12 aylık tahmin',
                  ),
                ),
              ]),
              const SizedBox(height: 20),
              if (byCategory.isNotEmpty) ...[
                const SectionHeader(title: 'Kategori Dağılımı'),
                AppCard(
                  child: Column(children: [
                    DonutChart(
                      data: byCategory,
                      colors: AppColors.chartPalette,
                      centerLabel: 'Aylık',
                      centerValue: Fmt.compact(store.monthlySubscriptionCost),
                    ),
                    const SizedBox(height: 8),
                    const Divider(),
                    const SizedBox(height: 8),
                    ChartLegend(data: byCategory, colors: AppColors.chartPalette),
                  ]),
                ),
                const SizedBox(height: 22),
              ],
              FilterChipBar(
                items: _filters,
                selected: _filter,
                onSelect: (i) => setState(() => _filter = i),
              ),
              const SizedBox(height: 16),
              if (list.isEmpty)
                const EmptyState(
                  icon: Icons.autorenew,
                  title: 'Abonelik bulunamadı',
                  message: 'Bu filtreye uyan abonelik yok.',
                )
              else
                ...list.map((s) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _SubRow(sub: s),
                    )),
            ],
          ),
          floatingActionButton: widget.embedded
              ? FloatingActionButton(
                  onPressed: () => Navigator.pushNamed(context, AppRoutes.subForm),
                  backgroundColor: AppColors.primary,
                  foregroundColor: const Color(0xFF04231B),
                  child: const Icon(Icons.add),
                )
              : null,
        );
      },
    );
  }
}

/// Abonelik liste satiri.
class _SubRow extends StatelessWidget {
  final Subscription sub;
  const _SubRow({required this.sub});

  @override
  Widget build(BuildContext context) {
    final soon = sub.nextRenewal.difference(DateTime.now()).inDays <= 7;
    return Opacity(
      // Pasif abonelikler yarisaydam gosterilir.
      opacity: sub.active ? 1 : 0.5,
      child: AppCard(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => SubDetailScreen(sub: sub)),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        child: Row(children: [
          IconBadge(icon: sub.icon, color: sub.color, size: 46),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Flexible(
                  child: Text(sub.name,
                      style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis),
                ),
                if (!sub.active) ...[
                  const SizedBox(width: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppColors.textMuted.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Text('Pasif',
                        style: TextStyle(fontSize: 10, color: AppColors.textSecondary)),
                  ),
                ],
              ]),
              const SizedBox(height: 3),
              Text('${sub.category} · ${sub.period}',
                  style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
              const SizedBox(height: 4),
              Row(children: [
                Icon(Icons.autorenew,
                    size: 12, color: soon ? AppColors.warning : AppColors.textMuted),
                const SizedBox(width: 4),
                Text(Fmt.relativeDays(sub.nextRenewal),
                    style: TextStyle(
                      fontSize: 11.5,
                      color: soon ? AppColors.warning : AppColors.textMuted,
                      fontWeight: soon ? FontWeight.w700 : FontWeight.w400,
                    )),
              ]),
            ]),
          ),
          Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Text(Fmt.money(sub.price),
                style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
            Text('/${sub.period == 'Yıllık' ? 'yıl' : 'ay'}',
                style: const TextStyle(color: AppColors.textMuted, fontSize: 11)),
          ]),
        ]),
      ),
    );
  }
}
