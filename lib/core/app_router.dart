import 'package:flutter/material.dart';

import '../screens/assets/asset_form_screen.dart';
import '../screens/assets/asset_list_screen.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/register_screen.dart';
import '../screens/auth/splash_screen.dart';
import '../screens/bills/bill_list_screen.dart';
import '../screens/debts/debt_form_screen.dart';
import '../screens/debts/debt_list_screen.dart';
import '../screens/main_shell.dart';
import '../screens/misc/calendar_screen.dart';
import '../screens/misc/notifications_screen.dart';
import '../screens/misc/profile_screen.dart';
import '../screens/misc/reports_screen.dart';
import '../screens/misc/settings_screen.dart';
import '../screens/subs/sub_form_screen.dart';
import '../screens/subs/sub_list_screen.dart';

/// ---------------------------------------------------------------
/// ROTA TABLOSU
/// Ekranlar arasi gecis isimli rotalar (named routes) ile yapilir.
/// Boylece Navigator.pushNamed(context, AppRoutes.assets) demek yeterli,
/// ekran siniflarini her yerde import etmek gerekmez.
/// Parametre tasiyan ekranlara (detay ekranlari) MaterialPageRoute ile
/// dogrudan gidiyoruz; cunku arguman gecirmek daha okunur oluyor.
/// ---------------------------------------------------------------
class AppRoutes {
  static const splash = '/';
  static const login = '/login';
  static const register = '/register';
  static const shell = '/shell';
  static const assets = '/assets';
  static const assetForm = '/assets/new';
  static const debts = '/debts';
  static const debtForm = '/debts/new';
  static const subs = '/subscriptions';
  static const subForm = '/subscriptions/new';
  static const bills = '/bills';
  static const reports = '/reports';
  static const calendar = '/calendar';
  static const notifications = '/notifications';
  static const profile = '/profile';
  static const settings = '/settings';

  static Map<String, WidgetBuilder> get table => {
        splash: (_) => const SplashScreen(),
        login: (_) => const LoginScreen(),
        register: (_) => const RegisterScreen(),
        shell: (_) => const MainShell(),
        assets: (_) => const AssetListScreen(),
        assetForm: (_) => const AssetFormScreen(),
        debts: (_) => const DebtListScreen(),
        debtForm: (_) => const DebtFormScreen(),
        subs: (_) => const SubListScreen(),
        subForm: (_) => const SubFormScreen(),
        bills: (_) => const BillListScreen(),
        reports: (_) => const ReportsScreen(),
        calendar: (_) => const CalendarScreen(),
        notifications: (_) => const NotificationsScreen(),
        profile: (_) => const ProfileScreen(),
        settings: (_) => const SettingsScreen(),
      };
}
