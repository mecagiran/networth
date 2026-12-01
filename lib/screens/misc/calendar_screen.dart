import 'package:flutter/material.dart';

import '../../core/app_theme.dart';
import '../../core/formatters.dart';
import '../../data/app_store.dart';
import '../../widgets/common.dart';

/// EKRAN 17 - ÖDEME TAKVİMİ
/// Fatura, abonelik ve kredi taksitlerini tek takvimde birlestirir.
/// Ay icindeki odemeli gunler nokta ile isaretlenir; bir gune
/// dokununca o gunun odemeleri altta listelenir.
class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  DateTime _month = DateTime(DateTime.now().year, DateTime.now().month);
  DateTime? _selected = DateTime.now();

  @override
  Widget build(BuildContext context) {
    final store = AppStore.instance;
    final payments = store.upcomingPayments;

    // Gun -> o gunku odemeler haritasi.
    final byDay = <int, List<UpcomingPayment>>{};
    for (final p in payments) {
      if (p.date.year == _month.year && p.date.month == _month.month) {
        byDay.putIfAbsent(p.date.day, () => []).add(p);
      }
    }

    final firstWeekday = DateTime(_month.year, _month.month, 1).weekday; // 1=Pazartesi
    final daysInMonth = DateTime(_month.year, _month.month + 1, 0).day;
    final selectedPayments = _selected == null
        ? <UpcomingPayment>[]
        : (byDay[_selected!.day] ?? <UpcomingPayment>[]);
    final monthTotal = byDay.values
        .expand((e) => e)
        .fold(0.0, (s, p) => s + p.amount);

    return Scaffold(
      appBar: AppBar(title: const Text('Ödeme Takvimi')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 28),
        children: [
          // --- Ay secici ---
          AppCard(
            child: Column(children: [
              Row(children: [
                IconButton(
                  icon: const Icon(Icons.chevron_left),
                  onPressed: () => setState(
                      () => _month = DateTime(_month.year, _month.month - 1)),
                ),
                Expanded(
                  child: Text(Fmt.month(_month),
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                ),
                IconButton(
                  icon: const Icon(Icons.chevron_right),
                  onPressed: () => setState(
                      () => _month = DateTime(_month.year, _month.month + 1)),
                ),
              ]),
              const SizedBox(height: 6),
              // Gun basliklari
              Row(
                children: const ['Pt', 'Sa', 'Ça', 'Pe', 'Cu', 'Ct', 'Pz']
                    .map((d) => Expanded(
                          child: Text(d,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                  color: AppColors.textMuted,
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600)),
                        ))
                    .toList(),
              ),
              const SizedBox(height: 8),
              // Takvim izgarasi: bos hucreler + ayin gunleri
              GridView.count(
                crossAxisCount: 7,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  for (var i = 1; i < firstWeekday; i++) const SizedBox.shrink(),
                  for (var day = 1; day <= daysInMonth; day++)
                    _DayCell(
                      day: day,
                      hasPayment: byDay.containsKey(day),
                      isToday: DateTime.now().day == day &&
                          DateTime.now().month == _month.month &&
                          DateTime.now().year == _month.year,
                      isSelected: _selected?.day == day &&
                          _selected?.month == _month.month &&
                          _selected?.year == _month.year,
                      onTap: () => setState(
                          () => _selected = DateTime(_month.year, _month.month, day)),
                    ),
                ],
              ),
            ]),
          ),
          const SizedBox(height: 16),
          Row(children: [
            Expanded(
              child: StatTile(
                label: 'Bu Ayın Ödemeleri',
                value: Fmt.money(monthTotal),
                icon: Icons.calendar_month_outlined,
                color: AppColors.warning,
                sub: '${byDay.values.expand((e) => e).length} ödeme',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: StatTile(
                label: 'Ödeme Olan Gün',
                value: '${byDay.keys.length}',
                icon: Icons.event_available_outlined,
                color: AppColors.info,
                sub: 'gün işaretli',
              ),
            ),
          ]),
          const SizedBox(height: 22),
          SectionHeader(
              title: _selected == null
                  ? 'Gün seç'
                  : '${Fmt.date(_selected!)} Ödemeleri'),
          if (selectedPayments.isEmpty)
            AppCard(
              child: Row(children: [
                const IconBadge(
                    icon: Icons.check_circle_outline, color: AppColors.primary, size: 40),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text('Bu gün için planlanmış bir ödeme yok.',
                      style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                ),
              ]),
            )
          else
            ...selectedPayments.map((p) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: PaymentRow(
                    icon: p.icon,
                    color: p.color,
                    title: p.title,
                    subtitle: p.subtitle,
                    amount: p.amount,
                    trailingNote: Fmt.relativeDays(p.date),
                  ),
                )),
          const SizedBox(height: 22),
          const SectionHeader(title: 'Tüm Yaklaşan Ödemeler'),
          ...payments.take(8).map((p) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: PaymentRow(
                  icon: p.icon,
                  color: p.color,
                  title: p.title,
                  subtitle: '${p.subtitle} · ${Fmt.shortDate(p.date)}',
                  amount: p.amount,
                  trailingNote: Fmt.relativeDays(p.date),
                ),
              )),
        ],
      ),
    );
  }
}

/// Takvimdeki tek gun hucresi.
class _DayCell extends StatelessWidget {
  final int day;
  final bool hasPayment;
  final bool isToday;
  final bool isSelected;
  final VoidCallback onTap;
  const _DayCell({
    required this.day,
    required this.hasPayment,
    required this.isToday,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primary
              : (isToday ? AppColors.surfaceAlt : Colors.transparent),
          borderRadius: BorderRadius.circular(10),
          border: isToday && !isSelected
              ? Border.all(color: AppColors.primary.withValues(alpha: 0.6))
              : null,
        ),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Text('$day',
              style: TextStyle(
                fontSize: 13,
                fontWeight: isSelected || isToday ? FontWeight.w800 : FontWeight.w500,
                color: isSelected ? const Color(0xFF04231B) : AppColors.textPrimary,
              )),
          const SizedBox(height: 3),
          // Odeme olan gunlerde kucuk nokta.
          Container(
            width: 5,
            height: 5,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: hasPayment
                  ? (isSelected ? const Color(0xFF04231B) : AppColors.warning)
                  : Colors.transparent,
            ),
          ),
        ]),
      ),
    );
  }
}
