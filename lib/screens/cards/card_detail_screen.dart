// Modül 1 — Varlık, Borç ve Raporlama | Melike Çağıran
import 'package:flutter/material.dart';

import '../../core/app_theme.dart';
import '../../core/formatters.dart';
import '../../data/app_store.dart';
import '../../data/models/models.dart';
import '../../widgets/common.dart';
import '../../widgets/credit_card_view.dart';

/// Kart ekstresi: dönem borcu, asgari ödeme, son ödeme tarihi ve
/// kartla yapılan harcamalar. Ödeme butonları borcu gerçekten azaltır.
class CardDetailScreen extends StatelessWidget {
  final CreditCard card;
  const CardDetailScreen({super.key, required this.card});

  @override
  Widget build(BuildContext context) {
    final store = AppStore.instance;
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        final current = store.cardById(card.id) ?? card;
        final txns = store.expensesOfCard(current.id);

        return Scaffold(
          appBar: AppBar(
            title: const Text('Kart Ekstresi'),
            actions: [
              IconButton(
                icon: const Icon(Icons.delete_outline),
                tooltip: 'Kartı sil',
                onPressed: () async {
                  final ok = await showDialog<bool>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      title: const Text('Kartı sil'),
                      content: Text(
                          '${current.bankName} ${current.nickname} kartını ve bu kartla '
                          'yapılmış harcama kayıtlarını silmek istiyor musun?'),
                      actions: [
                        TextButton(
                            onPressed: () => Navigator.pop(ctx, false),
                            child: const Text('Vazgeç')),
                        TextButton(
                          onPressed: () => Navigator.pop(ctx, true),
                          child: const Text('Sil',
                              style: TextStyle(color: AppColors.danger)),
                        ),
                      ],
                    ),
                  );
                  if (ok == true && context.mounted) {
                    store.removeCard(current.id);
                    Navigator.pop(context);
                  }
                },
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
            children: [
              CreditCardView(card: current),
              const SizedBox(height: 20),
              AppCard(
                  padding: const EdgeInsets.all(18),
                  child: CardUsageBar(card: current)),
              const SizedBox(height: 22),
              const SectionHeader(title: 'Ekstre Bilgileri'),
              AppCard(
                child: Column(children: [
                  _row('Dönem borcu', Fmt.moneyDetailed(current.currentDebt)),
                  const Divider(height: 22),
                  _row('Asgari ödeme', Fmt.moneyDetailed(current.minPayment),
                      color: AppColors.warning),
                  const Divider(height: 22),
                  _row('Ekstre kesim tarihi', Fmt.date(current.statementDate)),
                  const Divider(height: 22),
                  _row('Son ödeme tarihi',
                      '${Fmt.date(current.dueDate)} · ${Fmt.relativeDays(current.dueDate)}'),
                  const Divider(height: 22),
                  _row('Kart numarası', '**** **** **** ${current.last4}'),
                  const Divider(height: 22),
                  _row('Marka', current.brand.label),
                ]),
              ),
              const SizedBox(height: 18),
              if (current.currentDebt > 0) ...[
                ElevatedButton.icon(
                  onPressed: () => _pay(context, store, current,
                      current.currentDebt, 'Ekstrenin tamamı ödendi.'),
                  icon: const Icon(Icons.check_circle_outline),
                  label:
                      Text('Tamamını Öde (${Fmt.money(current.currentDebt)})'),
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: () => _pay(context, store, current,
                      current.minPayment, 'Asgari ödeme yapıldı.'),
                  icon: const Icon(Icons.payments_outlined),
                  label: Text('Asgari Öde (${Fmt.money(current.minPayment)})'),
                ),
              ] else
                AppCard(
                  color: AppColors.surfaceAlt,
                  child: Row(children: const [
                    IconBadge(
                        icon: Icons.verified_outlined,
                        color: AppColors.primary,
                        size: 38),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text(
                          'Bu kartın borcu kalmadı. Limitin tamamı kullanılabilir.',
                          style: TextStyle(
                              color: AppColors.textSecondary, fontSize: 13)),
                    ),
                  ]),
                ),
              const SizedBox(height: 22),
              SectionHeader(title: 'Kart Harcamaları (${txns.length})'),
              if (txns.isEmpty)
                const AppCard(
                  child: Text('Bu kartla yapılmış harcama kaydı yok.',
                      style: TextStyle(
                          color: AppColors.textSecondary, fontSize: 13)),
                )
              else
                ...txns.map((e) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: PaymentRow(
                        icon: e.category.icon,
                        color: e.category.color,
                        title: e.merchant,
                        subtitle: '${e.category.label} · ${Fmt.date(e.date)}',
                        amount: e.amount,
                        trailingNote: e.fromReceipt ? 'fişten' : null,
                      ),
                    )),
            ],
          ),
        );
      },
    );
  }

  void _pay(BuildContext context, AppStore store, CreditCard c, double amount,
      String msg) {
    store.payCard(c.id, amount);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  Widget _row(String label, String value, {Color? color}) => Row(children: [
        Expanded(
            child: Text(label,
                style: const TextStyle(
                    color: AppColors.textSecondary, fontSize: 13.5))),
        Text(value,
            style: TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 14,
                color: color ?? AppColors.textPrimary)),
      ]);
}
