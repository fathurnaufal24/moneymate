import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/utils/formatters.dart';
import '../core/utils/id_generator.dart';
import '../models/app_user.dart';
import '../models/budget_model.dart';
import '../models/category_model.dart';
import '../models/transaction_model.dart';
import '../repositories/budget_repository.dart';
import '../repositories/transaction_repository.dart';

enum ReportPeriod {
  week('7 Hari'),
  month('Bulan Ini'),
  threeMonths('3 Bulan'),
  all('Semua');

  final String label;
  const ReportPeriod(this.label);
}

class CategoryBreakdown {
  final TransactionCategory category;
  final double total;
  final double percentage;
  final int count;

  const CategoryBreakdown({
    required this.category,
    required this.total,
    required this.percentage,
    required this.count,
  });
}

class DailyCashflowPoint {
  final DateTime day;
  final double income;
  final double expense;

  const DailyCashflowPoint({
    required this.day,
    required this.income,
    required this.expense,
  });
}

/// Provider utama pengelolaan transaksi, anggaran, laporan, dan tong sampah.
class MoneyProvider extends ChangeNotifier {
  final TransactionRepository localTransactionRepo;
  final BudgetRepository localBudgetRepo;
  final TransactionRepository? cloudTransactionRepo;
  final BudgetRepository? cloudBudgetRepo;

  static const String _themePrefKey = 'moneymate_theme_mode_v1';

  AppUser? _activeUser;
  List<TransactionModel> _allTransactions = [];
  BudgetModel? _currentBudget;
  bool _isLoading = false;
  String? _errorMessage;
  bool _hideBalance = false;
  ThemeMode _themeMode = ThemeMode.system;

  MoneyProvider({
    required this.localTransactionRepo,
    required this.localBudgetRepo,
    this.cloudTransactionRepo,
    this.cloudBudgetRepo,
  });

  TransactionRepository get _txRepo {
    if (_activeUser != null &&
        !_activeUser!.isDemo &&
        cloudTransactionRepo != null) {
      return cloudTransactionRepo!;
    }
    return localTransactionRepo;
  }

  BudgetRepository get _budgetRepo {
    if (_activeUser != null &&
        !_activeUser!.isDemo &&
        cloudBudgetRepo != null) {
      return cloudBudgetRepo!;
    }
    return localBudgetRepo;
  }

  bool get isCloudSyncActive =>
      _activeUser != null && !_activeUser!.isDemo && cloudTransactionRepo != null;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get hideBalance => _hideBalance;
  ThemeMode get themeMode => _themeMode;
  AppUser? get activeUser => _activeUser;

  /// Transaksi aktif (tidak termasuk yang ada di tong sampah).
  List<TransactionModel> get activeTransactions =>
      _allTransactions.where((t) => !t.isDeleted).toList();

  /// Transaksi di tong sampah (`deletedAt != null`), diurutkan dari terbaru dihapus.
  List<TransactionModel> get trashedTransactions {
    final trashed = _allTransactions.where((t) => t.isDeleted).toList();
    trashed.sort((a, b) => (b.deletedAt ?? b.updatedAt)
        .compareTo(a.deletedAt ?? a.updatedAt));
    return trashed;
  }

  int get trashCount => trashedTransactions.length;

  double get totalIncome => activeTransactions
      .where((t) => t.isIncome)
      .fold(0.0, (sum, t) => sum + t.amount);

  double get totalExpense => activeTransactions
      .where((t) => t.isExpense)
      .fold(0.0, (sum, t) => sum + t.amount);

  double get totalBalance => totalIncome - totalExpense;

  DateTime get _now => DateTime.now();

  List<TransactionModel> get currentMonthTransactions {
    final now = _now;
    return activeTransactions
        .where((t) => t.date.year == now.year && t.date.month == now.month)
        .toList();
  }

  double get currentMonthIncome => currentMonthTransactions
      .where((t) => t.isIncome)
      .fold(0.0, (sum, t) => sum + t.amount);

  double get currentMonthExpense => currentMonthTransactions
      .where((t) => t.isExpense)
      .fold(0.0, (sum, t) => sum + t.amount);

  BudgetModel get currentBudget =>
      _currentBudget ??
      BudgetModel(
        userId: _activeUser?.id ?? '',
        monthKey: DateFormatter.monthKey(_now),
        monthlyLimit: BudgetModel.defaultMonthlyLimit,
        warningThresholdPercent: 80,
        updatedAt: _now,
      );

  double get monthlyBudgetLimit => currentBudget.monthlyLimit;

  double get remainingMonthlyBudget =>
      monthlyBudgetLimit - currentMonthExpense;

  double get budgetUsageRatio {
    if (monthlyBudgetLimit <= 0) return 0;
    return currentMonthExpense / monthlyBudgetLimit;
  }

