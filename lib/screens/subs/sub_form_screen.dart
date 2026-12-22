// Modül 2 — Abonelik, Fatura ve Hesap | Buse Çaltepe
import 'package:flutter/material.dart';

import '../../core/app_theme.dart';
import '../../core/formatters.dart';
import '../../data/app_store.dart';
import '../../data/models/models.dart';
import '../../widgets/common.dart';

class SubFormScreen extends StatefulWidget {
  const SubFormScreen({super.key});

  @override
  State<SubFormScreen> createState() => _SubFormScreenState();
}

class _SubFormScreenState extends State<SubFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  String _category = 'Eğlence';
  String _period = 'Aylık';
  DateTime _renewal = DateTime.now().add(const Duration(days: 30));
  IconData _icon = Icons.movie_outlined;
  Color _color = AppColors.info;

  final _categories = [
    'Eğlence',
    'Müzik',
    'Depolama',
    'Yazılım',
    'Sağlık',
    'Eğitim',
    'Diğer'
  ];

  // Sık kullanılan servisler için hazır şablonlar.
  final _presets = [
    ('Netflix', 229.99, 'Eğlence', Icons.movie_outlined, Color(0xFFE50914)),
    ('Spotify', 99.99, 'Müzik', Icons.headphones_outlined, Color(0xFF1DB954)),
    ('iCloud+', 59.99, 'Depolama', Icons.cloud_outlined, Color(0xFF5B8CFF)),
    (
      'YouTube',
      119.99,
      'Eğlence',
      Icons.play_circle_outline,
      Color(0xFFFF0000)
    ),
  ];

  @override
  void dispose() {
    _nameCtrl.dispose();
    _priceCtrl.dispose();
    super.dispose();
  }

  void _applyPreset((String, double, String, IconData, Color) p) {
    setState(() {
      _nameCtrl.text = p.$1;
      _priceCtrl.text = p.$2.toStringAsFixed(2).replaceAll('.', ',');
      _category = p.$3;
      _icon = p.$4;
      _color = p.$5;
    });
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _renewal,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365 * 3)),
      helpText: 'Sonraki yenileme tarihi',
    );
    if (picked != null) setState(() => _renewal = picked);
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    AppStore.instance.addSubscription(Subscription(
      id: AppStore.instance.newId(),
      name: _nameCtrl.text.trim(),
      category: _category,
      price: double.parse(
          _priceCtrl.text.replaceAll('.', '').replaceAll(',', '.')),
      period: _period,
      nextRenewal: _renewal,
      color: _color,
      icon: _icon,
    ));
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Abonelik eklendi.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Abonelik Ekle')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
          children: [
            const Text('Hızlı seçim',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
            const SizedBox(height: 10),
            SizedBox(
              height: 92,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _presets.length,
                separatorBuilder: (_, __) => const SizedBox(width: 10),
                itemBuilder: (_, i) {
                  final p = _presets[i];
                  return GestureDetector(
                    onTap: () => _applyPreset(p),
                    child: Container(
                      width: 84,
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            IconBadge(icon: p.$4, color: p.$5, size: 36),
                            const SizedBox(height: 8),
                            Text(p.$1,
                                style: const TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w600),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis),
                          ]),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 22),
            TextFormField(
              controller: _nameCtrl,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Abonelik adı',
                hintText: 'Örn. Netflix Standart',
                prefixIcon: Icon(Icons.label_outline),
              ),
              validator: (v) => (v == null || v.trim().length < 2)
                  ? 'Abonelik adı gerekli'
                  : null,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _priceCtrl,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Tutar',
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
            const SizedBox(height: 16),
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(
                    value: 'Aylık',
                    label: Text('Aylık'),
                    icon: Icon(Icons.repeat)),
                ButtonSegment(
                    value: 'Yıllık',
                    label: Text('Yıllık'),
                    icon: Icon(Icons.calendar_today)),
              ],
              selected: {_period},
              onSelectionChanged: (s) => setState(() => _period = s.first),
              style: SegmentedButton.styleFrom(
                backgroundColor: AppColors.surfaceAlt,
                selectedBackgroundColor:
                    AppColors.primary.withValues(alpha: 0.2),
                selectedForegroundColor: AppColors.primary,
                side: const BorderSide(color: AppColors.border),
              ),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              initialValue: _category,
              dropdownColor: AppColors.surfaceAlt,
              decoration: const InputDecoration(
                labelText: 'Kategori',
                prefixIcon: Icon(Icons.category_outlined),
              ),
              items: _categories
                  .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                  .toList(),
              onChanged: (v) => setState(() => _category = v ?? _category),
            ),
            const SizedBox(height: 16),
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
                  const Icon(Icons.event_outlined,
                      size: 20, color: AppColors.textSecondary),
                  const SizedBox(width: 12),
                  const Text('Sonraki yenileme',
                      style: TextStyle(
                          color: AppColors.textSecondary, fontSize: 14)),
                  const Spacer(),
                  Text(Fmt.date(_renewal),
                      style: const TextStyle(
                          fontWeight: FontWeight.w700, fontSize: 14)),
                  const Icon(Icons.chevron_right, color: AppColors.textMuted),
                ]),
              ),
            ),
            const SizedBox(height: 22),
            ElevatedButton.icon(
              onPressed: _save,
              icon: const Icon(Icons.check),
              label: const Text('Aboneliği Kaydet'),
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
