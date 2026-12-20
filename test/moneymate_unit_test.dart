import 'package:flutter_test/flutter_test.dart';
import 'package:moneymate/core/utils/formatters.dart';
import 'package:moneymate/models/category_model.dart';
import 'package:moneymate/providers/money_provider.dart';
import 'package:moneymate/repositories/auth_repository.dart';
import 'package:moneymate/repositories/budget_repository.dart';
import 'package:moneymate/repositories/transaction_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Formatters', () {
    test('CurrencyFormatter memformat IDR dengan pemisah ribuan titik', () {
      expect(CurrencyFormatter.formatIdr(1500000), 'Rp 1.500.000');
      expect(
        CurrencyFormatter.formatIdr(25000, withSign: true, isIncome: true),
        '+ Rp 25.000',
      );
      expect(
        CurrencyFormatter.formatIdr(25000, withSign: true, isIncome: false),
        '- Rp 25.000',
      );
    });
  });

  group('Autentikasi Lokal (f_11_authentication)', () {
    test('Register, Login, dan Logout bekerja dengan persisten', () async {
      final repo = LocalAuthRepository();
      final registered = await repo.register(
        name: 'Faturrahman Naufal',
        email: 'fatur@kampus.ac.id',
        password: 'password123',
        university: 'Informatika A1',
      );

      expect(registered.name, 'Faturrahman Naufal');
      expect((await repo.getCurrentUser())?.email, 'fatur@kampus.ac.id');

      await repo.logout();
      expect(await repo.getCurrentUser(), isNull);

      final loggedIn = await repo.login(
        email: 'fatur@kampus.ac.id',
        password: 'password123',
      );
      expect(loggedIn.id, registered.id);
    });
  });

  group('MoneyProvider CRUD, Budget, Soft Delete & Persistensi', () {
    test('Tambah pemasukan & pengeluaran memperbarui saldo, kategori, dan persisten', () async {
      final authRepo = LocalAuthRepository();
      final user = await authRepo.register(
        name: 'Amin Aziza',
        email: 'amin@kampus.ac.id',
        password: 'secret123',
      );

      final txRepo = LocalTransactionRepository();
      final budgetRepo = LocalBudgetRepository();

      final provider = MoneyProvider(
        localTransactionRepo: txRepo,
        localBudgetRepo: budgetRepo,
      );
      await provider.bindUser(user);

      // Tambah pemasukan
      await provider.addTransaction(
        title: 'Uang Bulanan',
        amount: 1000000,
        type: TransactionType.income,
        categoryId: 'uang_bulanan',
        date: DateTime.now(),
      );
      expect(provider.totalBalance, 1000000);

      // Tambah pengeluaran
      final expense = await provider.addTransaction(
        title: 'Buku Android Lanjut',
        amount: 150000,
        type: TransactionType.expense,
        categoryId: 'kuliah',
        date: DateTime.now(),
      );
      expect(provider.totalBalance, 850000);
      expect(expense.categoryId, 'kuliah');

      // Pengaturan anggaran bulanan
      await provider.saveMonthlyBudget(
        monthlyLimit: 1200000,
        warningThresholdPercent: 75,
      );
      expect(provider.monthlyBudgetLimit, 1200000);

      // Simulasi tutup & buka aplikasi kembali (provider baru membaca SharedPreferences)
      final reloadedProvider = MoneyProvider(
        localTransactionRepo: LocalTransactionRepository(),
        localBudgetRepo: LocalBudgetRepository(),
      );
      await reloadedProvider.bindUser(user);
      expect(reloadedProvider.activeTransactions.length, 2);
      expect(reloadedProvider.totalBalance, 850000);
      expect(reloadedProvider.monthlyBudgetLimit, 1200000);
    });

    test('Soft Delete memindahkan ke Tong Sampah, Restore mengembalikan, Permanent Delete menghapus', () async {
      final authRepo = LocalAuthRepository();
      final user = await authRepo.loginAsDemo();

      final provider = MoneyProvider(
        localTransactionRepo: LocalTransactionRepository(),
        localBudgetRepo: LocalBudgetRepository(),
      );
      await provider.bindUser(user);

      final initialActiveCount = provider.activeTransactions.length;
      final initialTrashCount = provider.trashCount;
      final targetTx = provider.activeTransactions.first;

      // Soft delete
      await provider.softDeleteTransaction(targetTx.id);
      expect(provider.activeTransactions.length, initialActiveCount - 1);
      expect(provider.trashCount, initialTrashCount + 1);

      // Restore
      await provider.restoreTransaction(targetTx.id);
      expect(provider.activeTransactions.length, initialActiveCount);
      expect(provider.trashCount, initialTrashCount);

      // Soft delete lalu hapus permanen
      await provider.softDeleteTransaction(targetTx.id);
      await provider.permanentDeleteTransaction(targetTx.id);
      expect(provider.activeTransactions.length, initialActiveCount - 1);
      expect(provider.trashCount, initialTrashCount);
    });
  });
}
