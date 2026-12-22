// Modül 1 — Varlık, Borç ve Raporlama | Melike Çağıran
import 'package:flutter/material.dart';

import '../core/app_theme.dart';
import '../core/formatters.dart';
import '../data/models/models.dart';

/// Gerçek bir kredi kartı görünümü: gradyan zemin, çip, temassız simgesi,
/// maskelenmiş numara ve marka yazısı.
class CreditCardView extends StatelessWidget {
  final CreditCard card;
  final VoidCallback? onTap;
  final bool compact;

  const CreditCardView(
      {super.key, required this.card, this.onTap, this.compact = false});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AspectRatio(
        aspectRatio: 1.586, // gerçek kart oranı (85.6 x 53.98 mm)
        child: Container(
          padding: EdgeInsets.all(compact ? 14 : 20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: card.gradient,
            ),
            boxShadow: [
              BoxShadow(
                color: card.gradient.last.withValues(alpha: 0.35),
                blurRadius: 22,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Stack(children: [
            Positioned(right: -30, top: -40, child: _bubble(120)),
            Positioned(right: 30, bottom: -60, child: _bubble(140)),
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(card.bankName,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: compact ? 13 : 15,
                        fontWeight: FontWeight.w700,
                      )),
                  Text(card.nickname,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.75),
                        fontSize: compact ? 10.5 : 12,
                      )),
                ]),
                const Spacer(),
                Icon(Icons.wifi,
                    color: Colors.white.withValues(alpha: 0.85),
                    size: compact ? 18 : 22),
              ]),
              SizedBox(height: compact ? 8 : 16),
              _chip(compact),
              const Spacer(),
              Text(
                '••••  ••••  ••••  ${card.last4}',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: compact ? 15 : 19,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.6,
                ),
              ),
              SizedBox(height: compact ? 6 : 12),
              Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('KART SAHİBİ',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.6),
                              fontSize: 7.5,
                              letterSpacing: 1.1,
                              fontWeight: FontWeight.w700,
                            )),
                        const SizedBox(height: 2),
                        Text(card.holder,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: compact ? 10.5 : 12,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.6,
                            )),
                      ]),
                ),
                Text(card.brand.label,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: compact ? 13 : 16,
                      fontWeight: FontWeight.w800,
                      fontStyle: FontStyle.italic,
                      letterSpacing: 0.5,
                    )),
              ]),
            ]),
          ]),
        ),
      ),
    );
  }

  Widget _bubble(double size) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white.withValues(alpha: 0.07),
        ),
      );

  /// Kart çipi: altın gradyan üzerine ince çizgiler.
  Widget _chip(bool compact) {
    final w = compact ? 30.0 : 42.0;
    return Container(
      width: w,
      height: w * 0.74,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(6),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFE6C878), Color(0xFFBF9B45)],
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: List.generate(
          3,
          (_) => Container(
            height: 1,
            margin: const EdgeInsets.symmetric(horizontal: 6),
            color: Colors.black.withValues(alpha: 0.18),
          ),
        ),
      ),
    );
  }
}

/// Kartın altındaki limit / kullanılabilir / doluluk şeridi.
class CardUsageBar extends StatelessWidget {
  final CreditCard card;
  const CardUsageBar({super.key, required this.card});

  @override
  Widget build(BuildContext context) {
    final u = card.utilization;
    final color = u > 0.8
        ? AppColors.danger
        : (u > 0.5 ? AppColors.warning : AppColors.primary);
    return Column(children: [
      Row(children: [
        _stat('Kullanılan', Fmt.money(card.currentDebt), color),
        const Spacer(),
        _stat(
            'Kullanılabilir', Fmt.money(card.available), AppColors.textPrimary,
            alignEnd: true),
      ]),
      const SizedBox(height: 10),
      ClipRRect(
        borderRadius: BorderRadius.circular(99),
        child: LinearProgressIndicator(
          value: u,
          minHeight: 8,
          backgroundColor: AppColors.surfaceAlt,
          valueColor: AlwaysStoppedAnimation(color),
        ),
      ),
      const SizedBox(height: 7),
      Row(children: [
        Text('Limit ${Fmt.money(card.limit)}',
            style: const TextStyle(color: AppColors.textMuted, fontSize: 11.5)),
        const Spacer(),
        Text('%${(u * 100).toStringAsFixed(0)} doluluk',
            style: TextStyle(
                color: color, fontSize: 11.5, fontWeight: FontWeight.w700)),
      ]),
    ]);
  }

  Widget _stat(String label, String value, Color color,
      {bool alignEnd = false}) {
    return Column(
      crossAxisAlignment:
          alignEnd ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(
                color: AppColors.textSecondary, fontSize: 11.5)),
        const SizedBox(height: 2),
        Text(value,
            style: TextStyle(
                fontSize: 15, fontWeight: FontWeight.w800, color: color)),
      ],
    );
  }
}
