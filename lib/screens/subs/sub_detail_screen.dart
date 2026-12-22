// Modül 2 — Abonelik, Fatura ve Hesap | Buse Çaltepe
import 'package:flutter/material.dart';

import '../../core/app_theme.dart';
import '../../core/formatters.dart';
import '../../data/app_store.dart';
import '../../data/models/models.dart';
import '../../widgets/common.dart';

class SubDetailScreen extends StatelessWidget {
  final Subscription sub;
  const SubDetailScreen({super.key, required this.sub});

  @override
  Widget build(BuildContext context) {
    // Son 6 ödemeyi yenileme tarihinden geriye doğru üretir.
    final history = List.generate(6, (i) {
      final d = DateTime(sub.nextRenewal.year, sub.nextRenewal.month - (i + 1),
          sub.nextRenewal.day);
      return d;
    });
    return Scaffold(
      appBar: AppBar(title: const Text('Abonelik Detayı')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: [
          AppCard(
            padding: const EdgeInsets.all(20),
            child: Column(children: [
              IconBadge(icon: sub.icon, color: sub.color, size: 62),
              const SizedBox(height: 14),
              Text(sub.name,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontSize: 19, fontWeight: FontWeight.w700)),
              const SizedBox(height: 4),
              Text(sub.category,
                  style: TextStyle(
                      color: sub.color,
                      fontWeight: FontWeight.w600,
                      fontSize: 13)),
              const SizedBox(height: 18),
              Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(Fmt.moneyDetailed(sub.price),
                        style: const TextStyle(
                            fontSize: 30, fontWeight: FontWeight.w800)),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 5, left: 4),
                      child: Text('/${sub.period == 'Yıllık' ? 'yıl' : 'ay'}',
                          style: const TextStyle(
                              color: AppColors.textMuted, fontSize: 14)),
                    ),
                  ]),
              const SizedBox(height: 14),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: AppColors.warning.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  const Icon(Icons.autorenew,
                      size: 16, color: AppColors.warning),
                  const SizedBox(width: 8),
                  Text('${Fmt.relativeDays(sub.nextRenewal)} yenilenecek',
                      style: const TextStyle(
                          color: AppColors.warning,
                          fontSize: 13,
                          fontWeight: FontWeight.w600)),
                ]),
              ),
            ]),
          ),
          const SizedBox(height: 22),
          const SectionHeader(title: 'Maliyet Analizi'),
          AppCard(
            child: Column(children: [
              _Row(
                  label: 'Aylık maliyet',
                  value: Fmt.moneyDetailed(sub.monthlyCost)),
              const Divider(height: 22),
              _Row(
                  label: 'Yıllık maliyet',
                  value: Fmt.money(sub.monthlyCost * 12)),
              const Divider(height: 22),
              _Row(
                label: 'Tüm aboneliklere oranı',
                value: Fmt.percent(sub.monthlyCost /
                    AppStore.instance.monthlySubscriptionCost),
              ),
              const Divider(height: 22),
              _Row(label: 'Ödeme periyodu', value: sub.period),
              const Divider(height: 22),
              _Row(label: 'Sonraki yenileme', value: Fmt.date(sub.nextRenewal)),
            ]),
          ),
          const SizedBox(height: 22),
          const SectionHeader(title: 'Ödeme Geçmişi'),
          ...history.map((d) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: AppCard(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  child: Row(children: [
                    const IconBadge(
                        icon: Icons.check_circle_outline,
                        color: AppColors.primary,
                        size: 36),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(Fmt.month(d),
                                style: const TextStyle(
                                    fontWeight: FontWeight.w600, fontSize: 14)),
                            Text('Otomatik ödeme',
                                style: const TextStyle(
                                    color: AppColors.textMuted,
                                    fontSize: 11.5)),
                          ]),
                    ),
                    Text(Fmt.money(sub.price),
                        style: const TextStyle(fontWeight: FontWeight.w700)),
                  ]),
                ),
              )),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () async {
              final ok = await showDialog<bool>(
                context: context,
                builder: (ctx) => AlertDialog(
                  backgroundColor: AppColors.surface,
                  title: const Text('Aboneliği iptal et'),
                  content: Text(
                      '${sub.name} aboneliğini listeden kaldırmak istiyor musun?'),
                  actions: [
                    TextButton(
                        onPressed: () => Navigator.pop(ctx, false),
                        child: const Text('Vazgeç')),
                    TextButton(
                      onPressed: () => Navigator.pop(ctx, true),
                      child: const Text('İptal et',
                          style: TextStyle(color: AppColors.danger)),
                    ),
                  ],
                ),
              );
              if (ok == true && context.mounted) {
                AppStore.instance.removeSubscription(sub.id);
                Navigator.pop(context);
              }
            },
            icon: const Icon(Icons.cancel_outlined, color: AppColors.danger),
            label: const Text('Aboneliği İptal Et',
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
