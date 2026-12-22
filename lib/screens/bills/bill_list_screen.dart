// Modül 2 — Abonelik, Fatura ve Hesap | Buse Çaltepe
import 'package:flutter/material.dart';

import '../../core/app_theme.dart';
import '../../core/formatters.dart';
import '../../data/app_store.dart';
import '../../data/models/models.dart';
import '../../widgets/common.dart';
import 'bill_detail_screen.dart';

class BillListScreen extends StatefulWidget {
  const BillListScreen({super.key});

  @override
  State<BillListScreen> createState() => _BillListScreenState();
}

class _BillListScreenState extends State<BillListScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tab = TabController(length: 2, vsync: this);

  @override
  void dispose() {
    _tab.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = AppStore.instance;
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        // Faturalar ödenecek / ödenen diye ikiye ayrılıp tarihe göre sıralanıyor.
        final unpaid = store.bills.where((b) => !b.isPaid).toList()
          ..sort((a, b) => a.dueDate.compareTo(b.dueDate));
        final paid = store.bills.where((b) => b.isPaid).toList()
          ..sort((a, b) => b.dueDate.compareTo(a.dueDate));
        final overdueCount = unpaid.where((b) => b.isOverdue).length;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Faturalarım'),
            bottom: TabBar(
              controller: _tab,
              indicatorColor: AppColors.primary,
              labelColor: AppColors.primary,
              unselectedLabelColor: AppColors.textSecondary,
              tabs: [
                Tab(text: 'Ödenecek (${unpaid.length})'),
                Tab(text: 'Ödenen (${paid.length})'),
              ],
            ),
          ),
          body: Column(children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
              child: AppCard(
                padding: const EdgeInsets.all(18),
                child: Row(children: [
                  Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Ödenecek Toplam',
                            style: TextStyle(
                                color: AppColors.textSecondary, fontSize: 13)),
                        const SizedBox(height: 6),
                        Text(Fmt.moneyDetailed(store.unpaidBillsTotal),
                            style: const TextStyle(
                                fontSize: 24, fontWeight: FontWeight.w800)),
                      ]),
                  const Spacer(),
                  if (overdueCount > 0)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: AppColors.danger.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(children: [
                        const Icon(Icons.warning_amber_rounded,
                            color: AppColors.danger, size: 20),
                        const SizedBox(height: 2),
                        Text('$overdueCount gecikmiş',
                            style: const TextStyle(
                                color: AppColors.danger,
                                fontSize: 11,
                                fontWeight: FontWeight.w700)),
                      ]),
                    ),
                ]),
              ),
            ),
            Expanded(
              child: TabBarView(
                controller: _tab,
                children: [
                  _BillList(
                      bills: unpaid,
                      emptyText: 'Ödenecek faturan yok. Tebrikler!'),
                  _BillList(
                      bills: paid,
                      emptyText: 'Henüz ödenmiş fatura kaydı yok.'),
                ],
              ),
            ),
          ]),
        );
      },
    );
  }
}

class _BillList extends StatelessWidget {
  final List<Bill> bills;
  final String emptyText;
  const _BillList({required this.bills, required this.emptyText});

  @override
  Widget build(BuildContext context) {
    if (bills.isEmpty) {
      return EmptyState(
        icon: Icons.receipt_long_outlined,
        title: 'Liste boş',
        message: emptyText,
      );
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 28),
      children: bills
          .map((b) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _BillRow(bill: b),
              ))
          .toList(),
    );
  }
}

class _BillRow extends StatelessWidget {
  final Bill bill;
  const _BillRow({required this.bill});

  @override
  Widget build(BuildContext context) {
    final overdue = bill.isOverdue;
    return Stack(children: [
      AppCard(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => BillDetailScreen(bill: bill)),
        ),
        padding: const EdgeInsets.fromLTRB(18, 14, 14, 14),
        child: Row(children: [
          IconBadge(
            icon: bill.icon,
            color: bill.isPaid
                ? AppColors.textMuted
                : (overdue ? AppColors.danger : AppColors.purple),
            size: 46,
          ),
          const SizedBox(width: 12),
          Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(bill.name,
                  style: const TextStyle(
                      fontWeight: FontWeight.w600, fontSize: 15)),
              const SizedBox(height: 3),
              Text(bill.provider,
                  style: const TextStyle(
                      color: AppColors.textSecondary, fontSize: 12)),
              const SizedBox(height: 4),
              Row(children: [
                Icon(bill.isPaid ? Icons.check_circle : Icons.schedule,
                    size: 12,
                    color: bill.isPaid
                        ? AppColors.primary
                        : (overdue ? AppColors.danger : AppColors.textMuted)),
                const SizedBox(width: 4),
                Text(
                  bill.isPaid
                      ? 'Ödendi · ${Fmt.shortDate(bill.dueDate)}'
                      : Fmt.relativeDays(bill.dueDate),
                  style: TextStyle(
                    fontSize: 11.5,
                    color: bill.isPaid
                        ? AppColors.primary
                        : (overdue ? AppColors.danger : AppColors.textMuted),
                    fontWeight: overdue ? FontWeight.w700 : FontWeight.w400,
                  ),
                ),
              ]),
            ]),
          ),
          Text(Fmt.moneyDetailed(bill.amount),
              style: TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 15,
                color:
                    bill.isPaid ? AppColors.textMuted : AppColors.textPrimary,
              )),
        ]),
      ),
      if (overdue)
        Positioned(
          left: 0,
          top: 14,
          bottom: 14,
          child: Container(
            width: 4,
            decoration: BoxDecoration(
              color: AppColors.danger,
              borderRadius: BorderRadius.circular(99),
            ),
          ),
        ),
    ]);
  }
}
