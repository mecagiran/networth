// Ortak dosya | Melike Çağıran & Buse Çaltepe
import 'package:flutter/material.dart';
import '../../core/app_theme.dart';

// Her varlık türü kendi ikonu ve rengiyle geliyor.
enum AssetType { cash, bank, investment, crypto, realEstate, vehicle }

extension AssetTypeX on AssetType {
  String get label => switch (this) {
        AssetType.cash => 'Nakit',
        AssetType.bank => 'Banka',
        AssetType.investment => 'Yatırım',
        AssetType.crypto => 'Kripto',
        AssetType.realEstate => 'Gayrimenkul',
        AssetType.vehicle => 'Araç',
      };

  IconData get icon => switch (this) {
        AssetType.cash => Icons.payments_outlined,
        AssetType.bank => Icons.account_balance_outlined,
        AssetType.investment => Icons.trending_up,
        AssetType.crypto => Icons.currency_bitcoin,
        AssetType.realEstate => Icons.home_work_outlined,
        AssetType.vehicle => Icons.directions_car_outlined,
      };

  Color get color => switch (this) {
        AssetType.cash => AppColors.primary,
        AssetType.bank => AppColors.info,
        AssetType.investment => AppColors.purple,
        AssetType.crypto => AppColors.warning,
        AssetType.realEstate => const Color(0xFF4DD4E8),
        AssetType.vehicle => const Color(0xFF8DA2C0),
      };
}

class Asset {
  final String id;
  final String name;
  final AssetType type;
  final double value;
  final double changePct;
  final String note;
  final List<double> history;

  const Asset({
    required this.id,
    required this.name,
    required this.type,
    required this.value,
    this.changePct = 0,
    this.note = '',
    this.history = const [],
  });
}

class Debt {
  final String id;
  final String name;
  final String creditor;
  final double totalAmount;
  final double paidAmount;
  final int totalInstallments;
  final int paidInstallments;
  final double monthlyPayment;
  final DateTime nextDueDate;
  final double interestRate;

  const Debt({
    required this.id,
    required this.name,
    required this.creditor,
    required this.totalAmount,
    required this.paidAmount,
    required this.totalInstallments,
    required this.paidInstallments,
    required this.monthlyPayment,
    required this.nextDueDate,
    this.interestRate = 0,
  });

  double get remaining => totalAmount - paidAmount;
  double get progress => totalAmount == 0 ? 0 : (paidAmount / totalAmount).clamp(0, 1);
}

class Subscription {
  final String id;
  final String name;
  final String category;
  final double price;
  final String period;
  final DateTime nextRenewal;
  final Color color;
  final IconData icon;
  final bool active;

  const Subscription({
    required this.id,
    required this.name,
    required this.category,
    required this.price,
    required this.period,
    required this.nextRenewal,
    required this.color,
    required this.icon,
    this.active = true,
  });

  /// Yıllık abonelikleri de aylık maliyete çevirir, toplamlar ortak ölçüde olsun diye.
  double get monthlyCost => period == 'Yıllık' ? price / 12 : price;
}

class Bill {
  final String id;
  final String name;
  final String provider;
  final double amount;
  final DateTime dueDate;
  final bool isPaid;
  final IconData icon;

  const Bill({
    required this.id,
    required this.name,
    required this.provider,
    required this.amount,
    required this.dueDate,
    required this.isPaid,
    required this.icon,
  });

  bool get isOverdue => !isPaid && dueDate.isBefore(DateTime.now());

  Bill copyWith({bool? isPaid}) => Bill(
        id: id,
        name: name,
        provider: provider,
        amount: amount,
        dueDate: dueDate,
        isPaid: isPaid ?? this.isPaid,
        icon: icon,
      );
}

class TxnRecord {
  final String title;
  final double amount;
  final DateTime date;
  const TxnRecord(this.title, this.amount, this.date);
}

class AppNotification {
  final String title;
  final String body;
  final DateTime date;
  final IconData icon;
  final Color color;
  final bool unread;
  const AppNotification({
    required this.title,
    required this.body,
    required this.date,
    required this.icon,
    required this.color,
    this.unread = false,
  });

  AppNotification copyWith({bool? unread}) => AppNotification(
        title: title,
        body: body,
        date: date,
        icon: icon,
        color: color,
        unread: unread ?? this.unread,
      );
}

class AppUser {
  final String fullName;
  final String email;
  final String memberSince;
  const AppUser({required this.fullName, required this.email, required this.memberSince});
}
