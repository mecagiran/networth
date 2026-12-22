// Modül 1 — Varlık, Borç ve Raporlama | Melike Çağıran
import 'package:flutter/material.dart';

import '../../core/app_router.dart';
import '../../core/app_theme.dart';
import '../../core/formatters.dart';
import '../../data/app_store.dart';
import '../../data/models/models.dart';
import '../../widgets/common.dart';
import 'debt_detail_screen.dart';

class DebtListScreen extends StatelessWidget {
  final bool embedded;
  const DebtListScreen({super.key, this.embedded = false});

  @override
  Widget build(BuildContext context) {
    final store = AppStore.instance;
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        final debts = store.debts;
        final totalPaid = debts.fold(0.0, (s, d) => s + d.paidAmount);
        final totalAmount = debts.fold(0.0, (s, d) => s + d.totalAmount);
        return Scaffold(
          appBar: AppBar(
            automaticallyImplyLeading: !embedded,
            title: const Text('Borçlarım'),
            actions: [
              IconButton(
                icon: const Icon(Icons.add_circle_outline),
                tooltip: 'Borç ekle',
                onPressed: () =>
                    Navigator.pushNamed(context, AppRoutes.debtForm),
              ),
              const SizedBox(width: 8),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
            children: [
              AppCard(
                padding: const EdgeInsets.all(18),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Kalan Toplam Borç',
                          style: TextStyle(
                              color: AppColors.textSecondary, fontSize: 13)),
                      const SizedBox(height: 6),
                      Text(Fmt.money(store.totalDebts),
                          style: const TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.w800,
                              color: AppColors.danger)),
                      const SizedBox(height: 16),
                      ProgressBar(
                        value: totalAmount == 0 ? 0 : totalPaid / totalAmount,
                        color: AppColors.primary,
                        height: 10,
                      ),
                      const SizedBox(height: 8),
                      Row(children: [
                        Text('Ödenen: ${Fmt.money(totalPaid)}',
                            style: const TextStyle(
                                color: AppColors.primary, fontSize: 12.5)),
                        const Spacer(),
                        Text(
                            totalAmount == 0
                                ? '-'
                                : '%${(totalPaid / totalAmount * 100).toStringAsFixed(0)} tamamlandı',
                            style: const TextStyle(
                                color: AppColors.textMuted, fontSize: 12.5)),
                      ]),
                    ]),
              ),
              const SizedBox(height: 12),
              Row(children: [
                Expanded(
                  child: StatTile(
                    label: 'Aylık Taksit Yükü',
                    value: Fmt.money(store.monthlyDebtPayment),
                    icon: Icons.event_repeat_outlined,
                    color: AppColors.warning,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: StatTile(
                    label: 'Borç / Varlık Oranı',
                    value: store.totalAssets == 0
                        ? '-'
                        : Fmt.percent(store.totalDebts / store.totalAssets),
                    icon: Icons.balance_outlined,
                    color: AppColors.info,
                    sub: 'Sağlıklı sınır: %40',
                  ),
                ),
              ]),
              const SizedBox(height: 24),
              const SectionHeader(title: 'Borç Kayıtları'),
              if (debts.isEmpty)
                const EmptyState(
                  icon: Icons.credit_card_off_outlined,
                  title: 'Hiç borcun yok',
                  message:
                      'Harika! Yeni bir borç kaydı eklemek için + butonunu kullan.',
                )
              else
                ...debts.map((d) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _DebtRow(debt: d),
                    )),
            ],
          ),
          floatingActionButton: embedded
              ? FloatingActionButton(
                  onPressed: () =>
                      Navigator.pushNamed(context, AppRoutes.debtForm),
                  backgroundColor: AppColors.primary,
                  foregroundColor: AppColors.onPrimary,
                  child: const Icon(Icons.add),
                )
              : null,
        );
      },
    );
  }
}

class _DebtRow extends StatelessWidget {
  final Debt debt;
  const _DebtRow({required this.debt});

  @override
  Widget build(BuildContext context) {
    // 7 günden az kaldıysa tarih sarı gösterilir.
    final soon = debt.nextDueDate.difference(DateTime.now()).inDays <= 7;
    return AppCard(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => DebtDetailScreen(debt: debt)),
      ),
      child: Column(children: [
        Row(children: [
          const IconBadge(
              icon: Icons.credit_card, color: AppColors.danger, size: 46),
          const SizedBox(width: 12),
          Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(debt.name,
                  style: const TextStyle(
                      fontWeight: FontWeight.w600, fontSize: 15),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis),
              const SizedBox(height: 3),
              Text(debt.creditor,
                  style: const TextStyle(
                      color: AppColors.textSecondary, fontSize: 12)),
            ]),
          ),
          Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Text(Fmt.money(debt.remaining),
                style:
                    const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
            const SizedBox(height: 3),
            Text('kalan',
                style:
                    const TextStyle(color: AppColors.textMuted, fontSize: 11)),
          ]),
        ]),
        const SizedBox(height: 14),
        ProgressBar(value: debt.progress, color: AppColors.primary, height: 6),
        const SizedBox(height: 10),
        Row(children: [
          Text(
              '${debt.paidInstallments}/${debt.totalInstallments} taksit ödendi',
              style: const TextStyle(
                  color: AppColors.textSecondary, fontSize: 12)),
          const Spacer(),
          Icon(Icons.schedule,
              size: 13, color: soon ? AppColors.warning : AppColors.textMuted),
          const SizedBox(width: 4),
          Text(Fmt.relativeDays(debt.nextDueDate),
              style: TextStyle(
                color: soon ? AppColors.warning : AppColors.textMuted,
                fontSize: 12,
                fontWeight: soon ? FontWeight.w700 : FontWeight.w400,
              )),
        ]),
      ]),
    );
  }
}
