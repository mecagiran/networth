// Modül 2 — Abonelik, Fatura ve Hesap | Buse Çaltepe
import 'package:flutter/material.dart';

import '../../core/app_theme.dart';
import '../../core/formatters.dart';
import '../../data/app_store.dart';
import '../../data/models/models.dart';
import '../../widgets/common.dart';

class BillDetailScreen extends StatelessWidget {
  final Bill bill;
  const BillDetailScreen({super.key, required this.bill});

  @override
  Widget build(BuildContext context) {
    final store = AppStore.instance;
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        // Güncel durumu store'dan okur: ödendi işaretlenince anında yansır.
        final current =
            store.bills.firstWhere((b) => b.id == bill.id, orElse: () => bill);
        final overdue = current.isOverdue;
        return Scaffold(
          appBar: AppBar(title: const Text('Fatura Detayı')),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
            children: [
              AppCard(
                padding: const EdgeInsets.all(20),
                child: Column(children: [
                  IconBadge(
                    icon: current.icon,
                    color: current.isPaid
                        ? AppColors.primary
                        : (overdue ? AppColors.danger : AppColors.purple),
                    size: 62,
                  ),
                  const SizedBox(height: 14),
                  Text('${current.name} Faturası',
                      style: const TextStyle(
                          fontSize: 19, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 4),
                  Text(current.provider,
                      style: const TextStyle(
                          color: AppColors.textSecondary, fontSize: 13)),
                  const SizedBox(height: 18),
                  Text(Fmt.moneyDetailed(current.amount),
                      style: const TextStyle(
                          fontSize: 32, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: (current.isPaid
                              ? AppColors.primary
                              : (overdue
                                  ? AppColors.danger
                                  : AppColors.warning))
                          .withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      Icon(
                        current.isPaid
                            ? Icons.check_circle
                            : (overdue
                                ? Icons.warning_amber_rounded
                                : Icons.schedule),
                        size: 16,
                        color: current.isPaid
                            ? AppColors.primary
                            : (overdue ? AppColors.danger : AppColors.warning),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        current.isPaid
                            ? 'Ödendi'
                            : (overdue
                                ? 'Son ödeme tarihi geçti'
                                : 'Ödeme bekliyor · ${Fmt.relativeDays(current.dueDate)}'),
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: current.isPaid
                              ? AppColors.primary
                              : (overdue
                                  ? AppColors.danger
                                  : AppColors.warning),
                        ),
                      ),
                    ]),
                  ),
                ]),
              ),
              const SizedBox(height: 22),
              const SectionHeader(title: 'Fatura Bilgileri'),
              AppCard(
                child: Column(children: [
                  _Row(label: 'Kurum', value: current.provider),
                  const Divider(height: 22),
                  _Row(
                      label: 'Son ödeme tarihi',
                      value: Fmt.date(current.dueDate)),
                  const Divider(height: 22),
                  _Row(label: 'Abone numarası', value: '**** 4821'),
                  const Divider(height: 22),
                  _Row(
                      label: 'Fatura dönemi',
                      value: Fmt.month(current.dueDate)),
                  const Divider(height: 22),
                  _Row(
                    label: 'Ödeme yöntemi',
                    value: current.isPaid ? 'Otomatik ödeme' : 'Seçilmedi',
                  ),
                ]),
              ),
              const SizedBox(height: 22),
              if (!current.isPaid) ...[
                ElevatedButton.icon(
                  onPressed: () {
                    store.markBillPaid(current.id);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                          content: Text(
                              '${current.name} faturası ödendi olarak işaretlendi.')),
                    );
                  },
                  icon: const Icon(Icons.check_circle_outline),
                  label: Text(
                      'Ödemeyi Tamamla (${Fmt.moneyDetailed(current.amount)})'),
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.arrow_back),
                  label: const Text('Listeye Dön'),
                ),
              ] else
                AppCard(
                  color: AppColors.surfaceAlt,
                  child: Row(children: [
                    const IconBadge(
                        icon: Icons.verified_outlined,
                        color: AppColors.primary,
                        size: 38),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Text(
                          'Bu fatura ödendi. Makbuzu ödeme geçmişinden görebilirsin.',
                          style: TextStyle(
                              color: AppColors.textSecondary, fontSize: 13)),
                    ),
                  ]),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _Row extends StatelessWidget {
  final String label;
  final String value;
  const _Row({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      Expanded(
          child: Text(label,
              style: const TextStyle(
                  color: AppColors.textSecondary, fontSize: 13.5))),
      Text(value,
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
    ]);
  }
}
