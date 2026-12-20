import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/utils/id_generator.dart';
import '../models/category_model.dart';
import '../models/transaction_model.dart';

/// Kontrak repository transaksi (CRUD + Soft Delete + Restore + Permanent Delete).
abstract class TransactionRepository {
  Future<List<TransactionModel>> fetchTransactions({
    required String userId,
    bool includeDeleted = false,
  });

  Future<TransactionModel> createTransaction(TransactionModel transaction);

  Future<TransactionModel> updateTransaction(TransactionModel transaction);

  Future<void> softDeleteTransaction({
    required String id,
    required String userId,
  });

  Future<void> restoreTransaction({
    required String id,
    required String userId,
  });

  Future<void> permanentDeleteTransaction({
    required String id,
    required String userId,
  });

  Future<void> emptyTrash({required String userId});

  Future<void> seedSampleDataIfNeeded(String userId);
}

/// Implementasi penyimpanan lokal persisten berbasis SharedPreferences.
class LocalTransactionRepository implements TransactionRepository {
  static const String _storagePrefix = 'moneymate_transactions_v1_';
  static const String _seededPrefix = 'moneymate_seeded_v1_';

  String _storageKey(String userId) => '$_storagePrefix$userId';
  String _seededKey(String userId) => '$_seededPrefix$userId';

  Future<List<TransactionModel>> _readAll(String userId) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey(userId));
    if (raw == null || raw.isEmpty) return [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      final items = list
          .map((e) => TransactionModel.fromJson(e as Map<String, dynamic>))
          .toList();
      items.sort((a, b) => b.date.compareTo(a.date));
      return items;
    } catch (_) {
      return [];
    }
  }

  Future<void> _writeAll(String userId, List<TransactionModel> items) async {
    final prefs = await SharedPreferences.getInstance();
    final sorted = [...items]..sort((a, b) => b.date.compareTo(a.date));
    await prefs.setString(
      _storageKey(userId),
      jsonEncode(sorted.map((e) => e.toJson()).toList()),
    );
  }

  @override
  Future<List<TransactionModel>> fetchTransactions({
    required String userId,
    bool includeDeleted = false,
  }) async {
    final all = await _readAll(userId);
    if (includeDeleted) return all;
    return all.where((item) => !item.isDeleted).toList();
  }

  @override
  Future<TransactionModel> createTransaction(TransactionModel transaction) async {
    final all = await _readAll(transaction.userId);
    final now = DateTime.now();
    final created = transaction.copyWith(
      id: transaction.id.isEmpty ? IdGenerator.uuidV4() : transaction.id,
      createdAt: now,
      updatedAt: now,
      clearDeletedAt: true,
    );
    all.insert(0, created);
    await _writeAll(transaction.userId, all);
    return created;
  }

  @override
  Future<TransactionModel> updateTransaction(TransactionModel transaction) async {
    final all = await _readAll(transaction.userId);
    final index = all.indexWhere((e) => e.id == transaction.id);
    final updated = transaction.copyWith(updatedAt: DateTime.now());
    if (index == -1) {
      all.insert(0, updated);
    } else {
      all[index] = updated;
    }
    await _writeAll(transaction.userId, all);
    return updated;
  }

  @override
  Future<void> softDeleteTransaction({
    required String id,
    required String userId,
  }) async {
    final all = await _readAll(userId);
    final index = all.indexWhere((e) => e.id == id);
    if (index == -1) return;
    final now = DateTime.now();
    all[index] = all[index].copyWith(deletedAt: now, updatedAt: now);
    await _writeAll(userId, all);
  }

  @override
  Future<void> restoreTransaction({
    required String id,
    required String userId,
  }) async {
    final all = await _readAll(userId);
    final index = all.indexWhere((e) => e.id == id);
    if (index == -1) return;
    all[index] = all[index].copyWith(
      clearDeletedAt: true,
      updatedAt: DateTime.now(),
    );
    await _writeAll(userId, all);
  }

  @override
  Future<void> permanentDeleteTransaction({
    required String id,
    required String userId,
  }) async {
    final all = await _readAll(userId);
    all.removeWhere((e) => e.id == id);
    await _writeAll(userId, all);
  }

  @override
  Future<void> emptyTrash({required String userId}) async {
    final all = await _readAll(userId);
    all.removeWhere((e) => e.isDeleted);
    await _writeAll(userId, all);
  }

  @override
  Future<void> seedSampleDataIfNeeded(String userId) async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool(_seededKey(userId)) == true) return;

    final existing = await _readAll(userId);
    if (existing.isNotEmpty) {
      await prefs.setBool(_seededKey(userId), true);
      return;
    }

    final now = DateTime.now();
    final samples = <TransactionModel>[
      TransactionModel(
        id: IdGenerator.uuidV4(),
        userId: userId,
        title: 'Kiriman Uang Bulanan',
        amount: 1800000,
        type: TransactionType.income,
        categoryId: 'uang_bulanan',
        note: 'Transfer bulanan dari orang tua awal bulan',
        date: DateTime(now.year, now.month, 1, 9, 15),
        createdAt: now,
        updatedAt: now,
      ),
      TransactionModel(
        id: IdGenerator.uuidV4(),
        userId: userId,
        title: 'Projek Freelance UI Mobile',
        amount: 450000,
        type: TransactionType.income,
        categoryId: 'freelance',
        note: 'Fee slicing mockup Figma ke Flutter',
        date: now.subtract(const Duration(days: 3, hours: 2)),
        createdAt: now,
        updatedAt: now,
      ),
      TransactionModel(
        id: IdGenerator.uuidV4(),
        userId: userId,
        title: 'Bayar Listrik & WiFi Kos',
        amount: 275000,
        type: TransactionType.expense,
        categoryId: 'kos',
        note: 'Iuran bulanan kos + internet',
        date: now.subtract(const Duration(days: 4, hours: 4)),
        createdAt: now,
        updatedAt: now,
      ),
      TransactionModel(
        id: IdGenerator.uuidV4(),
        userId: userId,
        title: 'Print Laporan & Jilid Proposal',
        amount: 45000,
        type: TransactionType.expense,
        categoryId: 'kuliah',
        note: 'Cetak dokumen tugas mata kuliah Android Lanjut',
        date: now.subtract(const Duration(days: 2, hours: 3)),
        createdAt: now,
        updatedAt: now,
      ),
      TransactionModel(
        id: IdGenerator.uuidV4(),
        userId: userId,
        title: 'Isi Bensin & Parkir Kampus',
        amount: 35000,
        type: TransactionType.expense,
        categoryId: 'transportasi',
        note: 'Pertalite full tank + parkir 3 hari',
        date: now.subtract(const Duration(days: 1, hours: 5)),
        createdAt: now,
        updatedAt: now,
      ),
      TransactionModel(
        id: IdGenerator.uuidV4(),
        userId: userId,
        title: 'Makan Siang Kantin & Es Teh',
        amount: 22000,
        type: TransactionType.expense,
        categoryId: 'makanan',
        note: 'Ayam geprek sambal matah',
        date: now.subtract(const Duration(hours: 3)),
        createdAt: now,
        updatedAt: now,
      ),
      TransactionModel(
        id: IdGenerator.uuidV4(),
        userId: userId,
        title: 'Nongkrong & Kopi Diskusi UAS',
        amount: 38000,
        type: TransactionType.expense,
        categoryId: 'hiburan',
        note: 'Kerja kelompok bareng Amin & Siwi',
        date: now.subtract(const Duration(hours: 1)),
        createdAt: now,
        updatedAt: now,
      ),
      // 1 item sampel di Tong Sampah agar fitur f_10_softdelete langsung terlihat
      TransactionModel(
        id: IdGenerator.uuidV4(),
        userId: userId,
        title: 'Salah Input Jajan Kemarin',
        amount: 15000,
        type: TransactionType.expense,
        categoryId: 'makanan',
        note: 'Contoh transaksi di Tong Sampah (bisa dipulihkan)',
        date: now.subtract(const Duration(days: 1, hours: 7)),
        createdAt: now,
        updatedAt: now,
        deletedAt: now.subtract(const Duration(minutes: 20)),
      ),
    ];

    await _writeAll(userId, samples);
    await prefs.setBool(_seededKey(userId), true);
  }
}

