import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moneymate/core/utils/formatters.dart';
import 'package:moneymate/core/utils/rupiah_input_formatter.dart';
import 'package:moneymate/main.dart';
import 'package:moneymate/providers/money_provider.dart';
import 'package:moneymate/widgets/charts/cashflow_bar_chart.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('Input rupiah mempertahankan posisi kursor dan nilai nominal', () {
    const formatter = RupiahInputFormatter();
    final edit = formatter.formatEditUpdate(
      const TextEditingValue(text: '120.000'),
      const TextEditingValue(
        text: '1230.000',
        selection: TextSelection.collapsed(offset: 3),
      ),
    );
    expect(edit.text, '1.230.000');
    expect(edit.selection.baseOffset, 4);
    expect(RupiahInputFormatter.parse(edit.text), 1230000);
    expect(RupiahInputFormatter.parse(''), isNull);
  });

  testWidgets('Grafik menampilkan angka sesuai hari yang dipilih', (
    tester,
  ) async {
    final points = List.generate(
      7,
      (i) => DailyCashflowPoint(
        day: DateTime(2026, 6, 1 + i),
        income: 10000.0 * i,
        expense: 5000.0 * i,
      ),
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: CashflowBarChart(points: points)),
      ),
    );
    expect(
      find.text(DateFormatter.formatDayMonth(points.last.day)),
      findsOneWidget,
    );
    await tester.tap(find.text('Rab'));
    await tester.pumpAndSettle();
    expect(find.text('3 Jun'), findsOneWidget);
    expect(find.text('Rp 20.000'), findsOneWidget);
    expect(find.text('Rp 10.000'), findsOneWidget);
  });

  testWidgets('Mode gelap, saldo tersembunyi, dan anggaran di layar kecil', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 640);
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    await tester.pumpWidget(const MoneyMateApp());
    await tester.pumpAndSettle();
    final demo = find.text('Coba Mode Demo (Data Sampel)');
    await tester.ensureVisible(demo);
    await tester.tap(demo);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Sembunyikan saldo'));
    await tester.pumpAndSettle();
    expect(find.text('Rp •••••••'), findsOneWidget);
    await tester.tap(find.text('Anggaran'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), '2250000');
    await tester.pump();
    expect(find.text('2.250.000'), findsOneWidget);
    tester.view.viewInsets = const FakeViewPadding(bottom: 260);
    await tester.pumpAndSettle();
    final save = find.text('Simpan Anggaran');
    await tester.ensureVisible(save);
    await tester.tap(save);
    await tester.pumpAndSettle();
    tester.view.resetViewInsets();
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Rp 2.250.000 terpakai', findRichText: true),
      findsOneWidget,
    );
  });

  testWidgets('Navigasi samping dan filter riwayat pada layar lebar', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1280, 850);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MoneyMateApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Coba Mode Demo (Data Sampel)'));
    await tester.pumpAndSettle();
    expect(find.byType(CashflowBarChart), findsOneWidget);
    await tester.tap(find.text('Lihat Semua'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pemasukan'));
    await tester.pumpAndSettle();
    expect(find.text('Projek Freelance UI Mobile'), findsOneWidget);
    expect(find.text('Makan Siang Kantin & Es Teh'), findsNothing);
    await tester.tap(find.text('Beranda'));
    await tester.pumpAndSettle();
    expect(find.text('Total Saldo Saat Ini'), findsOneWidget);
  });
}