  bool get isNearBudgetLimit {
    final threshold = currentBudget.warningThresholdPercent / 100.0;
    return budgetUsageRatio >= threshold && budgetUsageRatio < 1.0;
  }

  bool get isOverBudget => monthlyBudgetLimit > 0 && budgetUsageRatio >= 1.0;

  /// Estimasi batas belanja aman per hari hingga akhir bulan berjalan.
  double get recommendedDailySpend {
    final remaining = remainingMonthlyBudget;
    if (remaining <= 0) return 0;
    final now = _now;
    final lastDayOfMonth = DateTime(now.year, now.month + 1, 0).day;
    final daysRemaining = math.max(1, lastDayOfMonth - now.day + 1);
    return remaining / daysRemaining;
  }

  Future<void> loadThemePreference() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_themePrefKey);
    if (raw == 'dark') {
      _themeMode = ThemeMode.dark;
    } else if (raw == 'light') {
      _themeMode = ThemeMode.light;
    } else {
      _themeMode = ThemeMode.system;
    }
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    final value = switch (mode) {
      ThemeMode.dark => 'dark',
      ThemeMode.light => 'light',
      ThemeMode.system => 'system',
    };
    await prefs.setString(_themePrefKey, value);
  }

  void toggleHideBalance() {
    _hideBalance = !_hideBalance;
    notifyListeners();
  }

  /// Menghubungkan provider dengan user aktif dan memuat semua datanya.
  Future<void> bindUser(AppUser? user) async {
    if (user == null) {
      _activeUser = null;
      _allTransactions = [];
      _currentBudget = null;
      _errorMessage = null;
      notifyListeners();
      return;
    }

    if (_activeUser?.id == user.id && _allTransactions.isNotEmpty) {
      return;
    }

    _activeUser = user;
    await loadAll(seedDemoIfNeeded: user.isDemo);
  }

  Future<void> loadAll({bool seedDemoIfNeeded = false}) async {
    final user = _activeUser;
    if (user == null) return;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      if (seedDemoIfNeeded) {
        await _txRepo.seedSampleDataIfNeeded(user.id);
      }
      final results = await Future.wait([
        _txRepo.fetchTransactions(userId: user.id, includeDeleted: true),
        _budgetRepo.fetchBudget(
          userId: user.id,
          monthKey: DateFormatter.monthKey(_now),
        ),
      ]);
      _allTransactions = results[0] as List<TransactionModel>;
      _currentBudget = results[1] as BudgetModel;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<TransactionModel> addTransaction({
    required String title,
    required double amount,
    required TransactionType type,
    required String categoryId,
    required DateTime date,
    String note = '',
  }) async {
    final user = _activeUser;
    if (user == null) {
      throw Exception('Pengguna belum login.');
    }

    final now = DateTime.now();
    final newTx = TransactionModel(
      id: IdGenerator.uuidV4(),
      userId: user.id,
      title: title.trim(),
      amount: amount,
      type: type,
      categoryId: categoryId,
      note: note.trim(),
      date: date,
      createdAt: now,
      updatedAt: now,
    );

    final created = await _txRepo.createTransaction(newTx);
    _allTransactions = [created, ..._allTransactions]
      ..sort((a, b) => b.date.compareTo(a.date));
    notifyListeners();
    return created;
  }

  Future<TransactionModel> updateTransaction(TransactionModel updatedTx) async {
    final saved = await _txRepo.updateTransaction(updatedTx);
    final index = _allTransactions.indexWhere((t) => t.id == saved.id);
    if (index != -1) {
      _allTransactions[index] = saved;
    } else {
      _allTransactions.insert(0, saved);
    }
    _allTransactions.sort((a, b) => b.date.compareTo(a.date));
    notifyListeners();
    return saved;
  }

  /// Soft delete: memindahkan transaksi ke Tong Sampah (`deletedAt = now`).
  Future<void> softDeleteTransaction(String id) async {
    final user = _activeUser;
    if (user == null) return;

    await _txRepo.softDeleteTransaction(id: id, userId: user.id);
    final index = _allTransactions.indexWhere((t) => t.id == id);
    if (index != -1) {
      final now = DateTime.now();
      _allTransactions[index] = _allTransactions[index].copyWith(
        deletedAt: now,
        updatedAt: now,
      );
      notifyListeners();
    }
  }

  /// Restore transaksi dari Tong Sampah (`deletedAt = null`).
  Future<void> restoreTransaction(String id) async {
    final user = _activeUser;
    if (user == null) return;

    await _txRepo.restoreTransaction(id: id, userId: user.id);
    final index = _allTransactions.indexWhere((t) => t.id == id);
    if (index != -1) {
      _allTransactions[index] = _allTransactions[index].copyWith(
        clearDeletedAt: true,
        updatedAt: DateTime.now(),
      );
      notifyListeners();
    }
  }

  Future<void> restoreAllTrashed() async {
    final trashed = List<TransactionModel>.from(trashedTransactions);
    for (final tx in trashed) {
      await restoreTransaction(tx.id);
    }
  }

  /// Hapus permanen satu transaksi dari Tong Sampah.
  Future<void> permanentDeleteTransaction(String id) async {
    final user = _activeUser;
    if (user == null) return;

    await _txRepo.permanentDeleteTransaction(id: id, userId: user.id);
    _allTransactions.removeWhere((t) => t.id == id);
    notifyListeners();
  }

  /// Mengosongkan seluruh Tong Sampah secara permanen.
  Future<void> emptyTrash() async {
    final user = _activeUser;
    if (user == null) return;

    await _txRepo.emptyTrash(userId: user.id);
    _allTransactions.removeWhere((t) => t.isDeleted);
    notifyListeners();
  }

  Future<void> saveMonthlyBudget({
    required double monthlyLimit,
    required int warningThresholdPercent,
  }) async {
    final user = _activeUser;
    if (user == null) return;

    final updated = BudgetModel(
      userId: user.id,
      monthKey: DateFormatter.monthKey(_now),
      monthlyLimit: monthlyLimit,
      warningThresholdPercent: warningThresholdPercent,
      updatedAt: DateTime.now(),
    );

    _currentBudget = await _budgetRepo.saveBudget(updated);
    notifyListeners();
  }

  List<TransactionModel> filterTransactions({
    String query = '',
    TransactionType? typeFilter,
    String? categoryId,
    DateTime? monthFilter,
  }) {
    final normalizedQuery = query.trim().toLowerCase();
    return activeTransactions.where((tx) {
      if (typeFilter != null && tx.type != typeFilter) return false;
      if (categoryId != null &&
          categoryId.isNotEmpty &&
          tx.categoryId != categoryId) {
        return false;
      }
      if (monthFilter != null &&
          (tx.date.year != monthFilter.year ||
              tx.date.month != monthFilter.month)) {
        return false;
      }
      if (normalizedQuery.isNotEmpty) {
        final matchTitle = tx.title.toLowerCase().contains(normalizedQuery);
        final matchNote = tx.note.toLowerCase().contains(normalizedQuery);
        final matchCat =
            tx.category.label.toLowerCase().contains(normalizedQuery);
        if (!matchTitle && !matchNote && !matchCat) return false;
      }
      return true;
    }).toList();
  }

  List<TransactionModel> transactionsForPeriod(ReportPeriod period) {
    final now = _now;
    final todayEnd = DateTime(now.year, now.month, now.day, 23, 59, 59);
    return activeTransactions.where((tx) {
      switch (period) {
        case ReportPeriod.week:
          final start = DateTime(now.year, now.month, now.day)
              .subtract(const Duration(days: 6));
          return !tx.date.isBefore(start) && !tx.date.isAfter(todayEnd);
        case ReportPeriod.month:
          return tx.date.year == now.year && tx.date.month == now.month;
        case ReportPeriod.threeMonths:
          final start = DateTime(now.year, now.month - 2, 1);
          return !tx.date.isBefore(start);
        case ReportPeriod.all:
          return true;
      }
    }).toList();
  }

  List<CategoryBreakdown> categoryBreakdown({
    required ReportPeriod period,
    TransactionType type = TransactionType.expense,
  }) {
    final items =
        transactionsForPeriod(period).where((t) => t.type == type).toList();
    final totalAll = items.fold(0.0, (sum, t) => sum + t.amount);
    if (totalAll <= 0) return [];

    final totalsByCat = <String, double>{};
    final countsByCat = <String, int>{};
    for (final tx in items) {
      totalsByCat[tx.categoryId] = (totalsByCat[tx.categoryId] ?? 0) + tx.amount;
      countsByCat[tx.categoryId] = (countsByCat[tx.categoryId] ?? 0) + 1;
    }

    final result = totalsByCat.entries.map((entry) {
      return CategoryBreakdown(
        category: CategoryCatalog.byId(entry.key, type),
        total: entry.value,
        percentage: (entry.value / totalAll) * 100,
        count: countsByCat[entry.key] ?? 0,
      );
    }).toList()
      ..sort((a, b) => b.total.compareTo(a.total));

    return result;
  }

  List<DailyCashflowPoint> lastSevenDaysCashflow() {
    final now = _now;
    final today = DateTime(now.year, now.month, now.day);
    final points = <DailyCashflowPoint>[];

    for (var offset = 6; offset >= 0; offset--) {
      final day = today.subtract(Duration(days: offset));
      var income = 0.0;
      var expense = 0.0;
      for (final tx in activeTransactions) {
        if (tx.date.year == day.year &&
            tx.date.month == day.month &&
            tx.date.day == day.day) {
          if (tx.isIncome) {
            income += tx.amount;
          } else {
            expense += tx.amount;
          }
        }
      }
      points.add(DailyCashflowPoint(day: day, income: income, expense: expense));
    }
    return points;
  }
}
