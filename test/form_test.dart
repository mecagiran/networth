// Ortak dosya | Melike Çağıran & Buse Çaltepe
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:networth/core/app_theme.dart';
import 'package:networth/data/app_store.dart';
import 'package:networth/screens/cards/card_form_screen.dart';
import 'package:networth/screens/expenses/expense_form_screen.dart';

Widget _host(Widget child) => MaterialApp(
      theme: AppTheme.light,
      locale: const Locale('tr', 'TR'),
      supportedLocales: const [Locale('tr', 'TR')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: child,
    );

void main() {
  setUpAll(() {
    initializeDateFormatting('tr_TR', null);
    Intl.defaultLocale = 'tr_TR';
  });

  // Formların tamamı tek ekrana sığsın diye test yüzeyi büyütülür;
  // aksi halde ListView alttaki alanları hiç oluşturmaz.
  setUp(() {
    final view = TestWidgetsFlutterBinding.ensureInitialized().platformDispatcher.views.first;
    view.physicalSize = const Size(1200, 3400);
    view.devicePixelRatio = 1.0;
  });

  tearDown(() {
    final view = TestWidgetsFlutterBinding.ensureInitialized().platformDispatcher.views.first;
    view.resetPhysicalSize();
    view.resetDevicePixelRatio();
  });

  final store = AppStore.instance;

  group('Kart ekleme formu', () {
    testWidgets('boş form kaydedilmez ve hata mesajları çıkar', (tester) async {
      final before = store.cards.length;
      await tester.pumpWidget(_host(const CardFormScreen()));

      await tester.tap(find.text('Kartı Kaydet'));
      await tester.pumpAndSettle();

      expect(find.text('Banka adı gerekli'), findsOneWidget);
      expect(find.text('4 hane girin'), findsOneWidget);
      expect(find.text('Ad soyad gerekli'), findsOneWidget);
      expect(find.text('Limit girin'), findsOneWidget);
      expect(store.cards.length, before);
    });

    testWidgets('borç limitten büyükse uyarır', (tester) async {
      await tester.pumpWidget(_host(const CardFormScreen()));

      await tester.enterText(find.widgetWithText(TextFormField, 'Banka'), 'İş Bankası');
      await tester.enterText(find.widgetWithText(TextFormField, 'Son 4 hane'), '9034');
      await tester.enterText(find.widgetWithText(TextFormField, 'Kart sahibi'), 'Buse Çaltepe');
      await tester.enterText(find.widgetWithText(TextFormField, 'Limit'), '5000');
      await tester.enterText(find.widgetWithText(TextFormField, 'Güncel borç'), '9000');
      await tester.pump();

      await tester.tap(find.text('Kartı Kaydet'));
      await tester.pumpAndSettle();

      expect(find.text('Borç limitten büyük olamaz'), findsOneWidget);
    });

    testWidgets('geçerli form kartı kaydeder ve önizleme yazdıkça güncellenir',
        (tester) async {
      final before = store.cards.length;
      await tester.pumpWidget(_host(const CardFormScreen()));

      await tester.enterText(find.widgetWithText(TextFormField, 'Banka'), 'İş Bankası');
      await tester.pump();
      // Canlı önizleme banka adını anında gösterir.
      expect(find.text('İş Bankası'), findsWidgets);

      await tester.enterText(find.widgetWithText(TextFormField, 'Son 4 hane'), '9034');
      await tester.enterText(find.widgetWithText(TextFormField, 'Kart sahibi'), 'Buse Çaltepe');
      await tester.enterText(find.widgetWithText(TextFormField, 'Limit'), '30000');
      await tester.enterText(find.widgetWithText(TextFormField, 'Güncel borç'), '7500');
      await tester.pump();
      expect(find.text('••••  ••••  ••••  9034'), findsOneWidget);

      await tester.tap(find.text('Kartı Kaydet'));
      await tester.pumpAndSettle();

      expect(store.cards.length, before + 1);
      final added = store.cards.last;
      expect(added.bankName, 'İş Bankası');
      expect(added.last4, '9034');
      expect(added.holder, 'BUSE ÇALTEPE');
      expect(added.limit, 30000);
      expect(added.currentDebt, 7500);
      expect(added.minPayment, 1500); // borcun %20'si
      expect(added.available, 22500);

      store.removeCard(added.id);
    });
  });

  group('Gider ekleme formu', () {
    testWidgets('geçersiz tutar kaydedilmez', (tester) async {
      final before = store.expenses.length;
      await tester.pumpWidget(_host(const ExpenseFormScreen()));

      await tester.enterText(
          find.widgetWithText(TextFormField, 'Mağaza / açıklama'), 'Test');
      await tester.enterText(find.widgetWithText(TextFormField, 'Tutar'), 'abc');
      await tester.tap(find.text('Gideri Kaydet'));
      await tester.pumpAndSettle();

      expect(find.text('Geçerli bir tutar gir'), findsOneWidget);
      expect(store.expenses.length, before);
    });

    testWidgets('Türkçe sayı biçimi doğru çevrilir ve gider eklenir', (tester) async {
      final before = store.expenses.length;
      await tester.pumpWidget(_host(const ExpenseFormScreen()));

      await tester.enterText(
          find.widgetWithText(TextFormField, 'Mağaza / açıklama'), 'Teknosa');
      await tester.enterText(find.widgetWithText(TextFormField, 'Tutar'), '1.249,90');
      await tester.tap(find.text('Gideri Kaydet'));
      await tester.pumpAndSettle();

      expect(store.expenses.length, before + 1);
      expect(store.expenses.last.amount, 1249.90);
      store.removeExpense(store.expenses.last.id);
    });
  });
}
