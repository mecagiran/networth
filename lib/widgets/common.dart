// Modül 1 — Varlık, Borç ve Raporlama | Melike Çağıran
import 'package:flutter/material.dart';

import '../core/app_theme.dart';
import '../core/formatters.dart';

/// Tekrar eden kart görünümü: yumuşak gölge, basınca hafif küçülme.
class AppCard extends StatefulWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final Color? color;
  final List<BoxShadow>? shadow;
  final double radius;

  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.onTap,
    this.color,
    this.shadow,
    this.radius = AppRadius.lg,
  });

  @override
  State<AppCard> createState() => _AppCardState();
}

class _AppCardState extends State<AppCard> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final tappable = widget.onTap != null;
    return GestureDetector(
      onTapDown: tappable ? (_) => setState(() => _down = true) : null,
      onTapUp: tappable ? (_) => setState(() => _down = false) : null,
      onTapCancel: tappable ? () => setState(() => _down = false) : null,
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _down ? 0.975 : 1,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          padding: widget.padding,
          decoration: BoxDecoration(
            color: widget.color ?? AppColors.surface,
            borderRadius: BorderRadius.circular(widget.radius),
            boxShadow:
                _down ? AppShadows.card : (widget.shadow ?? AppShadows.card),
          ),
          child: widget.child,
        ),
      ),
    );
  }
}

/// Bölüm başlığı; sağda isteğe bağlı bir aksiyon bağlantısı taşır.
class SectionHeader extends StatelessWidget {
  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;
  const SectionHeader(
      {super.key, required this.title, this.actionLabel, this.onAction});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12, top: 4),
      child: Row(children: [
        Text(title, style: AppText.sectionTitle),
        const Spacer(),
        if (actionLabel != null)
          GestureDetector(
            onTap: onAction,
            behavior: HitTestBehavior.opaque,
            child: Row(children: [
              Text(actionLabel!,
                  style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primary)),
              const Icon(Icons.chevron_right,
                  size: 17, color: AppColors.primary),
            ]),
          ),
      ]),
    );
  }
}

/// Yuvarlak köşeli renkli ikon kutusu.
class IconBadge extends StatelessWidget {
  final IconData icon;
  final Color color;
  final double size;
  const IconBadge(
      {super.key, required this.icon, required this.color, this.size = 44});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.13),
        borderRadius: BorderRadius.circular(size * 0.32),
      ),
      child: Icon(icon, color: color, size: size * 0.5),
    );
  }
}

/// "+%8,1" biçiminde yeşil/kırmızı değişim etiketi.
class ChangeChip extends StatelessWidget {
  final double pct;
  final bool onDark;
  const ChangeChip({super.key, required this.pct, this.onDark = false});

  @override
  Widget build(BuildContext context) {
    final up = pct >= 0;
    final c =
        onDark ? AppColors.onHero : (up ? AppColors.primary : AppColors.danger);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: c.withValues(alpha: onDark ? 0.20 : 0.12),
        borderRadius: BorderRadius.circular(99),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(up ? Icons.trending_up : Icons.trending_down, size: 13, color: c),
        const SizedBox(width: 4),
        Text('${pct.abs().toStringAsFixed(1)}%',
            style: AppText.money.copyWith(color: c, fontSize: 12)),
      ]),
    );
  }
}

/// Özet kutusu: ikon, etiket, büyük değer ve alt not.
class StatTile extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  final String? sub;
  final VoidCallback? onTap;

  const StatTile({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
    this.sub,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 15),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          IconBadge(icon: icon, color: color, size: 32),
          const SizedBox(width: 9),
          Expanded(child: Text(label, style: AppText.label, maxLines: 2)),
        ]),
        const SizedBox(height: 13),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(value,
              style: AppText.money
                  .copyWith(fontSize: 20, color: AppColors.textPrimary)),
        ),
        if (sub != null) ...[
          const SizedBox(height: 3),
          Text(sub!,
              style: AppText.caption,
              maxLines: 1,
              overflow: TextOverflow.ellipsis),
        ],
      ]),
    );
  }
}

/// Liste boşken gösterilen bilgilendirme.
class EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;
  const EmptyState(
      {super.key,
      required this.icon,
      required this.title,
      required this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          IconBadge(icon: icon, color: AppColors.textMuted, size: 72),
          const SizedBox(height: 18),
          Text(title,
              style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.3)),
          const SizedBox(height: 6),
          Text(message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                  color: AppColors.textSecondary, fontSize: 13, height: 1.5)),
        ]),
      ),
    );
  }
}

