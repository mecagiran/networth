// Modül 1 — Varlık, Borç ve Raporlama | Melike Çağıran
import 'package:flutter/material.dart';

import '../../core/app_theme.dart';
import '../../core/formatters.dart';
import '../../data/app_store.dart';
import '../../data/models/models.dart';
import '../../widgets/charts.dart';
import '../../widgets/common.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  int _range = 1;
  final _ranges = ['3 Ay', '6 Ay', '1 Yıl'];

  @override
  Widget build(BuildContext context) {
    final store = AppStore.instance;
    final count = _range == 0 ? 3 : 6;
    final history =
        store.netWorthHistory.sublist(store.netWorthHistory.length - count);
    final labels = store.last6Months.sublist(store.last6Months.length - count);
    final income =
        store.monthlyIncome.sublist(store.monthlyIncome.length - count);
    final expense =
        store.monthlyExpense.sublist(store.monthlyExpense.length - count);

    final breakdown = {
      for (final e in store.assetBreakdown.entries) e.key.label: e.value
    };

    final expenses = <String, double>{
      'Kredi/Taksit': store.monthlyDebtPayment,
      'Kart Asgari': store.totalMinPayment,
      'Abonelikler': store.monthlySubscriptionCost,
      'Faturalar': store.bills.fold(0.0, (s, b) => s + b.amount) / 2,
    };
    final totalExpense = expenses.values.fold(0.0, (a, b) => a + b);

    // Borç/varlık oranından basit bir sağlık puanı.
    // Kart borçları da toplam borca dahil edilir.
    final ratio = store.totalAssets == 0
        ? 1.0
        : store.totalLiabilities / store.totalAssets;
    final score = ((1 - ratio) * 100).clamp(0, 100).toDouble();

    return Scaffold(
      appBar: AppBar(title: const Text('Raporlar')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 28),
        children: [
          FilterChipBar(
            items: _ranges,
            selected: _range,
            onSelect: (i) => setState(() => _range = i),
          ),
          const SizedBox(height: 20),
          const SectionHeader(title: 'Net Değer Trendi'),
          AppCard(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Text(Fmt.money(history.last),
                    style: const TextStyle(
                        fontSize: 22, fontWeight: FontWeight.w800)),
                const SizedBox(width: 10),
                ChangeChip(
                    pct: (history.last - history.first) / history.first * 100),
              ]),
              const SizedBox(height: 4),
              Text('${labels.first} - ${labels.last} dönemi',
                  style: const TextStyle(
                      color: AppColors.textMuted, fontSize: 12)),
              const SizedBox(height: 12),
              TrendLineChart(values: history, labels: labels, height: 200),
            ]),
          ),
          const SizedBox(height: 22),
          const SectionHeader(title: 'Gelir - Gider Karşılaştırması'),
          AppCard(
            child: Column(children: [
              IncomeExpenseBarChart(
                  income: income, expense: expense, labels: labels),
              const SizedBox(height: 14),
              const Divider(),
              const SizedBox(height: 10),
              Row(children: [
                _LegendDot(color: AppColors.primary, label: 'Gelir'),
                const SizedBox(width: 18),
                _LegendDot(color: AppColors.danger, label: 'Gider'),
                const Spacer(),
                Text(
                  'Ortalama tasarruf: ${Fmt.money((income.reduce((a, b) => a + b) - expense.reduce((a, b) => a + b)) / count)}',
                  style: const TextStyle(
                      color: AppColors.textSecondary, fontSize: 12),
                ),
              ]),
            ]),
          ),
          const SizedBox(height: 22),
          const SectionHeader(title: 'Varlık Dağılımı'),
          AppCard(
            child: Column(children: [
              DonutChart(
                data: breakdown,
                colors: AppColors.chartPalette,
                centerLabel: 'Varlık',
                centerValue: Fmt.compact(store.totalAssets),
              ),
              const SizedBox(height: 8),
              const Divider(),
              const SizedBox(height: 8),
              ChartLegend(data: breakdown, colors: AppColors.chartPalette),
            ]),
          ),
          const SizedBox(height: 22),
          const SectionHeader(title: 'Aylık Sabit Giderler'),
          AppCard(
            child: Column(
              children: expenses.entries.map((e) {
                final pct = totalExpense == 0 ? 0.0 : e.value / totalExpense;
                final color = AppColors.chartPalette[
                    expenses.keys.toList().indexOf(e.key) %
                        AppColors.chartPalette.length];
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Column(children: [
                    Row(children: [
                      Expanded(
                          child: Text(e.key,
                              style: const TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w600))),
                      Text(Fmt.money(e.value),
                          style: const TextStyle(
                              fontWeight: FontWeight.w700, fontSize: 13.5)),
                      const SizedBox(width: 8),
                      SizedBox(
                        width: 38,
                        child: Text(Fmt.percent(pct),
                            textAlign: TextAlign.right,
                            style: const TextStyle(
                                color: AppColors.textMuted, fontSize: 12)),
                      ),
                    ]),
                    const SizedBox(height: 8),
                    ProgressBar(value: pct, color: color, height: 6),
                  ]),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 22),
          const SectionHeader(title: 'Finansal Sağlık Puanı'),
          AppCard(
            padding: const EdgeInsets.all(20),
            child: Column(children: [
              Stack(alignment: Alignment.center, children: [
                SizedBox(
                  width: 120,
                  height: 120,
                  child: CircularProgressIndicator(
                    value: score / 100,
                    strokeWidth: 12,
                    backgroundColor: AppColors.surfaceAlt,
                    valueColor: AlwaysStoppedAnimation(
                      score > 70
                          ? AppColors.primary
                          : (score > 40 ? AppColors.warning : AppColors.danger),
                    ),
                  ),
                ),
                Column(children: [
                  Text(score.toStringAsFixed(0),
                      style: const TextStyle(
                          fontSize: 30, fontWeight: FontWeight.w800)),
                  const Text('/ 100',
                      style:
                          TextStyle(color: AppColors.textMuted, fontSize: 12)),
                ]),
              ]),
              const SizedBox(height: 16),
              Text(
                score > 70
                    ? 'Durumun iyi. Borçların varlıklarına göre düşük seviyede.'
                    : (score > 40
                        ? 'Dikkat. Borç yükün varlıklarının önemli bir kısmını oluşturuyor.'
                        : 'Riskli. Borçlarını azaltmaya odaklanmalısın.'),
                textAlign: TextAlign.center,
                style: const TextStyle(
                    color: AppColors.textSecondary, fontSize: 13, height: 1.4),
              ),
              const SizedBox(height: 14),
              Row(children: [
                Expanded(
                  child: _MiniStat(
                      label: 'Borç / Varlık',
                      value: Fmt.percent(ratio),
                      color: AppColors.danger),
                ),
                Expanded(
                  child: _MiniStat(
                    label: 'Tasarruf Oranı',
                    value:
                        Fmt.percent((income.last - expense.last) / income.last),
                    color: AppColors.primary,
                  ),
                ),
              ]),
            ]),
          ),
        ],
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;
  const _LegendDot({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      Container(
        width: 10,
        height: 10,
        decoration:
            BoxDecoration(color: color, borderRadius: BorderRadius.circular(3)),
      ),
      const SizedBox(width: 6),
      Text(label,
          style:
              const TextStyle(fontSize: 12.5, color: AppColors.textSecondary)),
    ]);
  }
}

class _MiniStat extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  const _MiniStat(
      {required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      Text(value,
          style: TextStyle(
              fontSize: 17, fontWeight: FontWeight.w800, color: color)),
      const SizedBox(height: 2),
      Text(label,
          style: const TextStyle(color: AppColors.textMuted, fontSize: 11.5)),
    ]);
  }
}
