// Modül 2 — Abonelik, Fatura ve Hesap | Buse Çaltepe
import 'package:flutter/material.dart';

import '../../core/app_theme.dart';
import '../../data/app_store.dart';
import '../../widgets/common.dart';

/// Anahtar durumları AppStore'da tutuluyor, ekranlar arası geçişte korunuyor.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = AppStore.instance;
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        return Scaffold(
          appBar: AppBar(title: const Text('Ayarlar')),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
            children: [
              const SectionHeader(title: 'Bildirimler'),
              AppCard(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                child: Column(children: [
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    value: store.notificationsEnabled,
                    activeThumbColor: AppColors.primary,
                    onChanged: store.toggleNotifications,
                    title: const Text('Ödeme hatırlatıcıları',
                        style: TextStyle(
                            fontSize: 14.5, fontWeight: FontWeight.w600)),
                    subtitle: const Text(
                        'Fatura ve taksit tarihlerinde bildirim al',
                        style: TextStyle(
                            color: AppColors.textSecondary, fontSize: 12)),
                  ),
                  const Divider(),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    value: store.notificationsEnabled,
                    activeThumbColor: AppColors.primary,
                    onChanged: store.toggleNotifications,
                    title: const Text('Abonelik yenileme uyarısı',
                        style: TextStyle(
                            fontSize: 14.5, fontWeight: FontWeight.w600)),
                    subtitle: const Text('Yenilemeden 3 gün önce haber ver',
                        style: TextStyle(
                            color: AppColors.textSecondary, fontSize: 12)),
                  ),
                ]),
              ),
              const SizedBox(height: 20),
              const SectionHeader(title: 'Güvenlik'),
              AppCard(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                child: Column(children: [
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    value: store.biometricEnabled,
                    activeThumbColor: AppColors.primary,
                    onChanged: store.toggleBiometric,
                    title: const Text('Biyometrik kilit',
                        style: TextStyle(
                            fontSize: 14.5, fontWeight: FontWeight.w600)),
                    subtitle: const Text(
                        'Uygulamayı Face ID / parmak izi ile aç',
                        style: TextStyle(
                            color: AppColors.textSecondary, fontSize: 12)),
                  ),
                  const Divider(),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const IconBadge(
                        icon: Icons.password_outlined,
                        color: AppColors.textSecondary,
                        size: 40),
                    title: const Text('Şifre değiştir',
                        style: TextStyle(
                            fontSize: 14.5, fontWeight: FontWeight.w600)),
                    trailing: const Icon(Icons.chevron_right,
                        color: AppColors.textMuted),
                    onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content:
                              Text('Şifre değiştirme bu sürümde bulunmuyor.')),
                    ),
                  ),
                ]),
              ),
              const SizedBox(height: 20),
              const SectionHeader(title: 'Genel'),
              AppCard(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                child: Column(children: [
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const IconBadge(
                        icon: Icons.currency_lira,
                        color: AppColors.primary,
                        size: 40),
                    title: const Text('Para birimi',
                        style: TextStyle(
                            fontSize: 14.5, fontWeight: FontWeight.w600)),
                    trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                      Text(store.currency,
                          style: const TextStyle(
                              color: AppColors.textSecondary, fontSize: 13)),
                      const Icon(Icons.chevron_right,
                          color: AppColors.textMuted),
                    ]),
                    onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content:
                              Text('Şimdilik yalnızca TRY destekleniyor.')),
                    ),
                  ),
                  const Divider(),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const IconBadge(
                        icon: Icons.light_mode_outlined,
                        color: AppColors.info,
                        size: 40),
                    title: const Text('Tema',
                        style: TextStyle(
                            fontSize: 14.5, fontWeight: FontWeight.w600)),
                    trailing:
                        const Row(mainAxisSize: MainAxisSize.min, children: [
                      Text('Açık',
                          style: TextStyle(
                              color: AppColors.textSecondary, fontSize: 13)),
                      Icon(Icons.chevron_right, color: AppColors.textMuted),
                    ]),
                    onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content: Text('Bu sürümde yalnızca açık tema var.')),
                    ),
                  ),
                  const Divider(),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const IconBadge(
                        icon: Icons.storage_outlined,
                        color: AppColors.warning,
                        size: 40),
                    title: const Text('Veri kaynağı',
                        style: TextStyle(
                            fontSize: 14.5, fontWeight: FontWeight.w600)),
                    subtitle: const Text('Şu an: cihaz belleği (mock veri)',
                        style: TextStyle(
                            color: AppColors.textSecondary, fontSize: 12)),
                  ),
                ]),
              ),
              const SizedBox(height: 20),
              AppCard(
                color: AppColors.surfaceAlt,
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [
                        const IconBadge(
                            icon: Icons.info_outline,
                            color: AppColors.info,
                            size: 40),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Text('NetWorth · Sürüm 1.0',
                              style: TextStyle(
                                  fontWeight: FontWeight.w700, fontSize: 14)),
                        ),
                      ]),
                      const SizedBox(height: 12),
                      const Text(
                        'Ekranlar ve sayfa geçişleri tamamlandı. Veriler örnek '
                        'veridir ve uygulama kapanınca sıfırlanır.',
                        style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 12.5,
                            height: 1.45),
                      ),
                    ]),
              ),
            ],
          ),
        );
      },
    );
  }
}
