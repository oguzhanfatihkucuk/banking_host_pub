import 'package:banking_host_pub/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  /// Opens the tab [id], then checks that each input shows its status code.
  Future<void> expectCodes(
    WidgetTester tester,
    String id,
    Map<String, int> cases,
  ) async {
    await tester.pumpWidget(const BankingHostApp());
    final tab = find.byKey(Key('${id}Tab'));
    await tester.ensureVisible(tab);
    await tester.tap(tab);
    await tester.pumpAndSettle();

    for (final entry in cases.entries) {
      await tester.enterText(find.byKey(Key('${id}Field')), entry.key);
      await tester.tap(find.byKey(Key('${id}Button')));
      await tester.pump();
      expect(
        find.text('Status: ${entry.value}'),
        findsOneWidget,
        reason: '$id: ${entry.key}',
      );
    }
  }

  testWidgets(
    'IBAN',
    (t) => expectCodes(t, 'iban', {
      'TR33 0006 1005 1978 6457 8413 26': 1,
      'TR33 0006 1005 1978 6457 8413 27': 2,
      'TR33 0006 1005': 3,
      'DE89 3704 0044 0532 0130 00': 6,
    }),
  );

  testWidgets(
    'TCKN',
    (t) => expectCodes(t, 'tckn', {
      '10000000146': 1,
      '10000000147': 2,
      '1000000': 3,
      '1000000014A': 5,
    }),
  );

  testWidgets(
    'VKN',
    (t) =>
        expectCodes(t, 'vkn', {'3973535717': 1, '3973535711': 2, '397353': 3}),
  );

  testWidgets(
    'YKN',
    (t) => expectCodes(t, 'ykn', {
      '99999999990': 1,
      '99999999991': 2,
      '10000000146': 6,
    }),
  );

  testWidgets(
    'Card number',
    (t) => expectCodes(t, 'card', {
      '4111 1111 1111 1111': 1,
      '4111 1111 1111 1112': 2,
      '4111 1111': 3,
    }),
  );

  testWidgets(
    'Card expiry',
    (t) => expectCodes(t, 'expiry', {'12/45': 1, '13/30': 2, '01/20': 6}),
  );

  testWidgets(
    'Phone',
    (t) => expectCodes(t, 'phone', {
      '0532 123 45 67': 1,
      '0532 123': 3,
      '0212 123 45 67': 6,
    }),
  );

  testWidgets(
    'Age',
    (t) => expectCodes(t, 'age', {
      '15.06.1990': 1,
      '31.02.1990': 2,
      '01.01.2020': 6,
    }),
  );

  testWidgets('Age limit and comparison are chosen by the host', (t) async {
    final fourteen = '01.01.${DateTime.now().year - 15}'; // 14 or 15
    await expectCodes(t, 'age', {fourteen: 6}); // under 18
    expect(find.textContaining('Uygun değil (18 ve üzeri)'), findsOneWidget);

    // Lower the limit to 12: the result on screen is recomputed.
    await t.enterText(find.byKey(const Key('ageLimitField')), '12');
    await t.pump();
    expect(find.text('Status: 1'), findsOneWidget);

    // "Under 12": the same person is now too old.
    await t.tap(find.byKey(const Key('ageUnder')));
    await t.pump();
    expect(find.text('Status: 6'), findsOneWidget);
    expect(find.textContaining('12 yaşından küçük'), findsWidgets);

    await t.enterText(find.byKey(const Key('ageLimitField')), '22');
    await t.pump();
    expect(find.text('Status: 1'), findsOneWidget);
  });

  testWidgets(
    'Postal code',
    (t) => expectCodes(t, 'postal', {
      '34000': 1,
      '00100': 2,
      '3400': 3,
      '34A00': 5,
    }),
  );

  testWidgets(
    'ID card serial',
    (t) => expectCodes(t, 'idSerial', {
      'A12B34567': 1,
      '112B34567': 2,
      'A12B3456': 3,
    }),
  );

  testWidgets(
    'Passport',
    (t) => expectCodes(t, 'passport', {'U12345678': 1, 'U123456789': 4}),
  );

  testWidgets(
    'MERSIS',
    (t) => expectCodes(t, 'mersis', {'0397353571700015': 1, '0397': 3}),
  );

  testWidgets(
    'KEP',
    (t) => expectCodes(t, 'kep', {
      'ornek@hs01.kep.tr': 1,
      'ornek.kep.tr': 2,
      'ornek@gmail.com': 6,
    }),
  );

  testWidgets(
    'e-Invoice number',
    (t) => expectCodes(t, 'invoice', {
      'ABC2026000000001': 1,
      'ABC2026000000000': 2,
    }),
  );

  testWidgets(
    'ETTN',
    (t) => expectCodes(t, 'ettn', {
      'F47AC10B-58CC-4372-A567-0E02B2C3D479': 1,
      'F47AC10B-58CC': 3,
    }),
  );

  testWidgets('Phone shows area code province', (tester) async {
    await expectCodes(tester, 'phone', {'0212 123 45 67': 6});
    expect(find.textContaining('İstanbul (Avrupa)'), findsOneWidget);
  });

  testWidgets('Address page lists districts of a province', (tester) async {
    await tester.pumpWidget(const BankingHostApp());
    final tab = find.byKey(const Key('addressTab'));
    await tester.ensureVisible(tab);
    await tester.tap(tab);
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('addressProvince')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('01 Adana').last);
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('addressDistrict-1')));
    await tester.pumpAndSettle();
    expect(find.text('Aladağ'), findsWidgets);
    expect(find.text('Çukurova'), findsWidgets);
  });
}
