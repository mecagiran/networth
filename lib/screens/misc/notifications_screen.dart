import 'package:flutter/material.dart';

import '../../core/app_theme.dart';
import '../../core/formatters.dart';
import '../../data/app_store.dart';
import '../../widgets/common.dart';

/// EKRAN 18 - BİLDİRİMLER
/// Fatura gecikmesi, abonelik yenilemesi ve portfoy hareketleri
/// gibi uyarilari listeler. Okunmamis bildirimler sol tarafta
/// renkli noktayla isaretlenir.
class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = AppStore.instance;
    final items = store.notifications;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Bildirimler'),
        actions: [
          TextButton(
            onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Tüm bildirimler okundu olarak işaretlendi.')),
            ),
            child: const Text('Tümünü oku', style: TextStyle(fontSize: 13)),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: items.isEmpty
          ? const EmptyState(
              icon: Icons.notifications_off_outlined,
              title: 'Bildirim yok',
              message: 'Yeni bir hareket olduğunda burada göreceksin.')
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
              children: [
                AppCard(
                  color: AppColors.surfaceAlt,
                  child: Row(children: [
                    IconBadge(
                        icon: Icons.mark_email_unread_outlined,
                        color: AppColors.info,
                        size: 40),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        '${store.unreadNotificationCount} okunmamış bildirimin var.',
                        style: const TextStyle(fontSize: 13.5),
                      ),
                    ),
                  ]),
                ),
                const SizedBox(height: 18),
                ...items.map((n) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: AppCard(
                        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          IconBadge(icon: n.icon, color: n.color, size: 44),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(children: [
                                    Expanded(
                                      child: Text(n.title,
                                          style: TextStyle(
                                            fontWeight:
                                                n.unread ? FontWeight.w700 : FontWeight.w600,
                                            fontSize: 14.5,
                                          )),
                                    ),
                                    if (n.unread)
                                      Container(
                                        width: 8,
                                        height: 8,
                                        decoration: const BoxDecoration(
                                            color: AppColors.primary, shape: BoxShape.circle),
                                      ),
                                  ]),
                                  const SizedBox(height: 4),
                                  Text(n.body,
                                      style: const TextStyle(
                                          color: AppColors.textSecondary,
                                          fontSize: 12.5,
                                          height: 1.35)),
                                  const SizedBox(height: 6),
                                  Text(_ago(n.date),
                                      style: const TextStyle(
                                          color: AppColors.textMuted, fontSize: 11)),
                                ]),
                          ),
                        ]),
                      ),
                    )),
              ],
            ),
    );
  }

  /// "3 saat önce" / "2 gün önce" seklinde gecen sureyi yazar.
  String _ago(DateTime d) {
    final diff = DateTime.now().difference(d);
    if (diff.inMinutes < 60) return '${diff.inMinutes} dakika önce';
    if (diff.inHours < 24) return '${diff.inHours} saat önce';
    if (diff.inDays < 7) return '${diff.inDays} gün önce';
    return Fmt.date(d);
  }
}
