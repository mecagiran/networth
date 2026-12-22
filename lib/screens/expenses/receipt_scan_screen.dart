// Modül 2 — Abonelik, Fatura ve Hesap | Buse Çaltepe
import 'dart:io';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';

import '../../core/app_theme.dart';
import '../../core/formatters.dart';
import '../../data/app_store.dart';
import '../../data/models/models.dart';
import '../../data/receipt_ocr.dart';
import '../../widgets/common.dart';

/// Fiş tarama akışı: fotoğraf çek → ML Kit metni okusun → bulunan
/// tutar/tarih/mağaza ile gider formunu doldur → kaydet.
class ReceiptScanScreen extends StatefulWidget {
  const ReceiptScanScreen({super.key});

  @override
  State<ReceiptScanScreen> createState() => _ReceiptScanScreenState();
}

enum _Stage { intro, reading, result }

class _ReceiptScanScreenState extends State<ReceiptScanScreen> {
  _Stage _stage = _Stage.intro;
  ReceiptResult? _result;
  String? _error;

  final _merchant = TextEditingController();
  final _amount = TextEditingController();
  DateTime _date = DateTime.now();
  ExpenseCategory _category = ExpenseCategory.market;
  String? _cardId;
  bool _showRaw = false;

  @override
  void dispose() {
    _merchant.dispose();
    _amount.dispose();
    super.dispose();
  }

  Future<void> _runDemo() async {
    setState(() {
      _stage = _Stage.reading;
      _error = null;
    });
    final r = await ReceiptOcr.instance.demo();
    if (!mounted) return;
    _merchant.text = r.merchant ?? '';
    _amount.text =
        r.total == null ? '' : r.total!.toStringAsFixed(2).replaceAll('.', ',');
    _date = r.date ?? DateTime.now();
    _category = ReceiptOcr.guessCategory(r.merchant);
    setState(() {
      _result = r;
      _stage = _Stage.result;
    });
  }

  Future<void> _scan({required bool camera}) async {
    setState(() {
      _stage = _Stage.reading;
      _error = null;
    });
    try {
      final r = await ReceiptOcr.instance.scan(fromCamera: camera);
      if (!mounted) return;
      if (r == null) {
        setState(() => _stage = _Stage.intro);
        return;
      }
      _merchant.text = r.merchant ?? '';
      _amount.text = r.total == null
          ? ''
          : r.total!.toStringAsFixed(2).replaceAll('.', ',');
      _date = r.date ?? DateTime.now();
      _category = ReceiptOcr.guessCategory(r.merchant);
      setState(() {
        _result = r;
        _stage = _Stage.result;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _stage = _Stage.intro;
        _error = 'Metin tanıma bu cihazda kullanılamıyor. Gerçek telefonda '
            'çalışır; burada "Örnek fiş ile dene" ile akışı görebilirsin.';
      });
    }
  }

