// Modül 1 — Varlık, Borç ve Raporlama | Melike Çağıran
import 'package:flutter/material.dart';

import '../../core/app_router.dart';
import '../../core/app_theme.dart';
import '../../core/formatters.dart';
import '../../data/app_store.dart';
import '../../data/models/models.dart';
import '../../widgets/common.dart';
import '../../widgets/credit_card_view.dart';
import 'card_detail_screen.dart';

/// Kredi kartlarının yatay kaydırmalı listesi. Seçilen kartın limit
/// doluluğu, ekstre bilgisi ve harcamaları altında gösterilir.
class CardListScreen extends StatefulWidget {
  final bool embedded;
  const CardListScreen({super.key, this.embedded = false});

  @override
  State<CardListScreen> createState() => _CardListScreenState();
}

class _CardListScreenState extends State<CardListScreen> {
  final _controller = PageController(viewportFraction: 0.87);
  int _page = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = AppStore.instance;
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        final cards = store.cards;
        final index = _page.clamp(0, cards.isEmpty ? 0 : cards.length - 1);
        final selected = cards.isEmpty ? null : cards[index];

        return Scaffold(
          appBar: AppBar(
            automaticallyImplyLeading: !widget.embedded,
            title: const Text('Kartlarım'),
            actions: [
              IconButton(
                icon: const Icon(Icons.add_circle_outline),
                tooltip: 'Kart ekle',
                onPressed: () =>
                    Navigator.pushNamed(context, AppRoutes.cardForm),
              ),
              const SizedBox(width: 8),
            ],
          ),
          body: cards.isEmpty
              ? const EmptyState(
                  icon: Icons.credit_card_off_outlined,
                  title: 'Kayıtlı kart yok',
                  message: 'Sağ üstteki + ile kredi kartı ekleyebilirsin.')
              : ListView(
                  padding: EdgeInsets.only(
                      bottom: widget.embedded
                          ? 96 + MediaQuery.paddingOf(context).bottom
                          : 28),
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
                      child: Row(children: [
                        Expanded(
                          child: StatTile(
                            label: 'Toplam Kart Borcu',
                            value: Fmt.money(store.totalCardDebt),
                            icon: Icons.credit_card,
                            color: AppColors.danger,
                            sub: '${cards.length} kart',
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: StatTile(
                            label: 'Kullanılabilir Limit',
                            value: Fmt.money(
                                store.totalCardLimit - store.totalCardDebt),
                            icon: Icons.account_balance_wallet_outlined,
                            color: AppColors.primary,
                            sub: 'Limit ${Fmt.compact(store.totalCardLimit)}',
                          ),
                        ),
                      ]),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      height:
                          MediaQuery.of(context).size.width * 0.87 / 1.586 + 6,
                      child: PageView.builder(
                        controller: _controller,
                        itemCount: cards.length,
                        onPageChanged: (i) => setState(() => _page = i),
                        itemBuilder: (_, i) => Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 7),
                          child: CreditCardView(
                            card: cards[i],
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) =>
                                      CardDetailScreen(card: cards[i])),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    // Sayfa noktaları
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(cards.length, (i) {
                        final active = i == index;
                        return AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          margin: const EdgeInsets.symmetric(horizontal: 3),
                          width: active ? 20 : 7,
                          height: 7,
                          decoration: BoxDecoration(
                            color:
                                active ? AppColors.primary : AppColors.border,
                            borderRadius: BorderRadius.circular(99),
                          ),
                        );
                      }),
                    ),
                    const SizedBox(height: 22),
                    if (selected != null) ...[
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: AppCard(
                          padding: const EdgeInsets.all(18),
                          child: CardUsageBar(card: selected),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Row(children: [
                          Expanded(
                            child: StatTile(
                              label: 'Asgari Ödeme',
                              value: Fmt.money(selected.minPayment),
                              icon: selected.currentDebt == 0
                                  ? Icons.check_circle_outline
                                  : Icons.priority_high,
                              color: selected.currentDebt == 0
                                  ? AppColors.primary
                                  : AppColors.warning,
                              sub: selected.currentDebt == 0
                                  ? 'Borç kalmadı'
                                  : Fmt.relativeDays(selected.dueDate),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: StatTile(
                              label: 'Son Ödeme',
                              value: Fmt.shortDate(selected.dueDate),
                              icon: Icons.event_outlined,
                              color: AppColors.info,
                              sub:
                                  'Ekstre ${Fmt.shortDate(selected.statementDate)}',
                            ),
                          ),
                        ]),
                      ),
                      const SizedBox(height: 14),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: ElevatedButton.icon(
                          onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) =>
                                    CardDetailScreen(card: selected)),
                          ),
                          icon: const Icon(Icons.receipt_long_outlined),
                          label: const Text('Ekstre ve Ödeme'),
                        ),
                      ),
                      const SizedBox(height: 22),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: SectionHeader(
                            title: '${selected.nickname} Harcamaları'),
                      ),
                      ...store
                          .expensesOfCard(selected.id)
                          .take(6)
                          .map((e) => Padding(
                                padding:
                                    const EdgeInsets.fromLTRB(16, 0, 16, 10),
                                child: PaymentRow(
                                  icon: e.category.icon,
                                  color: e.category.color,
                                  title: e.merchant,
                                  subtitle:
                                      '${e.category.label} · ${Fmt.shortDate(e.date)}',
                                  amount: e.amount,
                                  trailingNote: e.fromReceipt ? 'fişten' : null,
                                ),
                              )),
                      if (store.expensesOfCard(selected.id).isEmpty)
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 16),
                          child: AppCard(
                            child: Text('Bu kartla yapılmış harcama kaydı yok.',
                                style: TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 13)),
                          ),
                        ),
                    ],
                  ],
                ),
          floatingActionButton: widget.embedded
              ? FloatingActionButton(
                  onPressed: () =>
                      Navigator.pushNamed(context, AppRoutes.cardForm),
                  backgroundColor: AppColors.primary,
                  foregroundColor: AppColors.onPrimary,
                  child: const Icon(Icons.add_card),
                )
              : null,
        );
      },
    );
  }
}
