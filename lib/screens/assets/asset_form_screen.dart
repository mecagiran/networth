import 'package:flutter/material.dart';

import '../../core/app_theme.dart';
import '../../data/app_store.dart';
import '../../data/models/models.dart';
import '../../widgets/common.dart';

/// EKRAN 7 - VARLIK EKLE
/// Ad, tur, deger ve not alanlariyla yeni varlik olusturur.
/// Kaydedilen varlik AppStore'a eklenir ve liste aninda guncellenir.
class AssetFormScreen extends StatefulWidget {
  const AssetFormScreen({super.key});

  @override
  State<AssetFormScreen> createState() => _AssetFormScreenState();
}

class _AssetFormScreenState extends State<AssetFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _valueCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();
  AssetType _type = AssetType.bank;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _valueCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    // Virgullu girisi (1.250,50) dogru sayiya cevir.
    final value = double.parse(_valueCtrl.text.replaceAll('.', '').replaceAll(',', '.'));
    AppStore.instance.addAsset(Asset(
      id: AppStore.instance.newId(),
      name: _nameCtrl.text.trim(),
      type: _type,
      value: value,
      changePct: 0,
      note: _noteCtrl.text.trim(),
      history: [value * 0.9, value * 0.94, value * 0.97, value * 0.98, value * 0.99, value],
    ));
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('"${_nameCtrl.text.trim()}" varlığı eklendi.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Varlık Ekle')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
          children: [
            const Text('Varlık türü',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
            const SizedBox(height: 12),
            // Tur secimi: her tur icin renkli kutu.
            GridView.count(
              crossAxisCount: 3,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 1.25,
              children: AssetType.values.map((t) {
                final sel = t == _type;
                return GestureDetector(
                  onTap: () => setState(() => _type = t),
                  child: Container(
                    decoration: BoxDecoration(
                      color: sel ? t.color.withValues(alpha: 0.16) : AppColors.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: sel ? t.color : AppColors.border, width: sel ? 1.6 : 1),
                    ),
                    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Icon(t.icon, color: sel ? t.color : AppColors.textSecondary, size: 24),
                      const SizedBox(height: 6),
                      Text(t.label,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: sel ? t.color : AppColors.textSecondary,
                          )),
                    ]),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 22),
            TextFormField(
              controller: _nameCtrl,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Varlık adı',
                hintText: 'Örn. Ziraat Vadesiz Hesap',
                prefixIcon: Icon(Icons.label_outline),
              ),
              validator: (v) => (v == null || v.trim().length < 2) ? 'Varlık adı gerekli' : null,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _valueCtrl,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Güncel değer',
                hintText: '0',
                prefixIcon: Icon(Icons.payments_outlined),
                suffixText: '₺',
              ),
              validator: (v) {
                if (v == null || v.trim().isEmpty) return 'Değer gerekli';
                final parsed = double.tryParse(v.replaceAll('.', '').replaceAll(',', '.'));
                if (parsed == null) return 'Geçerli bir sayı gir';
                if (parsed <= 0) return 'Değer sıfırdan büyük olmalı';
                return null;
              },
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _noteCtrl,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Not (opsiyonel)',
                hintText: 'Örn. maaş hesabı',
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 22),
            AppCard(
              color: AppColors.surfaceAlt,
              child: Row(children: [
                const IconBadge(icon: Icons.info_outline, color: AppColors.info, size: 38),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text(
                    'Bu sürümde veriler cihaz belleğinde tutulur. '
                    'Veritabanı entegrasyonu bir sonraki aşamada eklenecek.',
                    style: TextStyle(color: AppColors.textSecondary, fontSize: 12.5, height: 1.35),
                  ),
                ),
              ]),
            ),
            const SizedBox(height: 22),
            ElevatedButton.icon(
              onPressed: _save,
              icon: const Icon(Icons.check),
              label: const Text('Varlığı Kaydet'),
            ),
            const SizedBox(height: 10),
            OutlinedButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Vazgeç'),
            ),
          ],
        ),
      ),
    );
  }
}