  void _save() {
    final amount = double.tryParse(
            _amount.text.replaceAll('.', '').replaceAll(',', '.')) ??
        0;
    if (_merchant.text.trim().isEmpty || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Mağaza adı ve tutar gerekli.')),
      );
      return;
    }
    AppStore.instance.addExpense(Expense(
      id: AppStore.instance.newId(),
      merchant: _merchant.text.trim(),
      amount: amount,
      date: _date,
      category: _category,
      cardId: _cardId,
      receiptPath: _result?.imagePath,
      fromReceipt: true,
    ));
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${_merchant.text.trim()} harcaması eklendi.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Fiş Tara')),
      body: switch (_stage) {
        _Stage.intro => _intro(),
        _Stage.reading => _reading(),
        _Stage.result => _resultForm(),
      },
    );
  }

  Widget _intro() => ListView(
        padding: const EdgeInsets.fromLTRB(16, 24, 16, 28),
        children: [
          Center(
            child: Container(
              width: 128,
              height: 128,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.document_scanner_outlined,
                  size: 60, color: AppColors.primary),
            ),
          ),
          const SizedBox(height: 26),
          const Text('Fişini çek, gider kendiliğinden eklensin',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800)),
          const SizedBox(height: 10),
          const Text(
            'Market fişinin fotoğrafını çek; uygulama fişteki yazıyı okuyup '
            'tutarı, tarihi ve mağaza adını kendisi doldursun. Okuma cihazın '
            'içinde yapılır, fiş hiçbir yere gönderilmez.',
            textAlign: TextAlign.center,
            style: TextStyle(
                color: AppColors.textSecondary, fontSize: 13.5, height: 1.5),
          ),
          const SizedBox(height: 28),
          if (!ReceiptOcr.isAvailable) ...[
            AppCard(
              color: AppColors.warning.withValues(alpha: 0.10),
              child: Row(children: [
                const IconBadge(
                    icon: Icons.info_outline,
                    color: AppColors.warning,
                    size: 38),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text(
                    'Fiş okuma telefonun kamerasıyla çalışır; bu ortamda '
                    '(tarayıcı / simülatör) metin tanıma kullanılamıyor. '
                    'Akışı örnek fiş ile görebilirsin.',
                    style: TextStyle(fontSize: 12.5, height: 1.4),
                  ),
                ),
              ]),
            ),
            const SizedBox(height: 16),
          ],
          if (_error != null) ...[
            AppCard(
              color: AppColors.danger.withValues(alpha: 0.08),
              child: Row(children: [
                const IconBadge(
                    icon: Icons.error_outline,
                    color: AppColors.danger,
                    size: 38),
                const SizedBox(width: 12),
                Expanded(
                    child: Text(_error!,
                        style: const TextStyle(
                            fontSize: 12.5, color: AppColors.danger))),
              ]),
            ),
            const SizedBox(height: 16),
          ],
          if (ReceiptOcr.canPickPhoto) ...[
            ElevatedButton.icon(
              onPressed: () => _scan(camera: true),
              icon: const Icon(Icons.photo_camera_outlined),
              label: const Text('Kamera ile Çek'),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: () => _scan(camera: false),
              icon: const Icon(Icons.photo_library_outlined),
              label: const Text('Galeriden Seç'),
            ),
            const SizedBox(height: 10),
          ] else
            ElevatedButton.icon(
              onPressed: _runDemo,
              icon: const Icon(Icons.science_outlined),
              label: const Text('Örnek Fiş ile Dene'),
            ),
          if (ReceiptOcr.canPickPhoto)
            TextButton.icon(
              onPressed: _runDemo,
              icon: const Icon(Icons.science_outlined, size: 18),
              label: const Text('Örnek fiş ile dene'),
            ),
          const SizedBox(height: 18),
          AppCard(
            color: AppColors.surfaceAlt,
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text('Daha iyi sonuç için',
                      style: TextStyle(
                          fontWeight: FontWeight.w700, fontSize: 13.5)),
                  SizedBox(height: 8),
                  Text(
                      '• Fişi düz bir zemine koy ve tamamını kadraja al\n'
                      '• Gölge düşmesin, mümkünse üstten çek\n'
                      '• Buruşuk fişleri elinle düzelt',
                      style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12.5,
                          height: 1.7)),
                ]),
          ),
        ],
      );

  Widget _reading() => Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const SizedBox(
            width: 46,
            height: 46,
            child: CircularProgressIndicator(
                strokeWidth: 3, color: AppColors.primary),
          ),
          const SizedBox(height: 20),
          const Text('Fiş okunuyor...',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          Text(
            // Tarayıcıda dil verisi ilk okumada indiği için biraz bekletiyor.
            kIsWeb
                ? 'Metin tanıma tarayıcıda çalışıyor, ilk okuma biraz sürebilir'
                : 'Metin tanıma cihaz üzerinde çalışıyor',
            textAlign: TextAlign.center,
            style:
                const TextStyle(color: AppColors.textSecondary, fontSize: 12.5),
          ),
        ]),
      );

  Widget _resultForm() {
    final r = _result!;
    final store = AppStore.instance;
    final found = r.total != null;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      children: [
        AppCard(
          color: found
              ? AppColors.primary.withValues(alpha: 0.08)
              : AppColors.warning.withValues(alpha: 0.10),
          child: Row(children: [
            IconBadge(
              icon: found ? Icons.check_circle_outline : Icons.info_outline,
              color: found ? AppColors.primary : AppColors.warning,
              size: 40,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                found
                    ? 'Fiş okundu. Bilgileri kontrol edip kaydedebilirsin.'
                    : 'Tutar okunamadı. Alanları elle doldurabilirsin.',
                style: const TextStyle(fontSize: 13),
              ),
            ),
          ]),
        ),
        const SizedBox(height: 16),
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: r.imageBytes != null
                ? Image.memory(r.imageBytes!,
                    width: 104, height: 140, fit: BoxFit.cover)
                : r.imagePath.isEmpty
                    ? Image.asset('assets/ornek_fis.png',
                        width: 104, height: 140, fit: BoxFit.cover)
                    : Image.file(File(r.imagePath),
                        width: 104, height: 140, fit: BoxFit.cover),
          ),
          const SizedBox(width: 14),
          Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              TextField(
                controller: _merchant,
                decoration: const InputDecoration(
                    labelText: 'Mağaza',
                    prefixIcon: Icon(Icons.store_outlined)),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _amount,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration:
                    const InputDecoration(labelText: 'Tutar', suffixText: '₺'),
              ),
            ]),
          ),
        ]),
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
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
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
                  style:
                      TextStyle(color: AppColors.textSecondary, fontSize: 14)),
              const Spacer(),
              Text(Fmt.date(_date),
                  style: const TextStyle(
                      fontWeight: FontWeight.w700, fontSize: 14)),
              const Icon(Icons.chevron_right, color: AppColors.textMuted),
            ]),
          ),
        ),
        const SizedBox(height: 14),
        DropdownButtonFormField<ExpenseCategory>(
          initialValue: _category,
          decoration: const InputDecoration(
              labelText: 'Kategori', prefixIcon: Icon(Icons.category_outlined)),
          items: ExpenseCategory.values
              .map((c) => DropdownMenuItem(
                    value: c,
                    child: Row(children: [
                      Icon(c.icon, size: 18, color: c.color),
                      const SizedBox(width: 8),
                      Text(c.label),
                    ]),
                  ))
              .toList(),
          onChanged: (v) => setState(() => _category = v ?? _category),
        ),
        const SizedBox(height: 14),
        DropdownButtonFormField<String?>(
          initialValue: _cardId,
          decoration: const InputDecoration(
              labelText: 'Ödeme kartı', prefixIcon: Icon(Icons.credit_card)),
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
        const SizedBox(height: 18),
        // Okunan ham metin: gerçekten OCR çalıştığını gösterir.
        AppCard(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          child: Theme(
            data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
            child: ExpansionTile(
              tilePadding: EdgeInsets.zero,
              initiallyExpanded: _showRaw,
              onExpansionChanged: (v) => setState(() => _showRaw = v),
              title: const Text('Fişten okunan ham metin',
                  style:
                      TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600)),
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceAlt,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    r.rawText.isEmpty ? '(metin bulunamadı)' : r.rawText,
                    style: const TextStyle(
                        fontSize: 11,
                        height: 1.45,
                        color: AppColors.textSecondary),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 18),
        ElevatedButton.icon(
          onPressed: _save,
          icon: const Icon(Icons.check),
          label: const Text('Gideri Kaydet'),
        ),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: () => setState(() => _stage = _Stage.intro),
          icon: const Icon(Icons.refresh),
          label: const Text('Yeniden Tara'),
        ),
      ],
    );
  }
}
