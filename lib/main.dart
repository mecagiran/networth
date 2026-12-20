// Modül 2 — Abonelik, Fatura ve Hesap | Buse Çaltepe
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';

import 'core/app_router.dart';
import 'core/app_theme.dart';
import 'data/receipt_ocr.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // intl'in Türkçe tarih verilerini yükler (Ocak, Pazartesi...)
  initializeDateFormatting('tr_TR', null);
  Intl.defaultLocale = 'tr_TR';
  // Metin tanımanın bu cihazda kullanılabilir olup olmadığını belirler.
  await ReceiptOcr.init();
  runApp(const NetWorthApp());
}

class NetWorthApp extends StatelessWidget {
  const NetWorthApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'NetWorth',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      themeMode: ThemeMode.light,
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
