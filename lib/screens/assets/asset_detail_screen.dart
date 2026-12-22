// Modül 1 — Varlık, Borç ve Raporlama | Melike Çağıran
import 'package:flutter/material.dart';

import '../../core/app_theme.dart';
import '../../core/formatters.dart';
import '../../data/app_store.dart';
import '../../data/models/models.dart';
import '../../widgets/charts.dart';
import '../../widgets/common.dart';

class AssetDetailScreen extends StatelessWidget {
  final Asset asset;
  const AssetDetailScreen({super.key, required this.asset});

  // Örnek hareket kayıtları; veritabanı gelince buradan okunacak.
  List<TxnRecord> get _transactions => [
        TxnRecord('Değer güncellemesi', asset.value * 0.04,
            DateTime.now().subtract(const Duration(days: 3))),
        TxnRecord('Ekleme', asset.value * 0.12,
            DateTime.now().subtract(const Duration(days: 18))),
        TxnRecord('Değer düşüşü', -asset.value * 0.03,
            DateTime.now().subtract(const Duration(days: 34))),
        TxnRecord(
            'İlk kayıt',
            asset.history.isEmpty ? asset.value : asset.history.first,
            DateTime.now().subtract(const Duration(days: 180))),
      ];

  @override
  Widget build(BuildContext context) {
    final monthLabels = AppStore.instance.last6Months;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Varlık Detayı'),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert),
            color: AppColors.surfaceAlt,
            onSelected: (v) async {
              if (v == 'delete') {
                final ok = await showDialog<bool>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    backgroundColor: AppColors.surface,
                    title: const Text('Varlığı sil'),
                    content: Text(
                        '"${asset.name}" kaydını silmek istediğine emin misin?'),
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
                  AppStore.instance.removeAsset(asset.id);
                  Navigator.pop(context);
                }
              }
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'edit', child: Text('Düzenle')),
              PopupMenuItem(value: 'delete', child: Text('Sil')),
            ],
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: [
          AppCard(
            padding: const EdgeInsets.all(20),
            child: Column(children: [
              IconBadge(
                  icon: asset.type.icon, color: asset.type.color, size: 62),
              const SizedBox(height: 14),
              Text(asset.name,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.w700)),
              const SizedBox(height: 4),
              Text(asset.type.label,
                  style: TextStyle(
                      color: asset.type.color, fontWeight: FontWeight.w600)),
              const SizedBox(height: 16),
              Text(Fmt.moneyDetailed(asset.value),
                  style: const TextStyle(
                      fontSize: 30, fontWeight: FontWeight.w800)),
              const SizedBox(height: 8),
              ChangeChip(pct: asset.changePct),
              if (asset.note.isNotEmpty) ...[
                const SizedBox(height: 14),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceAlt,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(children: [
                    const Icon(Icons.sticky_note_2_outlined,
                        size: 18, color: AppColors.textSecondary),
                    const SizedBox(width: 8),
                    Expanded(
                        child: Text(asset.note,
                            style: const TextStyle(
                                color: AppColors.textSecondary, fontSize: 13))),
                  ]),
                ),
              ],
            ]),
          ),
          const SizedBox(height: 22),
          const SectionHeader(title: 'Son 6 Ayın Değişimi'),
          AppCard(
            child: TrendLineChart(
              values: asset.history.isEmpty
                  ? [asset.value, asset.value]
                  : asset.history,
              labels: asset.history.isEmpty ? ['Şimdi', ''] : monthLabels,
              color:
                  asset.changePct >= 0 ? AppColors.primary : AppColors.danger,
              height: 190,
            ),
          ),
          const SizedBox(height: 22),
          const SectionHeader(title: 'Özet'),
          AppCard(
            child: Column(children: [
              _InfoRow(label: 'Varlık türü', value: asset.type.label),
              const Divider(height: 22),
              _InfoRow(
                label: 'Toplam varlığa oranı',
                value: Fmt.percent(asset.value / AppStore.instance.totalAssets),
              ),
              const Divider(height: 22),
              _InfoRow(
                label: '6 ay önceki değer',
                value: asset.history.isEmpty
                    ? '-'
                    : Fmt.money(asset.history.first),
              ),
              const Divider(height: 22),
              _InfoRow(
                label: 'Toplam kazanç / kayıp',
                value: asset.history.isEmpty
                    ? '-'
                    : Fmt.money(asset.value - asset.history.first),
                valueColor: asset.history.isEmpty
                    ? null
                    : (asset.value - asset.history.first >= 0
                        ? AppColors.primary
                        : AppColors.danger),
              ),
            ]),
          ),
          const SizedBox(height: 22),
          const SectionHeader(title: 'Son Hareketler'),
          ..._transactions.map((t) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: AppCard(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  child: Row(children: [
                    IconBadge(
                      icon: t.amount >= 0
                          ? Icons.arrow_downward
                          : Icons.arrow_upward,
                      color:
                          t.amount >= 0 ? AppColors.primary : AppColors.danger,
                      size: 38,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(t.title,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w600)),
                            const SizedBox(height: 2),
                            Text(Fmt.date(t.date),
                                style: const TextStyle(
                                    color: AppColors.textMuted, fontSize: 12)),
                          ]),
                    ),
                    Text('${t.amount >= 0 ? '+' : ''}${Fmt.money(t.amount)}',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: t.amount >= 0
                              ? AppColors.primary
                              : AppColors.danger,
                        )),
                  ]),
                ),
              )),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;
  const _InfoRow({required this.label, required this.value, this.valueColor});

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      Expanded(
          child: Text(label,
              style: const TextStyle(
                  color: AppColors.textSecondary, fontSize: 13.5))),
      Text(value,
          style: TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 14,
              color: valueColor ?? AppColors.textPrimary)),
    ]);
  }
}
