import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moneymate/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('Alur Login Demo -> Dashboard -> Navigasi 4 Tab -> Tambah Pemasukan', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MoneyMateApp());
    await tester.pumpAndSettle();

    // Halaman awal menampilkan LoginScreen dengan tombol Mode Demo
    expect(find.text('MoneyMate'), findsOneWidget);
    expect(find.text('Coba Mode Demo (Data Sampel)'), findsOneWidget);

    // Masuk via Mode Demo
    await tester.tap(find.text('Coba Mode Demo (Data Sampel)'));
    await tester.pumpAndSettle();

    // Verifikasi Dashboard tampil
    expect(find.text('Total Saldo Saat Ini'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Transaksi Terbaru'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Transaksi Terbaru'), findsOneWidget);

    // Verifikasi BottomNavigation 4 tab (f_02_navigasi)
    await tester.tap(find.text('Riwayat'));
    await tester.pumpAndSettle();
    expect(find.text('Riwayat Transaksi'), findsOneWidget);

    await tester.tap(find.text('Laporan'));
    await tester.pumpAndSettle();
    expect(find.text('Ringkasan Laporan'), findsOneWidget);

    await tester.tap(find.text('Profil'));
    await tester.pumpAndSettle();
    expect(find.text('Tong Sampah (Soft Delete)'), findsOneWidget);

    // Kembali ke Beranda dan catat transaksi baru
    await tester.tap(find.text('Beranda'));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(FloatingActionButton, 'Catat'));
    await tester.pumpAndSettle();
    expect(find.text('Catat Transaksi Baru'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Nominal (Rp)'),
      '50000',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Judul Transaksi'),
      'Beli Kopi Kampus',
    );

    await tester.ensureVisible(find.text('Simpan Transaksi'));
    await tester.tap(find.text('Simpan Transaksi'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Beli Kopi Kampus'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Beli Kopi Kampus'), findsWidgets);
  });
}
