// Modül 2 — Abonelik, Fatura ve Hesap | Buse Çaltepe
import 'package:flutter/material.dart';

import '../core/app_router.dart';
import '../core/app_theme.dart';
import 'cards/card_list_screen.dart';
import 'dashboard_screen.dart';
import 'expenses/expense_list_screen.dart';
import 'misc/profile_screen.dart';

/// Alt menü: dört sekme ve ortada fiş tarama butonu.
/// IndexedStack kullanıldığı için sekme değişince ekranlar yeniden
/// oluşturulmaz, kaydırma konumu ve filtre seçimi korunur.
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  final _pages = const [
    DashboardScreen(),
    CardListScreen(embedded: true),
    ExpenseListScreen(embedded: true),
    ProfileScreen(embedded: true),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: IndexedStack(index: _index, children: _pages),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: SizedBox(
        width: 62,
        height: 62,
        child: FloatingActionButton(
          onPressed: () => Navigator.pushNamed(context, AppRoutes.receiptScan),
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.onPrimary,
          elevation: 3,
          shape: const CircleBorder(),
          tooltip: 'Fiş tara',
          child: const Icon(Icons.document_scanner_outlined, size: 27),
        ),
      ),
      bottomNavigationBar: BottomAppBar(
        color: AppColors.surface,
        elevation: 0,
        height: 68,
        padding: EdgeInsets.zero,
        shape: const CircularNotchedRectangle(),
        notchMargin: 8,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _tab(0, Icons.dashboard_outlined, Icons.dashboard, 'Ana Sayfa'),
            _tab(1, Icons.credit_card_outlined, Icons.credit_card, 'Kartlar'),
            const SizedBox(width: 56),
            _tab(2, Icons.receipt_long_outlined, Icons.receipt_long, 'Harcama'),
            _tab(3, Icons.person_outline, Icons.person, 'Profil'),
          ],
        ),
      ),
    );
  }

  Widget _tab(int i, IconData icon, IconData activeIcon, String label) {
    final active = _index == i;
    final color = active ? AppColors.primary : AppColors.textMuted;
    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _index = i),
        borderRadius: BorderRadius.circular(14),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(active ? activeIcon : icon, color: color, size: 23),
          const SizedBox(height: 3),
          Text(label,
              style: TextStyle(
                  color: color,
                  fontSize: 11,
                  fontWeight: active ? FontWeight.w700 : FontWeight.w500)),
        ]),
      ),
    );
  }
}
