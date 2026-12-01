import 'package:flutter/material.dart';

import '../../core/app_router.dart';
import '../../core/app_theme.dart';
import '../../core/formatters.dart';
import '../../data/app_store.dart';
import '../../widgets/common.dart';
import '../bills/bill_list_screen.dart';

/// EKRAN 19 - PROFİL
/// Kullanici bilgileri, finansal ozet ve diger ekranlara giden
/// menu baglantilari. En altta cikis yapma islemi bulunur.
class ProfileScreen extends StatelessWidget {
  final bool embedded;
  const ProfileScreen({super.key, this.embedded = false});

  @override
  Widget build(BuildContext context) {
    final store = AppStore.instance;
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        return Scaffold(
          appBar: AppBar(
            automaticallyImplyLeading: !embedded,
            title: const Text('Profil'),
            actions: [
              IconButton(
                icon: const Icon(Icons.settings_outlined),
                onPressed: () => Navigator.pushNamed(context, AppRoutes.settings),
              ),
              const SizedBox(width: 8),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
            children: [
              // --- Kullanici karti ---
              AppCard(
                padding: const EdgeInsets.all(20),
                child: Column(children: [
                  Container(
                    width: 82,
                    height: 82,
                    decoration: BoxDecoration(
                      gradient: AppColors.heroGradient,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.primary.withValues(alpha: 0.4), width: 2),
                    ),
                    child: Center(
                      child: Text(
                        // Ad ve soyadin bas harfleri (avatar yerine).
                        // Ad ve soyadin bas harfleri; '&' gibi harf olmayan
                        // parcalar atlanir (orn. "Melike & Buse" -> "MB").
                        store.user.fullName
                            .trim()
                            .split(' ')
                            .where((e) =>
                                e.isNotEmpty && RegExp(r'[A-Za-zÇĞİÖŞÜçğıöşü]').hasMatch(e[0]))
                            .map((e) => e[0].toUpperCase())
                            .take(2)
                            .join(),
                        style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                            color: AppColors.primary),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(store.user.fullName,
                      style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 4),
                  Text(store.user.email,
                      style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text('Üyelik: ${store.user.memberSince}',
                        style: const TextStyle(
                            color: AppColors.primary,
                            fontSize: 12,
                            fontWeight: FontWeight.w600)),
                  ),
                ]),
              ),
              const SizedBox(height: 16),

              // --- Finansal ozet ---
              Row(children: [
                Expanded(
                  child: StatTile(
                    label: 'Net Değer',
                    value: Fmt.compact(store.netWorth),
                    icon: Icons.account_balance_wallet_outlined,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: StatTile(
                    label: 'Takip Edilen Kayıt',
                    value:
                        '${store.assets.length + store.debts.length + store.subscriptions.length + store.bills.length}',
                    icon: Icons.folder_outlined,
                    color: AppColors.info,
                    sub: 'varlık, borç, abonelik, fatura',
                  ),
                ),
              ]),
              const SizedBox(height: 24),

              // --- Menu ---
              const SectionHeader(title: 'Modüller'),
              AppCard(
                padding: EdgeInsets.zero,
                child: Column(children: [
                  _MenuItem(
                    icon: Icons.receipt_long_outlined,
                    color: AppColors.purple,
                    title: 'Faturalarım',
                    subtitle: '${store.bills.where((b) => !b.isPaid).length} ödenecek fatura',
                    onTap: () => Navigator.push(context,
                        MaterialPageRoute(builder: (_) => const BillListScreen())),
                  ),
                  const Divider(),
                  _MenuItem(
                    icon: Icons.insert_chart_outlined,
                    color: AppColors.info,
                    title: 'Raporlar',
                    subtitle: 'Net değer trendi ve analizler',
                    onTap: () => Navigator.pushNamed(context, AppRoutes.reports),
                  ),
                  const Divider(),
                  _MenuItem(
                    icon: Icons.calendar_month_outlined,
                    color: AppColors.warning,
                    title: 'Ödeme Takvimi',
                    subtitle: 'Yaklaşan tüm ödemeler',
                    onTap: () => Navigator.pushNamed(context, AppRoutes.calendar),
                  ),
                  const Divider(),
                  _MenuItem(
                    icon: Icons.notifications_outlined,
                    color: AppColors.danger,
                    title: 'Bildirimler',
                    subtitle: '${store.unreadNotificationCount} okunmamış',
                    onTap: () => Navigator.pushNamed(context, AppRoutes.notifications),
                  ),
                ]),
              ),
              const SizedBox(height: 18),
              const SectionHeader(title: 'Hesap'),
              AppCard(
                padding: EdgeInsets.zero,
                child: Column(children: [
                  _MenuItem(
                    icon: Icons.settings_outlined,
                    color: AppColors.textSecondary,
                    title: 'Ayarlar',
                    subtitle: 'Bildirim, güvenlik, para birimi',
                    onTap: () => Navigator.pushNamed(context, AppRoutes.settings),
                  ),
                  const Divider(),
                  _MenuItem(
                    icon: Icons.help_outline,
                    color: AppColors.textSecondary,
                    title: 'Yardım ve Destek',
                    subtitle: 'Sık sorulan sorular',
                    onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Destek ekranı yapım aşamasında.')),
                    ),
                  ),
                  const Divider(),
                  _MenuItem(
                    icon: Icons.logout,
                    color: AppColors.danger,
                    title: 'Çıkış Yap',
                    subtitle: 'Hesabından güvenli çıkış',
                    onTap: () async {
                      final ok = await showDialog<bool>(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          backgroundColor: AppColors.surface,
                          title: const Text('Çıkış yap'),
                          content: const Text('Hesabından çıkmak istediğine emin misin?'),
                          actions: [
                            TextButton(
                                onPressed: () => Navigator.pop(ctx, false),
                                child: const Text('Vazgeç')),
                            TextButton(
                              onPressed: () => Navigator.pop(ctx, true),
                              child: const Text('Çıkış yap',
                                  style: TextStyle(color: AppColors.danger)),
                            ),
                          ],
                        ),
                      );
                      if (ok == true && context.mounted) {
                        store.logout();
                        Navigator.pushNamedAndRemoveUntil(
                            context, AppRoutes.login, (r) => false);
                      }
                    },
                  ),
                ]),
              ),
              const SizedBox(height: 20),
              Center(
                child: Text('NetWorth v0.2.0 · Ara Rapor 2 sürümü',
                    style: const TextStyle(color: AppColors.textMuted, fontSize: 11.5)),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Profil menusundeki tek satir.
class _MenuItem extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  const _MenuItem({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        child: Row(children: [
          IconBadge(icon: icon, color: color, size: 42),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14.5)),
              const SizedBox(height: 2),
              Text(subtitle,
                  style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
            ]),
          ),
          const Icon(Icons.chevron_right, color: AppColors.textMuted),
        ]),
      ),
    );
  }
}
