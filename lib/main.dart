import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';

import 'core/app_router.dart';
import 'core/app_theme.dart';

/// ---------------------------------------------------------------
/// NetWorth - Kisisel Varlik ve Butce Yonetim Uygulamasi
/// Bilgisayar Muhendisligi - Mobil Programlama Donem Projesi
///
/// Uygulamanin giris noktasi. Burada yapilan 3 is var:
///  1) Turkce tarih/para bicimlendirmesini hazirlamak,
///  2) Koyu temayi uygulamak,
///  3) Acilis ekranini ve rota tablosunu tanimlamak.
/// ---------------------------------------------------------------
void main() {
  // intl paketinin Turkce tarih verilerini yukler (1 Ocak, Pazartesi...).
  initializeDateFormatting('tr_TR', null);
  Intl.defaultLocale = 'tr_TR';
  runApp(const NetWorthApp());
}

class NetWorthApp extends StatelessWidget {
  const NetWorthApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'NetWorth',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      themeMode: ThemeMode.dark,
      // Uygulama dili Turkce; takvim ve diyaloglar da Turkce gelir.
      locale: const Locale('tr', 'TR'),
      supportedLocales: const [Locale('tr', 'TR'), Locale('en', 'US')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      initialRoute: AppRoutes.splash,
      routes: AppRoutes.table,
    );
  }
}
