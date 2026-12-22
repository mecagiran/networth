// Modül 1 — Varlık, Borç ve Raporlama | Melike Çağıran
import 'package:flutter/material.dart';

import '../../core/app_theme.dart';
import '../../core/formatters.dart';
import '../../data/app_store.dart';
import '../../data/models/models.dart';
import '../../widgets/common.dart';

class DebtDetailScreen extends StatelessWidget {
  final Debt debt;
  const DebtDetailScreen({super.key, required this.debt});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Borç Detayı')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: [
          AppCard(
            padding: const EdgeInsets.all(20),
            child: Column(children: [
              const IconBadge(
                  icon: Icons.credit_card, color: AppColors.danger, size: 58),
              const SizedBox(height: 14),
              Text(debt.name,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.w700)),
              const SizedBox(height: 4),
              Text(debt.creditor,
                  style: const TextStyle(
                      color: AppColors.textSecondary, fontSize: 13)),
              const SizedBox(height: 18),
              Text(Fmt.moneyDetailed(debt.remaining),
                  style: const TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.w800,
                      color: AppColors.danger)),
              const Text('kalan borç',
                  style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
              const SizedBox(height: 18),
              ProgressBar(
                  value: debt.progress, color: AppColors.primary, height: 10),
              const SizedBox(height: 10),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Text('Ödenen ${Fmt.money(debt.paidAmount)}',
                    style: const TextStyle(
                        color: AppColors.primary, fontSize: 12.5)),
                Text('Toplam ${Fmt.money(debt.totalAmount)}',
                    style: const TextStyle(
                        color: AppColors.textMuted, fontSize: 12.5)),
              ]),
            ]),
          ),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(
              child: StatTile(
                label: 'Aylık Taksit',
                value: Fmt.money(debt.monthlyPayment),
                icon: Icons.event_repeat_outlined,
                color: AppColors.warning,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: StatTile(
                label: 'Faiz Oranı',
                value: debt.interestRate == 0
                    ? 'Faizsiz'
                    : '%${debt.interestRate}',
                icon: Icons.percent,
                color: AppColors.info,
                sub: 'aylık',
              ),
            ),
          ]),
          const SizedBox(height: 22),
          const SectionHeader(title: 'Ödeme Bilgileri'),
          AppCard(
            child: Column(children: [
              _Row(
                  label: 'Sonraki ödeme tarihi',
                  value: Fmt.date(debt.nextDueDate)),
              const Divider(height: 22),
              _Row(
                  label: 'Kalan taksit',
                  value:
                      '${debt.totalInstallments - debt.paidInstallments} adet'),
              const Divider(height: 22),
              _Row(
                  label: 'Tamamlanma oranı', value: Fmt.percent(debt.progress)),
              const Divider(height: 22),
              _Row(
                label: 'Tahmini bitiş',
                value: Fmt.month(DateTime.now().add(Duration(
                    days: 30 *
                        (debt.totalInstallments - debt.paidInstallments)))),
              ),
            ]),
          ),
          const SizedBox(height: 22),
          const SectionHeader(title: 'Taksit Planı'),
          // Taksit planı, taksit sayısına göre üretilir.
          ...List.generate(debt.totalInstallments, (i) {
            final no = i + 1;
            final paid = no <= debt.paidInstallments;
            final isNext = no == debt.paidInstallments + 1;
            final date = DateTime(
              debt.nextDueDate.year,
              debt.nextDueDate.month + (no - debt.paidInstallments - 1),
              debt.nextDueDate.day,
            );
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: AppCard(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                color: isNext ? AppColors.surfaceAlt : AppColors.surface,
                child: Row(children: [
                  IconBadge(
                    icon: paid
                        ? Icons.check_circle
                        : (isNext
                            ? Icons.schedule
                            : Icons.radio_button_unchecked),
                    color: paid
                        ? AppColors.primary
                        : (isNext ? AppColors.warning : AppColors.textMuted),
                    size: 36,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('$no. Taksit',
                              style: const TextStyle(
                                  fontWeight: FontWeight.w600, fontSize: 14)),
                          const SizedBox(height: 2),
                          Text(Fmt.date(date),
                              style: const TextStyle(
                                  color: AppColors.textMuted, fontSize: 12)),
                        ]),
                  ),
                  Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                    Text(Fmt.money(debt.monthlyPayment),
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: paid
                              ? AppColors.textMuted
                              : AppColors.textPrimary,
                          decoration: paid ? TextDecoration.lineThrough : null,
                        )),
                    Text(paid ? 'Ödendi' : (isNext ? 'Sıradaki' : 'Bekliyor'),
                        style: TextStyle(
                          fontSize: 11,
                          color: paid
                              ? AppColors.primary
                              : (isNext
                                  ? AppColors.warning
                                  : AppColors.textMuted),
                        )),
                  ]),
                ]),
              ),
            );
          }),
          const SizedBox(height: 12),
          ElevatedButton.icon(
            onPressed: () {
              AppStore.instance.payInstallment(debt.id);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                    content: Text(
                        '${Fmt.money(debt.monthlyPayment)} tutarındaki taksit ödendi.')),
              );
            },
            icon: const Icon(Icons.check_circle_outline),
            label: Text(
                'Taksiti Ödendi İşaretle (${Fmt.money(debt.monthlyPayment)})'),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: () {
              AppStore.instance.removeDebt(debt.id);
              Navigator.pop(context);
            },
            icon: const Icon(Icons.delete_outline, color: AppColors.danger),
            label: const Text('Borcu Sil',
                style: TextStyle(color: AppColors.danger)),
          ),
        ],
      ),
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
