// Modül 2 — Abonelik, Fatura ve Hesap | Buse Çaltepe
import 'package:flutter/material.dart';

import '../../core/app_theme.dart';
import '../../core/formatters.dart';
import '../../data/app_store.dart';
import '../../data/models/models.dart';

/// Fiş olmadan elle harcama ekleme formu.
class ExpenseFormScreen extends StatefulWidget {
  const ExpenseFormScreen({super.key});

  @override
  State<ExpenseFormScreen> createState() => _ExpenseFormScreenState();
}

class _ExpenseFormScreenState extends State<ExpenseFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _merchant = TextEditingController();
  final _amount = TextEditingController();
  DateTime _date = DateTime.now();
  ExpenseCategory _category = ExpenseCategory.market;
  String? _cardId;

  @override
  void dispose() {
    _merchant.dispose();
    _amount.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    AppStore.instance.addExpense(Expense(
      id: AppStore.instance.newId(),
      merchant: _merchant.text.trim(),
      amount:
          double.parse(_amount.text.replaceAll('.', '').replaceAll(',', '.')),
      date: _date,
      category: _category,
      cardId: _cardId,
    ));
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Harcama eklendi.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = AppStore.instance;
    return Scaffold(
      appBar: AppBar(title: const Text('Gider Ekle')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
          children: [
            const Text('Kategori',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
            const SizedBox(height: 12),
            GridView.count(
              crossAxisCount: 4,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 0.92,
              children: ExpenseCategory.values.map((c) {
                final sel = c == _category;
                return GestureDetector(
                  onTap: () => setState(() => _category = c),
                  child: Container(
                    decoration: BoxDecoration(
                      color: sel
                          ? c.color.withValues(alpha: 0.14)
                          : AppColors.surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                          color: sel ? c.color : AppColors.border,
                          width: sel ? 1.6 : 1),
                    ),
                    child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(c.icon,
                              size: 22,
                              color: sel ? c.color : AppColors.textSecondary),
                          const SizedBox(height: 6),
                          Text(c.label,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w600,
                                color: sel ? c.color : AppColors.textSecondary,
                              )),
                        ]),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 22),
            TextFormField(
              controller: _merchant,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Mağaza / açıklama',
                hintText: 'Örn. Migros',
                prefixIcon: Icon(Icons.store_outlined),
              ),
              validator: (v) => (v == null || v.trim().length < 2)
                  ? 'Mağaza adı gerekli'
                  : null,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _amount,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Tutar',
                prefixIcon: Icon(Icons.payments_outlined),
                suffixText: '₺',
              ),
              validator: (v) {
                final p = double.tryParse(
                    (v ?? '').replaceAll('.', '').replaceAll(',', '.'));
                if (p == null || p <= 0) return 'Geçerli bir tutar gir';
                return null;
              },
            ),
            const SizedBox(height: 14),
            InkWell(
              onTap: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: _date,
                  firstDate: DateTime(2020),
                  lastDate: DateTime.now().add(const Duration(days: 1)),
                );
                if (picked != null) setState(() => _date = picked);
              },
              borderRadius: BorderRadius.circular(16),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(children: [
                  const Icon(Icons.calendar_today_outlined,
                      size: 20, color: AppColors.textSecondary),
                  const SizedBox(width: 12),
                  const Text('Tarih',
                      style: TextStyle(
                          color: AppColors.textSecondary, fontSize: 14)),
                  const Spacer(),
                  Text(Fmt.date(_date),
                      style: const TextStyle(
                          fontWeight: FontWeight.w700, fontSize: 14)),
                  const Icon(Icons.chevron_right, color: AppColors.textMuted),
                ]),
              ),
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<String?>(
              initialValue: _cardId,
              decoration: const InputDecoration(
                  labelText: 'Ödeme kartı',
                  prefixIcon: Icon(Icons.credit_card)),
              items: [
                const DropdownMenuItem<String?>(
                    value: null, child: Text('Nakit / belirtilmedi')),
                ...store.cards.map((c) => DropdownMenuItem<String?>(
                      value: c.id,
                      child: Text('${c.bankName} ••${c.last4}'),
                    )),
              ],
              onChanged: (v) => setState(() => _cardId = v),
            ),
            const SizedBox(height: 22),
            ElevatedButton.icon(
              onPressed: _save,
              icon: const Icon(Icons.check),
              label: const Text('Gideri Kaydet'),
            ),
            const SizedBox(height: 10),
            OutlinedButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Vazgeç')),
          ],
        ),
      ),
    );
  }
}
