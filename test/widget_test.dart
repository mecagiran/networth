// NetWorth - temel widget testi.
// Acilis ekraninin dogru cizildigini ve 2 saniye sonra Giris
// ekranina gectigini dogrular.
import 'package:flutter_test/flutter_test.dart';
import 'package:networth/main.dart';

void main() {
  testWidgets('Açılış ekranından giriş ekranına geçiş', (WidgetTester tester) async {
    await tester.pumpWidget(const NetWorthApp());
    await tester.pump();

    // 1) Splash ekraninda uygulama adi ve slogan gorunur.
    expect(find.text('NetWorth'), findsOneWidget);
    expect(find.text('Tüm paran tek ekranda'), findsOneWidget);

    // 2) 2 saniyelik zamanlayici dolunca Giris ekrani acilir.
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(find.text('Giriş Yap'), findsOneWidget);
    expect(find.text('Tekrar hoş geldin'), findsOneWidget);
  });
}
