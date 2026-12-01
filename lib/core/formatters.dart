import 'package:intl/intl.dart';

/// Para ve tarih bicimlendirme yardimcilari (tum ekranlar bunu kullanir).
class Fmt {
  static final _money = NumberFormat.currency(
    locale: 'tr_TR',
    symbol: '₺',
    decimalDigits: 0,
  );
  static final _moneyDetailed = NumberFormat.currency(
    locale: 'tr_TR',
    symbol: '₺',
    decimalDigits: 2,
  );
  static final _date = DateFormat('d MMMM yyyy', 'tr_TR');
  static final _shortDate = DateFormat('d MMM', 'tr_TR');
  static final _monthName = DateFormat('MMMM yyyy', 'tr_TR');

  static String money(num v) => _money.format(v);
  static String moneyDetailed(num v) => _moneyDetailed.format(v);
  static String compact(num v) {
    if (v.abs() >= 1000000) return '₺${(v / 1000000).toStringAsFixed(1)}M';
    if (v.abs() >= 1000) return '₺${(v / 1000).toStringAsFixed(0)}B';
    return '₺${v.toStringAsFixed(0)}';
  }

  static String date(DateTime d) => _date.format(d);
  static String shortDate(DateTime d) => _shortDate.format(d);
  static String month(DateTime d) => _monthName.format(d);

  /// "3 gun kaldi" / "2 gun gecti" gibi insan dilinde ifade uretir.
  static String relativeDays(DateTime target) {
    final now = DateTime.now();
    final diff = DateTime(target.year, target.month, target.day)
        .difference(DateTime(now.year, now.month, now.day))
        .inDays;
    if (diff == 0) return 'Bugün';
    if (diff == 1) return 'Yarın';
    if (diff > 1) return '$diff gün kaldı';
    if (diff == -1) return '1 gün gecikti';
    return '${diff.abs()} gün gecikti';
  }

  static String percent(num v) => '${(v * 100).toStringAsFixed(0)}%';
}
