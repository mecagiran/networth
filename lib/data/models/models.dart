// Ortak dosya | Melike Çağıran & Buse Çaltepe
import 'dart:typed_data';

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
  double get progress =>
      totalAmount == 0 ? 0 : (paidAmount / totalAmount).clamp(0, 1);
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
  final String id;
  final String title;
  final String body;
  final DateTime date;
  final IconData icon;
  final Color color;
  final bool unread;
  const AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.date,
    required this.icon,
    required this.color,
    this.unread = false,
  });

  AppNotification copyWith({bool? unread}) => AppNotification(
        id: id,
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
  const AppUser(
      {required this.fullName, required this.email, required this.memberSince});
}

enum CardBrand { visa, mastercard, troy, amex }

extension CardBrandX on CardBrand {
  String get label => switch (this) {
        CardBrand.visa => 'VISA',
        CardBrand.mastercard => 'Mastercard',
        CardBrand.troy => 'TROY',
        CardBrand.amex => 'AMEX',
      };
}

/// Kredi kartı. Limit ve güncel borçtan kullanılabilir bakiye hesaplanır.
class CreditCard {
  final String id;
  final String bankName;
  final String nickname;
  final String last4;
  final String holder;
  final CardBrand brand;
  final double limit;
  final double currentDebt;
  final double minPayment;
  final DateTime statementDate;
  final DateTime dueDate;
  final List<Color> gradient;

  const CreditCard({
    required this.id,
    required this.bankName,
    required this.nickname,
    required this.last4,
    required this.holder,
    required this.brand,
    required this.limit,
    required this.currentDebt,
    required this.minPayment,
    required this.statementDate,
    required this.dueDate,
    required this.gradient,
  });

  double get available => (limit - currentDebt).clamp(0, limit);
  double get utilization => limit == 0 ? 0 : (currentDebt / limit).clamp(0, 1);

  CreditCard copyWith({double? currentDebt, double? minPayment}) => CreditCard(
        id: id,
        bankName: bankName,
        nickname: nickname,
        last4: last4,
        holder: holder,
        brand: brand,
        limit: limit,
        currentDebt: currentDebt ?? this.currentDebt,
        minPayment: minPayment ?? this.minPayment,
        statementDate: statementDate,
        dueDate: dueDate,
        gradient: gradient,
      );
}

enum ExpenseCategory {
  market,
  yemek,
  ulasim,
  fatura,
  giyim,
  saglik,
  eglence,
  diger
}

extension ExpenseCategoryX on ExpenseCategory {
  String get label => switch (this) {
        ExpenseCategory.market => 'Market',
        ExpenseCategory.yemek => 'Yeme & İçme',
        ExpenseCategory.ulasim => 'Ulaşım',
        ExpenseCategory.fatura => 'Fatura',
        ExpenseCategory.giyim => 'Giyim',
        ExpenseCategory.saglik => 'Sağlık',
        ExpenseCategory.eglence => 'Eğlence',
        ExpenseCategory.diger => 'Diğer',
      };

  IconData get icon => switch (this) {
        ExpenseCategory.market => Icons.shopping_cart_outlined,
        ExpenseCategory.yemek => Icons.restaurant_outlined,
        ExpenseCategory.ulasim => Icons.directions_bus_outlined,
        ExpenseCategory.fatura => Icons.receipt_long_outlined,
        ExpenseCategory.giyim => Icons.checkroom_outlined,
        ExpenseCategory.saglik => Icons.medical_services_outlined,
        ExpenseCategory.eglence => Icons.sports_esports_outlined,
        ExpenseCategory.diger => Icons.more_horiz,
      };

  Color get color => switch (this) {
        ExpenseCategory.market => const Color(0xFF0FA37F),
        ExpenseCategory.yemek => const Color(0xFFDC8A12),
        ExpenseCategory.ulasim => const Color(0xFF3B6FE0),
        ExpenseCategory.fatura => const Color(0xFF7C5CE0),
        ExpenseCategory.giyim => const Color(0xFFE0609B),
        ExpenseCategory.saglik => const Color(0xFFE04B52),
        ExpenseCategory.eglence => const Color(0xFF17A2B8),
        ExpenseCategory.diger => const Color(0xFF8C99AA),
      };
}

/// Tek bir harcama kaydı. Fişten gelenlerde [fromReceipt] true olur ve
/// [receiptPath] çekilen fotoğrafın cihazdaki yolunu tutar.
class Expense {
  final String id;
  final String merchant;
  final double amount;
  final DateTime date;
  final ExpenseCategory category;
  final String? cardId;
  final String? receiptPath;
  final bool fromReceipt;
  final String note;

  const Expense({
    required this.id,
    required this.merchant,
    required this.amount,
    required this.date,
    required this.category,
    this.cardId,
    this.receiptPath,
    this.fromReceipt = false,
    this.note = '',
  });
}

/// Fişten okunan ham sonuç: OCR'ın bulabildiği alanlar.
class ReceiptResult {
  final String? merchant;
  final double? total;
  final DateTime? date;
  final String rawText;
  final String imagePath;

  /// Tarayıcıda dosya sistemi olmadığı için görsel baytlarıyla taşınır.
  final Uint8List? imageBytes;

  const ReceiptResult({
    this.merchant,
    this.total,
    this.date,
    required this.rawText,
    required this.imagePath,
    this.imageBytes,
  });

  bool get isEmpty => merchant == null && total == null;
}
