// Modül 1 — Varlık, Borç ve Raporlama | Melike Çağıran
import 'package:flutter/material.dart';

import '../../core/app_router.dart';
import '../../core/app_theme.dart';
import '../../core/formatters.dart';
import '../../data/app_store.dart';
import '../../data/models/models.dart';
import '../../widgets/charts.dart';
import '../../widgets/common.dart';
import 'asset_detail_screen.dart';

class AssetListScreen extends StatefulWidget {
  /// Alt menü sekmesi olarak açıldığında geri tuşu gösterilmez.
  final bool embedded;
  const AssetListScreen({super.key, this.embedded = false});

  @override
  State<AssetListScreen> createState() => _AssetListScreenState();
}

class _AssetListScreenState extends State<AssetListScreen> {
  int _filter = 0;

  List<String> get _filters =>
      ['Tümü', ...AssetType.values.map((t) => t.label)];

  @override
  Widget build(BuildContext context) {
    final store = AppStore.instance;
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        // Seçili filtreye göre listeyi daralt.
        final list = _filter == 0
            ? store.assets
            : store.assets
                .where((a) => a.type == AssetType.values[_filter - 1])
                .toList();
        final total = list.fold(0.0, (s, a) => s + a.value);

        return Scaffold(
          appBar: AppBar(
            automaticallyImplyLeading: !widget.embedded,
            title: const Text('Varlıklarım'),
            actions: [
              IconButton(
                icon: const Icon(Icons.add_circle_outline),
                tooltip: 'Varlık ekle',
                onPressed: () =>
                    Navigator.pushNamed(context, AppRoutes.assetForm),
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
                      Text(
                          _filter == 0
                              ? 'Toplam Varlık Değeri'
                              : '${_filters[_filter]} Toplamı',
                          style: const TextStyle(
                              color: AppColors.textSecondary, fontSize: 13)),
                      const SizedBox(height: 6),
                      Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(Fmt.money(total),
                                style: const TextStyle(
                                    fontSize: 28, fontWeight: FontWeight.w800)),
                            const SizedBox(width: 10),
                            const Padding(
                              padding: EdgeInsets.only(bottom: 6),
                              child: ChangeChip(pct: 3.6),
                            ),
                          ]),
                      const SizedBox(height: 6),
                      Text('${list.length} varlık listeleniyor',
                          style: const TextStyle(
                              color: AppColors.textMuted, fontSize: 12)),
                    ]),
              ),
              const SizedBox(height: 16),
              FilterChipBar(
                items: _filters,
                selected: _filter,
                onSelect: (i) => setState(() => _filter = i),
              ),
              const SizedBox(height: 16),
              if (list.isEmpty)
                const Padding(
                  padding: EdgeInsets.only(top: 40),
                  child: EmptyState(
                    icon: Icons.savings_outlined,
                    title: 'Bu kategoride varlık yok',
                    message:
                        'Sağ üstteki + butonuna dokunarak yeni bir varlık ekleyebilirsin.',
                  ),
                )
              else
                ...list.map((a) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _AssetRow(asset: a),
                    )),
            ],
          ),
          floatingActionButton: widget.embedded
              ? FloatingActionButton(
                  onPressed: () =>
                      Navigator.pushNamed(context, AppRoutes.assetForm),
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

class _AssetRow extends StatelessWidget {
  final Asset asset;
  const _AssetRow({required this.asset});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => AssetDetailScreen(asset: asset)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      child: Row(children: [
        IconBadge(icon: asset.type.icon, color: asset.type.color, size: 46),
        const SizedBox(width: 12),
        Expanded(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(asset.name,
                style:
                    const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
                maxLines: 1,
                overflow: TextOverflow.ellipsis),
            const SizedBox(height: 3),
            Text(asset.type.label,
                style: TextStyle(
                    color: asset.type.color,
                    fontSize: 12,
                    fontWeight: FontWeight.w600)),
          ]),
        ),
        if (asset.history.length > 1)
          SizedBox(
            width: 56,
            height: 34,
            child: MiniSparkline(
              values: asset.history,
              color:
                  asset.changePct >= 0 ? AppColors.primary : AppColors.danger,
            ),
          ),
        const SizedBox(width: 10),
        Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Text(Fmt.money(asset.value),
              style:
                  const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
          const SizedBox(height: 4),
          ChangeChip(pct: asset.changePct),
        ]),
      ]),
    );
  }
}
