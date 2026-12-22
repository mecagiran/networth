// Modül 2 — Abonelik, Fatura ve Hesap | Buse Çaltepe
import 'package:flutter/material.dart';

import '../../core/app_router.dart';
import '../../core/app_theme.dart';
import '../../core/formatters.dart';
import '../../data/app_store.dart';
import '../../data/models/models.dart';
import '../../widgets/charts.dart';
import '../../widgets/common.dart';
import 'expense_detail_screen.dart';

/// Harcamalar: aylık bütçe durumu, kategori dağılımı ve tüm gider listesi.
class ExpenseListScreen extends StatefulWidget {
  final bool embedded;
  const ExpenseListScreen({super.key, this.embedded = false});

  @override
  State<ExpenseListScreen> createState() => _ExpenseListScreenState();
}

class _ExpenseListScreenState extends State<ExpenseListScreen> {
  ExpenseCategory? _filter;

  @override
  Widget build(BuildContext context) {
    final store = AppStore.instance;
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        final byCategory = store.expensesByCategory;
        final list = _filter == null
            ? store.recentExpenses
            : store.recentExpenses.where((e) => e.category == _filter).toList();
        final usage = store.budgetUsage;
        final overBudget = usage > 1;
        final barColor = overBudget
            ? AppColors.danger
            : (usage > 0.8 ? AppColors.warning : AppColors.primary);

        return Scaffold(
          appBar: AppBar(
            automaticallyImplyLeading: !widget.embedded,
            title: const Text('Harcamalar'),
            actions: [
              IconButton(
                icon: const Icon(Icons.add_circle_outline),
                tooltip: 'Elle gider ekle',
                onPressed: () =>
                    Navigator.pushNamed(context, AppRoutes.expenseForm),
              ),
              const SizedBox(width: 8),
            ],
          ),
          body: ListView(
            padding: EdgeInsets.fromLTRB(
                16,
                4,
                16,
                (widget.embedded ? 96 : 28) +
                    MediaQuery.paddingOf(context).bottom),
            children: [
              // --- Aylık bütçe durumu ---
              AppCard(
                padding: const EdgeInsets.all(18),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [
                        const Text('Bu Ayın Harcaması',
                            style: TextStyle(
                                color: AppColors.textSecondary, fontSize: 13)),
                        const Spacer(),
                        Text('Bütçe ${Fmt.money(store.monthlyBudget)}',
                            style: const TextStyle(
                                color: AppColors.textMuted, fontSize: 12)),
                      ]),
                      const SizedBox(height: 6),
                      Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(Fmt.money(store.expensesThisMonth),
                                style: TextStyle(
                                    fontSize: 28,
                                    fontWeight: FontWeight.w800,
                                    color: barColor)),
                            const SizedBox(width: 10),
                            Padding(
                              padding: const EdgeInsets.only(bottom: 6),
                              child: Text(
                                  '%${(usage * 100).toStringAsFixed(0)}',
                                  style: TextStyle(
                                      color: barColor,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700)),
                            ),
                          ]),
                      const SizedBox(height: 14),
                      ProgressBar(value: usage, color: barColor, height: 10),
                      const SizedBox(height: 8),
                      Text(
                        overBudget
                            ? 'Bütçeyi ${Fmt.money(store.expensesThisMonth - store.monthlyBudget)} aştın.'
                            : 'Bütçeden ${Fmt.money(store.monthlyBudget - store.expensesThisMonth)} kaldı.',
                        style: TextStyle(color: barColor, fontSize: 12.5),
                      ),
                      const SizedBox(height: 14),
                      OutlinedButton.icon(
                        onPressed: () => _editBudget(context, store),
                        icon: const Icon(Icons.tune, size: 18),
                        label: const Text('Bütçeyi Değiştir'),
                      ),
                    ]),
              ),
              const SizedBox(height: 22),

              // --- Kategori dağılımı ---
              if (byCategory.isNotEmpty) ...[
                const SectionHeader(title: 'Kategori Dağılımı'),
                AppCard(
                  child: Column(children: [
                    DonutChart(
                      data: {
                        for (final e in byCategory.entries) e.key.label: e.value
                      },
                      colors: byCategory.keys.map((c) => c.color).toList(),
                      centerLabel: 'Toplam',
                      centerValue: Fmt.compact(
                          byCategory.values.fold(0.0, (a, b) => a + b)),
                    ),
                    const SizedBox(height: 8),
                    const Divider(),
                    const SizedBox(height: 8),
                    ChartLegend(
                      data: {
                        for (final e in byCategory.entries) e.key.label: e.value
                      },
                      colors: byCategory.keys.map((c) => c.color).toList(),
                    ),
                  ]),
                ),
                const SizedBox(height: 22),
              ],

              // --- Kategori filtresi ---
              SizedBox(
                height: 38,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    _chip('Tümü', null),
                    ...byCategory.keys.map((c) => _chip(c.label, c)),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              if (list.isEmpty)
                const EmptyState(
                  icon: Icons.receipt_long_outlined,
                  title: 'Harcama yok',
                  message: 'Bu kategoride kayıtlı harcama bulunmuyor.',
                )
              else
                ...list.map((e) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _ExpenseRow(expense: e),
                    )),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () =>
                Navigator.pushNamed(context, AppRoutes.receiptScan),
            backgroundColor: AppColors.primary,
            foregroundColor: AppColors.onPrimary,
            icon: const Icon(Icons.document_scanner_outlined),
            label: const Text('Fiş Tara'),
          ),
        );
      },
    );
  }

  Widget _chip(String label, ExpenseCategory? value) {
    final sel = _filter == value;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: GestureDetector(
        onTap: () => setState(() => _filter = value),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: sel ? AppColors.primary : AppColors.surface,
            borderRadius: BorderRadius.circular(12),
            border:
                Border.all(color: sel ? AppColors.primary : AppColors.border),
          ),
          child: Text(label,
              style: TextStyle(
                color: sel ? AppColors.onPrimary : AppColors.textSecondary,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              )),
        ),
      ),
    );
  }

  Future<void> _editBudget(BuildContext context, AppStore store) async {
    final ctrl =
        TextEditingController(text: store.monthlyBudget.toStringAsFixed(0));
    final v = await showDialog<double>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Aylık bütçe'),
        content: TextField(
          controller: ctrl,
          keyboardType: TextInputType.number,
          autofocus: true,
          decoration: const InputDecoration(suffixText: '₺'),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('Vazgeç')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, double.tryParse(ctrl.text)),
            child: const Text('Kaydet'),
          ),
        ],
      ),
    );
    if (v != null && v > 0) store.setBudget(v);
  }
}

