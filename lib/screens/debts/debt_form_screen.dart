// Modül 1 — Varlık, Borç ve Raporlama | Melike Çağıran
import 'package:flutter/material.dart';

import '../../core/app_theme.dart';
import '../../core/formatters.dart';
import '../../data/app_store.dart';
import '../../data/models/models.dart';
import '../../widgets/common.dart';

class DebtFormScreen extends StatefulWidget {
  const DebtFormScreen({super.key});

  @override
  State<DebtFormScreen> createState() => _DebtFormScreenState();
}

class _DebtFormScreenState extends State<DebtFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _creditorCtrl = TextEditingController();
  final _amountCtrl = TextEditingController();
  final _installmentCtrl = TextEditingController(text: '12');
  DateTime _firstDue = DateTime.now().add(const Duration(days: 30));

  @override
  void dispose() {
    _nameCtrl.dispose();
    _creditorCtrl.dispose();
    _amountCtrl.dispose();
    _installmentCtrl.dispose();
    super.dispose();
  }

  double get _amount =>
      double.tryParse(
          _amountCtrl.text.replaceAll('.', '').replaceAll(',', '.')) ??
      0;
  int get _installments => int.tryParse(_installmentCtrl.text) ?? 1;
  // Tutar veya taksit sayısı değişince aylık taksit anında güncellenir.
  double get _monthly => _installments == 0 ? 0 : _amount / _installments;

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _firstDue,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365 * 10)),
      helpText: 'İlk ödeme tarihi',
    );
    if (picked != null) setState(() => _firstDue = picked);
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    AppStore.instance.addDebt(Debt(
      id: AppStore.instance.newId(),
      name: _nameCtrl.text.trim(),
      creditor: _creditorCtrl.text.trim().isEmpty
          ? 'Belirtilmedi'
          : _creditorCtrl.text.trim(),
      totalAmount: _amount,
      paidAmount: 0,
      totalInstallments: _installments,
      paidInstallments: 0,
      monthlyPayment: _monthly,
      nextDueDate: _firstDue,
    ));
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Borç kaydı eklendi.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Borç Ekle')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
          children: [
            TextFormField(
              controller: _nameCtrl,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Borç adı',
                hintText: 'Örn. İhtiyaç Kredisi',
                prefixIcon: Icon(Icons.label_outline),
              ),
              validator: (v) => (v == null || v.trim().length < 2)
                  ? 'Borç adı gerekli'
                  : null,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _creditorCtrl,
              decoration: const InputDecoration(
                labelText: 'Alacaklı / Kurum',
                hintText: 'Örn. Garanti BBVA',
                prefixIcon: Icon(Icons.account_balance_outlined),
              ),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _amountCtrl,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(
                labelText: 'Toplam borç tutarı',
                prefixIcon: Icon(Icons.payments_outlined),
                suffixText: '₺',
              ),
              validator: (v) {
                final parsed = double.tryParse(
                    (v ?? '').replaceAll('.', '').replaceAll(',', '.'));
                if (parsed == null || parsed <= 0) {
                  return 'Geçerli bir tutar gir';
                }
                return null;
              },
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _installmentCtrl,
              keyboardType: TextInputType.number,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(
                labelText: 'Taksit sayısı',
                prefixIcon: Icon(Icons.format_list_numbered),
                suffixText: 'ay',
              ),
              validator: (v) {
                final parsed = int.tryParse(v ?? '');
                if (parsed == null || parsed < 1) return 'En az 1 taksit';
                if (parsed > 120) return 'En fazla 120 taksit';
                return null;
              },
            ),
            const SizedBox(height: 14),
            InkWell(
              onTap: _pickDate,
              borderRadius: BorderRadius.circular(16),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
                decoration: BoxDecoration(
                  color: AppColors.surfaceAlt,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(children: [
                  const Icon(Icons.calendar_today_outlined,
                      size: 20, color: AppColors.textSecondary),
                  const SizedBox(width: 12),
                  const Text('İlk ödeme tarihi',
                      style: TextStyle(
                          color: AppColors.textSecondary, fontSize: 14)),
                  const Spacer(),
                  Text(Fmt.date(_firstDue),
                      style: const TextStyle(
                          fontWeight: FontWeight.w700, fontSize: 14)),
                  const Icon(Icons.chevron_right, color: AppColors.textMuted),
                ]),
              ),
            ),
            const SizedBox(height: 20),
            AppCard(
              color: AppColors.surfaceAlt,
              child: Column(children: [
                Row(children: [
                  const IconBadge(
                      icon: Icons.calculate_outlined,
                      color: AppColors.primary,
                      size: 38),
                  const SizedBox(width: 12),
                  const Expanded(
                      child: Text('Hesaplanan aylık taksit',
                          style: TextStyle(
                              color: AppColors.textSecondary, fontSize: 13))),
                  Text(Fmt.money(_monthly),
                      style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 17,
                          color: AppColors.primary)),
                ]),
                const Divider(height: 22),
                Row(children: [
                  const Expanded(
                      child: Text('Tahmini bitiş',
                          style: TextStyle(
                              color: AppColors.textSecondary, fontSize: 13))),
                  Text(
                      Fmt.month(DateTime(_firstDue.year,
                          _firstDue.month + _installments - 1, _firstDue.day)),
                      style: const TextStyle(
                          fontWeight: FontWeight.w700, fontSize: 13.5)),
                ]),
              ]),
            ),
            const SizedBox(height: 22),
            ElevatedButton.icon(
              onPressed: _save,
              icon: const Icon(Icons.check),
              label: const Text('Borcu Kaydet'),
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
