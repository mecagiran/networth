// Modül 2 — Abonelik, Fatura ve Hesap | Buse Çaltepe
import 'package:flutter/material.dart';

import '../../core/app_router.dart';
import '../../core/app_theme.dart';
import '../../data/app_store.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _pass2Ctrl = TextEditingController();
  bool _accepted = false;
  bool _loading = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passCtrl.dispose();
    _pass2Ctrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (!_accepted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Kullanım koşullarını onaylamalısın.')),
      );
      return;
    }
    setState(() => _loading = true);
    await Future.delayed(const Duration(milliseconds: 700));
    AppStore.instance.login();
    if (!mounted) return;
    Navigator.pushNamedAndRemoveUntil(context, AppRoutes.shell, (r) => false);
  }

  /// Şifre gücü: uzunluk + büyük harf + rakam.
  double get _strength {
    final p = _passCtrl.text;
    double s = 0;
    if (p.length >= 6) s += 0.34;
    if (p.contains(RegExp(r'[A-ZĞÜŞİÖÇ]'))) s += 0.33;
    if (p.contains(RegExp(r'[0-9]'))) s += 0.33;
    return s.clamp(0, 1);
  }

  @override
  Widget build(BuildContext context) {
    final strength = _strength;
    final strengthColor = strength < 0.4
        ? AppColors.danger
        : strength < 0.75
            ? AppColors.warning
            : AppColors.primary;
    return Scaffold(
      appBar: AppBar(title: const Text('Hesap Oluştur')),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Form(
                key: _formKey,
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text('Birkaç adımda başla',
                          style: TextStyle(
                              fontSize: 22, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 6),
                      const Text(
                          'Varlıklarını, borçlarını ve aboneliklerini tek yerden takip et.',
                          style: TextStyle(
                              color: AppColors.textSecondary, fontSize: 14)),
                      const SizedBox(height: 26),
                      TextFormField(
                        controller: _nameCtrl,
                        textCapitalization: TextCapitalization.words,
                        decoration: const InputDecoration(
                          labelText: 'Ad Soyad',
                          prefixIcon: Icon(Icons.person_outline),
                        ),
                        validator: (v) => (v == null || v.trim().length < 3)
                            ? 'Ad soyad en az 3 karakter'
                            : null,
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _emailCtrl,
                        keyboardType: TextInputType.emailAddress,
                        decoration: const InputDecoration(
                          labelText: 'E-posta',
                          prefixIcon: Icon(Icons.mail_outline),
                        ),
                        validator: (v) {
                          if (v == null || v.trim().isEmpty) {
                            return 'E-posta gerekli';
                          }
                          if (!v.contains('@') || !v.contains('.')) {
                            return 'Geçerli bir e-posta gir';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _passCtrl,
                        obscureText: true,
                        onChanged: (_) => setState(() {}),
                        decoration: const InputDecoration(
                          labelText: 'Şifre',
                          prefixIcon: Icon(Icons.lock_outline),
                        ),
                        validator: (v) => (v == null || v.length < 6)
                            ? 'Şifre en az 6 karakter olmalı'
                            : null,
                      ),
                      const SizedBox(height: 8),
                      Row(children: [
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(99),
                            child: LinearProgressIndicator(
                              value: strength,
                              minHeight: 6,
                              backgroundColor: AppColors.surfaceAlt,
                              valueColor: AlwaysStoppedAnimation(strengthColor),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          strength < 0.4
                              ? 'Zayıf'
                              : (strength < 0.75 ? 'Orta' : 'Güçlü'),
                          style: TextStyle(
                              color: strengthColor,
                              fontSize: 12,
                              fontWeight: FontWeight.w600),
                        ),
                      ]),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _pass2Ctrl,
                        obscureText: true,
                        decoration: const InputDecoration(
                          labelText: 'Şifre tekrarı',
                          prefixIcon: Icon(Icons.lock_reset_outlined),
                        ),
                        validator: (v) =>
                            v != _passCtrl.text ? 'Şifreler eşleşmiyor' : null,
                      ),
                      const SizedBox(height: 8),
                      Row(children: [
                        Checkbox(
                          value: _accepted,
                          activeColor: AppColors.primary,
                          onChanged: (v) =>
                              setState(() => _accepted = v ?? false),
                        ),
                        const Expanded(
                          child: Text(
                              'Kullanım koşullarını ve gizlilik politikasını okudum, onaylıyorum.',
                              style: TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: 12.5)),
                        ),
                      ]),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: _loading ? null : _submit,
                        child: _loading
                            ? const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                    strokeWidth: 2.5,
                                    color: AppColors.onPrimary))
                            : const Text('Hesap Oluştur'),
                      ),
                      const SizedBox(height: 12),
                      Center(
                        child: TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('Zaten hesabım var, giriş yap'),
                        ),
                      ),
                    ]),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