/// Implementasi penyimpanan Cloud menggunakan Supabase PostgreSQL
/// (Modul f_04_database, f_05_create, f_10_softdelete).
class SupabaseTransactionRepository implements TransactionRepository {
  final SupabaseClient _client;
  static const String _table = 'transactions';

  SupabaseTransactionRepository(this._client);

  @override
  Future<List<TransactionModel>> fetchTransactions({
    required String userId,
    bool includeDeleted = false,
  }) async {
    var query = _client.from(_table).select().eq('user_id', userId);
    if (!includeDeleted) {
      query = query.isFilter('deleted_at', null);
    }
    final rows = await query.order('transaction_date', ascending: false);
    return (rows as List<dynamic>)
        .map((e) => TransactionModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<TransactionModel> createTransaction(TransactionModel transaction) async {
    final now = DateTime.now();
    final payload = transaction.copyWith(
      id: transaction.id.isEmpty ? IdGenerator.uuidV4() : transaction.id,
      createdAt: now,
      updatedAt: now,
      clearDeletedAt: true,
    );
    final inserted = await _client
        .from(_table)
        .insert(payload.toSupabaseMap())
        .select()
        .single();
    return TransactionModel.fromJson(inserted);
  }

  @override
  Future<TransactionModel> updateTransaction(TransactionModel transaction) async {
    final payload = transaction.copyWith(updatedAt: DateTime.now());
    final updated = await _client
        .from(_table)
        .update(payload.toSupabaseMap())
        .eq('id', payload.id)
        .eq('user_id', payload.userId)
        .select()
        .single();
    return TransactionModel.fromJson(updated);
  }

  @override
  Future<void> softDeleteTransaction({
    required String id,
    required String userId,
  }) async {
    final now = DateTime.now().toIso8601String();
    await _client
        .from(_table)
        .update({'deleted_at': now, 'updated_at': now})
        .eq('id', id)
        .eq('user_id', userId);
  }

  @override
  Future<void> restoreTransaction({
    required String id,
    required String userId,
  }) async {
    await _client
        .from(_table)
        .update({
          'deleted_at': null,
          'updated_at': DateTime.now().toIso8601String(),
        })
        .eq('id', id)
        .eq('user_id', userId);
  }

  @override
  Future<void> permanentDeleteTransaction({
    required String id,
    required String userId,
  }) async {
    await _client.from(_table).delete().eq('id', id).eq('user_id', userId);
  }

  @override
  Future<void> emptyTrash({required String userId}) async {
    await _client
        .from(_table)
        .delete()
        .eq('user_id', userId)
        .not('deleted_at', 'is', null);
  }

  @override
  Future<void> seedSampleDataIfNeeded(String userId) async {
    // Akun Supabase cloud mulai dalam kondisi bersih sesuai data user masing-masing.
  }
}