class _ExpenseRow extends StatelessWidget {
  final Expense expense;
  const _ExpenseRow({required this.expense});

  @override
  Widget build(BuildContext context) {
    final card = AppStore.instance.cardById(expense.cardId);
    return AppCard(
      onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
              builder: (_) => ExpenseDetailScreen(expense: expense))),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(children: [
        IconBadge(icon: expense.category.icon, color: expense.category.color),
        const SizedBox(width: 12),
        Expanded(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Flexible(
                child: Text(expense.merchant,
                    style: const TextStyle(
                        fontWeight: FontWeight.w600, fontSize: 15),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis),
              ),
              if (expense.fromReceipt) ...[
                const SizedBox(width: 6),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Row(mainAxisSize: MainAxisSize.min, children: [
                    Icon(Icons.document_scanner_outlined,
                        size: 10, color: AppColors.primary),
                    SizedBox(width: 3),
                    Text('fiş',
                        style: TextStyle(
                            fontSize: 9.5,
                            color: AppColors.primary,
                            fontWeight: FontWeight.w700)),
                  ]),
                ),
              ],
            ]),
            const SizedBox(height: 3),
            Text(
              '${expense.category.label} · ${Fmt.shortDate(expense.date)}'
              '${card == null ? '' : ' · ••${card.last4}'}',
              style:
                  const TextStyle(color: AppColors.textSecondary, fontSize: 12),
            ),
          ]),
        ),
        Text('-${Fmt.money(expense.amount)}',
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
      ]),
    );
  }
}
