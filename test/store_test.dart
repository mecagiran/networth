// Ortak dosya | Melike Çağıran & Buse Çaltepe
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:networth/data/app_store.dart';
import 'package:networth/data/models/models.dart';

CreditCard _card(String id, {double limit = 10000, double debt = 4000, double min = 600}) =>
    CreditCard(
      id: id,
      bankName: 'Test Bank',
      nickname: 'Test',
      last4: '0000',
      holder: 'TEST KULLANICI',
      brand: CardBrand.visa,
      limit: limit,
      currentDebt: debt,
      minPayment: min,
      statementDate: DateTime(2026, 12, 5),
      dueDate: DateTime(2026, 12, 15),
      gradient: const [Colors.black, Colors.blue],
    );

void main() {
  final store = AppStore.instance;

  group('Kart ödemesi', () {
    test('asgari ödeme borcu azaltır, kullanılabilir limiti artırır', () {
      final c = _card('t1');
      store.addCard(c);
      final before = store.cardById('t1')!;
      expect(before.available, 6000);

      store.payCard('t1', before.minPayment);

      final after = store.cardById('t1')!;
      expect(after.currentDebt, 3400);
      expect(after.available, 6600);
      expect(after.utilization, closeTo(0.34, 0.001));
      store.removeCard('t1');
    });

    test('tamamını ödeyince borç sıfırlanır ve asgari ödeme kalmaz', () {
      store.addCard(_card('t2'));
      store.payCard('t2', store.cardById('t2')!.currentDebt);

      final after = store.cardById('t2')!;
      expect(after.currentDebt, 0);
      expect(after.minPayment, 0);
      expect(after.available, after.limit);
      expect(after.utilization, 0);
      store.removeCard('t2');
    });

    test('borçtan fazla ödeme borcu eksiye düşürmez', () {
      store.addCard(_card('t3', debt: 1000));
      store.payCard('t3', 99999);
      expect(store.cardById('t3')!.currentDebt, 0);
      store.removeCard('t3');
    });

    test('olmayan kart ödemesi hata vermez', () {
      expect(() => store.payCard('yok-boyle-bir-kart', 100), returnsNormally);
    });
  });

  group('Harcama', () {
    test('karta yapılan harcama kartın borcunu artırır', () {
      store.addCard(_card('t4', debt: 1000));
      final before = store.cardById('t4')!.currentDebt;

      store.addExpense(Expense(
        id: 'x1',
        merchant: 'Migros',
        amount: 250,
        date: DateTime.now(),
        category: ExpenseCategory.market,
        cardId: 't4',
      ));

      expect(store.cardById('t4')!.currentDebt, before + 250);
      store.removeExpense('x1');
      store.removeCard('t4');
    });

    test('nakit harcama hiçbir kartı etkilemez', () {
      final before = store.totalCardDebt;
      store.addExpense(Expense(
        id: 'x2',
        merchant: 'Pazar',
        amount: 300,
        date: DateTime.now(),
        category: ExpenseCategory.market,
      ));
      expect(store.totalCardDebt, before);
      store.removeExpense('x2');
    });

    test('harcama bu ayın toplamına ve bütçe oranına yansır', () {
      final before = store.expensesThisMonth;
      store.addExpense(Expense(
        id: 'x3',
        merchant: 'Test',
        amount: 1000,
        date: DateTime.now(),
        category: ExpenseCategory.diger,
      ));
      expect(store.expensesThisMonth, before + 1000);
      expect(store.budgetUsage, closeTo((before + 1000) / store.monthlyBudget, 0.0001));
      store.removeExpense('x3');
      expect(store.expensesThisMonth, before);
    });

    test('geçen ayın harcaması bu ayın toplamına girmez', () {
      final before = store.expensesThisMonth;
      store.addExpense(Expense(
        id: 'x4',
        merchant: 'Eski',
        amount: 5000,
        date: DateTime.now().subtract(const Duration(days: 60)),
        category: ExpenseCategory.diger,
      ));
      expect(store.expensesThisMonth, before);
      store.removeExpense('x4');
    });

    test('kategori dağılımı büyükten küçüğe sıralanır', () {
      final values = store.expensesByCategory.values.toList();
      for (var i = 1; i < values.length; i++) {
        expect(values[i - 1] >= values[i], isTrue);
      }
    });
  });

  group('Net değer', () {
    test('kart borcu da toplam borca dahildir', () {
      expect(store.totalLiabilities, store.totalDebts + store.totalCardDebt);
      expect(store.netWorth, store.totalAssets - store.totalLiabilities);
    });

    test('kart eklenince net değer o kadar düşer', () {
      final before = store.netWorth;
      store.addCard(_card('t5', debt: 2000));
      expect(store.netWorth, before - 2000);
      store.removeCard('t5');
      expect(store.netWorth, before);
    });
  });

  group('Kart silme', () {
    test('kart silinince o karta ait harcamalar da silinir', () {
      store.addCard(_card('t6'));
      store.addExpense(Expense(
        id: 'x5',
        merchant: 'Test',
        amount: 100,
        date: DateTime.now(),
        category: ExpenseCategory.diger,
        cardId: 't6',
      ));
      expect(store.expensesOfCard('t6').length, 1);

      store.removeCard('t6');

      expect(store.cardById('t6'), isNull);
      expect(store.expenses.where((e) => e.id == 'x5'), isEmpty);
    });
  });

  group('Bütçe', () {
    test('bütçe değişince kullanım oranı yeniden hesaplanır', () {
      final original = store.monthlyBudget;
      store.setBudget(50000);
      expect(store.budgetUsage, closeTo(store.expensesThisMonth / 50000, 0.0001));
      store.setBudget(original);
    });
  });

  group('Taksit ödemesi', () {
    test('taksit ödenince sayaç ilerler ve sonraki tarih bir ay ötelenir', () {
      final d = store.debts.first;
      final beforeCount = d.paidInstallments;
      final beforePaid = d.paidAmount;
      final beforeDue = d.nextDueDate;

      store.payInstallment(d.id);

      final after = store.debts.firstWhere((x) => x.id == d.id);
      expect(after.paidInstallments, beforeCount + 1);
      expect(after.paidAmount, beforePaid + d.monthlyPayment);
      expect(after.nextDueDate.month, DateTime(beforeDue.year, beforeDue.month + 1).month);
    });
  });
}
