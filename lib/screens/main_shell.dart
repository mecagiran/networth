import 'package:flutter/material.dart';

import '../core/app_theme.dart';
import 'assets/asset_list_screen.dart';
import 'dashboard_screen.dart';
import 'debts/debt_list_screen.dart';
import 'misc/profile_screen.dart';
import 'subs/sub_list_screen.dart';

/// ANA KABUK (SHELL)
/// Alt menudeki 5 sekmeyi barindirir. IndexedStack kullanildigi icin
/// sekme degistirince ekranlar yeniden olusturulmaz, kaydirma konumu
/// ve form durumu korunur.
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  /// Sekmelerde gosterilecek ekranlar.
  /// Not: Bu ekranlar sekme icinde oldugu icin kendi AppBar'larini
  /// "embedded: true" parametresiyle geri tusu olmadan cizer.
  final _pages = const [
    DashboardScreen(),
    AssetListScreen(embedded: true),
    DebtListScreen(embedded: true),
    SubListScreen(embedded: true),
    ProfileScreen(embedded: true),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _index, children: _pages),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        child: BottomNavigationBar(
          currentIndex: _index,
          onTap: (i) => setState(() => _index = i),
          selectedFontSize: 11.5,
          unselectedFontSize: 11.5,
          items: const [
            BottomNavigationBarItem(
                icon: Icon(Icons.dashboard_outlined),
                activeIcon: Icon(Icons.dashboard),
                label: 'Ana Sayfa'),
            BottomNavigationBarItem(
                icon: Icon(Icons.savings_outlined),
                activeIcon: Icon(Icons.savings),
                label: 'Varlıklar'),
            BottomNavigationBarItem(
                icon: Icon(Icons.credit_card_outlined),
                activeIcon: Icon(Icons.credit_card),
                label: 'Borçlar'),
            BottomNavigationBarItem(
                icon: Icon(Icons.autorenew_outlined),
                activeIcon: Icon(Icons.autorenew),
                label: 'Abonelik'),
            BottomNavigationBarItem(
                icon: Icon(Icons.person_outline),
                activeIcon: Icon(Icons.person),
                label: 'Profil'),
          ],
        ),
      ),
    );
  }
}
