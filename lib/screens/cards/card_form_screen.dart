// Modül 1 — Varlık, Borç ve Raporlama | Melike Çağıran
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/app_theme.dart';
import '../../data/app_store.dart';
import '../../data/models/models.dart';
import '../../widgets/common.dart';
import '../../widgets/credit_card_view.dart';

/// Kart ekleme formu. Yazdıkça üstteki kart görseli anlık güncellenir.
class CardFormScreen extends StatefulWidget {
  const CardFormScreen({super.key});

  @override
  State<CardFormScreen> createState() => _CardFormScreenState();
}

class _CardFormScreenState extends State<CardFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _bank = TextEditingController();
  final _nickname = TextEditingController(text: 'Kredi Kartı');
  final _last4 = TextEditingController();
  final _holder = TextEditingController();
  final _limit = TextEditingController();
  final _debt = TextEditingController(text: '0');
  CardBrand _brand = CardBrand.visa;
  int _theme = 0;
  int _statementDay = 5;
  int _dueDay = 15;

  static const _themes = [
    [Color(0xFF1B3A6B), Color(0xFF2F6FB5)],
    [Color(0xFF4B2E83), Color(0xFF8257D9)],
    [Color(0xFF0B4F43), Color(0xFF13A07E)],
    [Color(0xFF8A3B12), Color(0xFFD9772B)],
    [Color(0xFF6B1030), Color(0xFFC0315C)],
    [Color(0xFF1C2230), Color(0xFF414C62)],
  ];

  @override
  void dispose() {
    for (final c in [_bank, _nickname, _last4, _holder, _limit, _debt]) {
      c.dispose();
    }
    super.dispose();
  }

  double _num(TextEditingController c) =>
      double.tryParse(c.text.replaceAll('.', '').replaceAll(',', '.')) ?? 0;

  CreditCard get _preview => CreditCard(
        id: 'preview',
        bankName: _bank.text.trim().isEmpty ? 'Banka Adı' : _bank.text.trim(),
        nickname: _nickname.text.trim().isEmpty
            ? 'Kredi Kartı'
            : _nickname.text.trim(),
        last4: _last4.text.padRight(4, '•').substring(0, 4),
        holder: _holder.text.trim().isEmpty
            ? 'KART SAHİBİ'
            : _holder.text.trim().toUpperCase(),
        brand: _brand,
        limit: _num(_limit),
        currentDebt: _num(_debt),
        minPayment: _num(_debt) * 0.2,
        statementDate:
            DateTime(DateTime.now().year, DateTime.now().month, _statementDay),
        dueDate: DateTime(DateTime.now().year, DateTime.now().month, _dueDay),
        gradient: _themes[_theme],
      );

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final c = _preview;
    AppStore.instance.addCard(CreditCard(
      id: AppStore.instance.newId(),
      bankName: c.bankName,
      nickname: c.nickname,
      last4: c.last4,
      holder: c.holder,
      brand: c.brand,
      limit: c.limit,
      currentDebt: c.currentDebt,
      minPayment: (c.currentDebt * 0.2).roundToDouble(),
      statementDate: c.statementDate,
      dueDate: c.dueDate,
      gradient: c.gradient,
    ));
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${c.bankName} kartı eklendi.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Kart Ekle')),
      body: Form(
        key: _formKey,
        onChanged: () => setState(() {}),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
          children: [
            CreditCardView(card: _preview),
            const SizedBox(height: 22),
            TextFormField(
              controller: _bank,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Banka',
                hintText: 'Örn. Yapı Kredi',
                prefixIcon: Icon(Icons.account_balance_outlined),
              ),
              validator: (v) => (v == null || v.trim().length < 2)
                  ? 'Banka adı gerekli'
                  : null,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _nickname,
              decoration: const InputDecoration(
                labelText: 'Kart adı',
                hintText: 'Örn. World Kart',
                prefixIcon: Icon(Icons.label_outline),
              ),
            ),
            const SizedBox(height: 14),
            Row(children: [
              Expanded(
                child: TextFormField(
                  controller: _last4,
                  keyboardType: TextInputType.number,
                  maxLength: 4,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: const InputDecoration(
                    labelText: 'Son 4 hane',
                    counterText: '',
                    prefixIcon: Icon(Icons.pin_outlined),
                  ),
                  validator: (v) =>
                      (v == null || v.length != 4) ? '4 hane girin' : null,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: DropdownButtonFormField<CardBrand>(
                  initialValue: _brand,
                  decoration: const InputDecoration(labelText: 'Marka'),
                  items: CardBrand.values
                      .map((b) =>
                          DropdownMenuItem(value: b, child: Text(b.label)))
                      .toList(),
                  onChanged: (v) => setState(() => _brand = v ?? _brand),
                ),
              ),
            ]),
            const SizedBox(height: 14),
            TextFormField(
              controller: _holder,
              textCapitalization: TextCapitalization.characters,
              decoration: const InputDecoration(
                labelText: 'Kart sahibi',
                prefixIcon: Icon(Icons.person_outline),
              ),
              validator: (v) => (v == null || v.trim().length < 3)
                  ? 'Ad soyad gerekli'
                  : null,
            ),
            const SizedBox(height: 14),
            Row(children: [
              Expanded(
                child: TextFormField(
                  controller: _limit,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                      labelText: 'Limit', suffixText: '₺'),
                  validator: (v) => _num(_limit) <= 0 ? 'Limit girin' : null,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextFormField(
                  controller: _debt,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                      labelText: 'Güncel borç', suffixText: '₺'),
                  validator: (v) => _num(_debt) > _num(_limit)
                      ? 'Borç limitten büyük olamaz'
                      : null,
                ),
              ),
            ]),
            const SizedBox(height: 18),
            const Text('Kart rengi',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
            const SizedBox(height: 10),
            SizedBox(
              height: 44,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _themes.length,
                separatorBuilder: (_, __) => const SizedBox(width: 10),
                itemBuilder: (_, i) => GestureDetector(
                  onTap: () => setState(() => _theme = i),
                  child: Container(
                    width: 56,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(colors: _themes[i]),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: _theme == i
                            ? AppColors.textPrimary
                            : Colors.transparent,
                        width: 2.5,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Row(children: [
              Expanded(
                  child: _dayPicker('Ekstre günü', _statementDay,
                      (v) => setState(() => _statementDay = v))),
              const SizedBox(width: 12),
              Expanded(
                  child: _dayPicker('Son ödeme günü', _dueDay,
                      (v) => setState(() => _dueDay = v))),
            ]),
            const SizedBox(height: 22),
            ElevatedButton.icon(
              onPressed: _save,
              icon: const Icon(Icons.check),
              label: const Text('Kartı Kaydet'),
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

  Widget _dayPicker(String label, int value, ValueChanged<int> onChanged) {
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label,
            style:
                const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
        DropdownButton<int>(
          value: value,
          isExpanded: true,
          underline: const SizedBox.shrink(),
          items: List.generate(28, (i) => i + 1)
              .map((d) => DropdownMenuItem(value: d, child: Text("Ayın $d'i")))
              .toList(),
          onChanged: (v) => onChanged(v ?? value),
        ),
      ]),
    );
  }
}
