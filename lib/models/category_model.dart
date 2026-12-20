import 'package:flutter/material.dart';

/// Jenis transaksi keuangan.
enum TransactionType { income, expense }

extension TransactionTypeX on TransactionType {
  String get value => this == TransactionType.income ? 'income' : 'expense';
  String get label =>
      this == TransactionType.income ? 'Pemasukan' : 'Pengeluaran';

  static TransactionType fromString(String? raw) {
    if (raw == 'income') return TransactionType.income;
    return TransactionType.expense;
  }
}

/// Representasi kategori transaksi lengkap dengan ikon dan warna khas.
class TransactionCategory {
  final String id;
  final String label;
  final TransactionType type;
  final IconData icon;
  final Color color;

  const TransactionCategory({
    required this.id,
    required this.label,
    required this.type,
    required this.icon,
    required this.color,
  });
}

/// Katalog kategori standar untuk kebutuhan keuangan mahasiswa.
class CategoryCatalog {
  const CategoryCatalog._();

  static const List<TransactionCategory> expenseCategories = [
    TransactionCategory(
      id: 'makanan',
      label: 'Makanan & Minuman',
      type: TransactionType.expense,
      icon: Icons.restaurant_rounded,
      color: Color(0xFFF97316),
    ),
    TransactionCategory(
      id: 'transportasi',
      label: 'Transportasi',
      type: TransactionType.expense,
      icon: Icons.directions_bus_rounded,
      color: Color(0xFF0284C7),
    ),
    TransactionCategory(
      id: 'kuliah',
      label: 'Kebutuhan Kuliah',
      type: TransactionType.expense,
      icon: Icons.menu_book_rounded,
      color: Color(0xFF4F46E5),
    ),
    TransactionCategory(
      id: 'hiburan',
      label: 'Hiburan',
      type: TransactionType.expense,
      icon: Icons.sports_esports_rounded,
      color: Color(0xFF9333EA),
    ),
    TransactionCategory(
      id: 'kos',
      label: 'Kos & Tagihan',
      type: TransactionType.expense,
      icon: Icons.home_work_rounded,
      color: Color(0xFF0D9488),
    ),
    TransactionCategory(
      id: 'lainnya_keluar',
      label: 'Kebutuhan Lainnya',
      type: TransactionType.expense,
      icon: Icons.category_rounded,
      color: Color(0xFF64748B),
    ),
  ];

  static const List<TransactionCategory> incomeCategories = [
    TransactionCategory(
      id: 'uang_bulanan',
      label: 'Uang Bulanan',
      type: TransactionType.income,
      icon: Icons.account_balance_wallet_rounded,
      color: Color(0xFF059669),
    ),
    TransactionCategory(
      id: 'beasiswa',
      label: 'Beasiswa',
      type: TransactionType.income,
      icon: Icons.school_rounded,
      color: Color(0xFF0891B2),
    ),
    TransactionCategory(
      id: 'freelance',
      label: 'Freelance / Part-time',
      type: TransactionType.income,
      icon: Icons.laptop_mac_rounded,
      color: Color(0xFFD97706),
    ),
    TransactionCategory(
      id: 'lainnya_masuk',
      label: 'Pemasukan Lainnya',
      type: TransactionType.income,
      icon: Icons.payments_rounded,
      color: Color(0xFF16A34A),
    ),
  ];

  static List<TransactionCategory> forType(TransactionType type) {
    return type == TransactionType.income
        ? incomeCategories
        : expenseCategories;
  }

  static List<TransactionCategory> get all => [
        ...expenseCategories,
        ...incomeCategories,
      ];

  static TransactionCategory byId(String id, TransactionType type) {
    final list = forType(type);
    for (final item in list) {
      if (item.id == id) return item;
    }
    return list.last;
  }
}
