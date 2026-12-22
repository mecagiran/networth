// Modül 2 — Abonelik, Fatura ve Hesap | Buse Çaltepe
import 'dart:io';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';

import '../../core/app_theme.dart';
import '../../core/formatters.dart';
import '../../data/app_store.dart';
import '../../data/models/models.dart';
import '../../widgets/common.dart';

/// Harcama detayı. Fişten eklenmişse çekilen fotoğraf da burada görünür.
class ExpenseDetailScreen extends StatelessWidget {
  final Expense expense;
  const ExpenseDetailScreen({super.key, required this.expense});

  @override
  Widget build(BuildContext context) {
    final card = AppStore.instance.cardById(expense.cardId);
    final hasPhoto = !kIsWeb &&
        expense.receiptPath != null &&
        expense.receiptPath!.isNotEmpty &&
        File(expense.receiptPath!).existsSync();

    return Scaffold(
      appBar: AppBar(title: const Text('Harcama Detayı')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: [
          AppCard(
            padding: const EdgeInsets.all(20),
            child: Column(children: [
              IconBadge(
                  icon: expense.category.icon,
                  color: expense.category.color,
                  size: 62),
              const SizedBox(height: 14),
              Text(expense.merchant,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontSize: 19, fontWeight: FontWeight.w700)),
              const SizedBox(height: 4),
              Text(expense.category.label,
                  style: TextStyle(
                      color: expense.category.color,
                      fontWeight: FontWeight.w600)),
              const SizedBox(height: 16),
              Text(Fmt.moneyDetailed(expense.amount),
                  style: const TextStyle(
                      fontSize: 30, fontWeight: FontWeight.w800)),
              if (expense.fromReceipt) ...[
                const SizedBox(height: 12),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Row(mainAxisSize: MainAxisSize.min, children: [
                    Icon(Icons.document_scanner_outlined,
                        size: 15, color: AppColors.primary),
                    SizedBox(width: 6),
                    Text('Fiş taranarak eklendi',
                        style: TextStyle(
                            color: AppColors.primary,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600)),
                  ]),
                ),
              ],
            ]),
          ),
          const SizedBox(height: 22),
          const SectionHeader(title: 'Bilgiler'),
          AppCard(
            child: Column(children: [
              _row('Tarih', Fmt.date(expense.date)),
              const Divider(height: 22),
              _row('Kategori', expense.category.label),
              const Divider(height: 22),
              _row(
                  'Ödeme',
                  card == null
                      ? 'Nakit / belirtilmedi'
                      : '${card.bankName} ••${card.last4}'),
              const Divider(height: 22),
              _row('Kayıt yöntemi',
                  expense.fromReceipt ? 'Fiş tarama' : 'Elle giriş'),
            ]),
          ),
          if (hasPhoto) ...[
            const SizedBox(height: 22),
            const SectionHeader(title: 'Fiş Fotoğrafı'),
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child:
                  Image.file(File(expense.receiptPath!), fit: BoxFit.contain),
            ),
          ],
          const SizedBox(height: 22),
          OutlinedButton.icon(
            onPressed: () {
              AppStore.instance.removeExpense(expense.id);
              Navigator.pop(context);
            },
            icon: const Icon(Icons.delete_outline, color: AppColors.danger),
            label: const Text('Harcamayı Sil',
                style: TextStyle(color: AppColors.danger)),
          ),
        ],
      ),
    );
  }

  Widget _row(String label, String value) => Row(children: [
        Expanded(
            child: Text(label,
                style: const TextStyle(
                    color: AppColors.textSecondary, fontSize: 13.5))),
        Text(value,
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
      ]);
}