/// İlerleme çubuğu; değeri değişince yumuşak geçiş yapar.
class ProgressBar extends StatelessWidget {
  final double value;
  final Color color;
  final double height;
  const ProgressBar(
      {super.key, required this.value, required this.color, this.height = 8});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(99),
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: value.clamp(0, 1)),
        duration: const Duration(milliseconds: 650),
        curve: Curves.easeOutCubic,
        builder: (_, v, __) => LinearProgressIndicator(
          value: v,
          minHeight: height,
          backgroundColor: AppColors.surfaceAlt,
          valueColor: AlwaysStoppedAnimation(color),
        ),
      ),
    );
  }
}

/// Yatay filtre çipleri.
class FilterChipBar extends StatelessWidget {
  final List<String> items;
  final int selected;
  final ValueChanged<int> onSelect;
  const FilterChipBar(
      {super.key,
      required this.items,
      required this.selected,
      required this.onSelect});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (_, i) {
          final sel = i == selected;
          return GestureDetector(
            onTap: () => onSelect(i),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              padding: const EdgeInsets.symmetric(horizontal: 17),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: sel ? AppColors.primary : AppColors.surface,
                borderRadius: BorderRadius.circular(99),
                boxShadow: sel
                    ? AppShadows.tinted(AppColors.primary)
                    : AppShadows.card,
              ),
              child: Text(items[i],
                  style: TextStyle(
                    color: sel ? AppColors.onPrimary : AppColors.textSecondary,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  )),
            ),
          );
        },
      ),
    );
  }
}

/// Ödeme / hareket satırı.
class PaymentRow extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final double amount;
  final String? trailingNote;
  final VoidCallback? onTap;
  final bool negative;

  const PaymentRow({
    super.key,
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.amount,
    this.trailingNote,
    this.onTap,
    this.negative = true,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      child: Row(children: [
        IconBadge(icon: icon, color: color),
        const SizedBox(width: 12),
        Expanded(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title,
                style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                    letterSpacing: -0.2),
                maxLines: 1,
                overflow: TextOverflow.ellipsis),
            const SizedBox(height: 2),
            Text(subtitle,
                style: AppText.caption,
                maxLines: 1,
                overflow: TextOverflow.ellipsis),
          ]),
        ),
        const SizedBox(width: 8),
        Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Text('${negative ? '-' : ''}${Fmt.money(amount)}',
              style: AppText.money.copyWith(
                  fontSize: 15,
                  color: negative ? AppColors.textPrimary : AppColors.primary)),
          if (trailingNote != null) ...[
            const SizedBox(height: 2),
            Text(trailingNote!, style: AppText.caption.copyWith(fontSize: 11)),
          ],
        ]),
      ]),
    );
  }
}

/// Sayıyı sıfırdan hedefe doğru sayarak gösterir.
class AnimatedMoney extends StatelessWidget {
  final double value;
  final TextStyle style;
  final bool compact;
  const AnimatedMoney({
    super.key,
    required this.value,
    required this.style,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: value),
      duration: const Duration(milliseconds: 900),
      curve: Curves.easeOutCubic,
      builder: (_, v, __) =>
          Text(compact ? Fmt.compact(v) : Fmt.money(v), style: style),
    );
  }
}

/// Ekran açılırken bölümleri sırayla aşağıdan yukarı getirir.
class FadeSlideIn extends StatefulWidget {
  final Widget child;
  final int index;
  const FadeSlideIn({super.key, required this.child, this.index = 0});

  @override
  State<FadeSlideIn> createState() => _FadeSlideInState();
}

class _FadeSlideInState extends State<FadeSlideIn>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 420),
  );

  @override
  void initState() {
    super.initState();
    Future.delayed(Duration(milliseconds: 60 * widget.index), () {
      if (mounted) _c.forward();
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final curve = CurvedAnimation(parent: _c, curve: Curves.easeOutCubic);
    return FadeTransition(
      opacity: curve,
      child: SlideTransition(
        position: Tween(begin: const Offset(0, 0.06), end: Offset.zero)
            .animate(curve),
        child: widget.child,
      ),
    );
  }
}
