import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/budget_model.dart';

/// Kontrak repository pengaturan anggaran bulanan.
abstract class BudgetRepository {
  Future<BudgetModel> fetchBudget({
    required String userId,
    required String monthKey,
  });

  Future<BudgetModel> saveBudget(BudgetModel budget);
}

class LocalBudgetRepository implements BudgetRepository {
  static const String _prefix = 'moneymate_budget_v1_';

  String _key(String userId, String monthKey) => '$_prefix${userId}_$monthKey';

  @override
  Future<BudgetModel> fetchBudget({
    required String userId,
    required String monthKey,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key(userId, monthKey));
    if (raw == null || raw.isEmpty) {
      return BudgetModel(
        userId: userId,
        monthKey: monthKey,
        monthlyLimit: BudgetModel.defaultMonthlyLimit,
        warningThresholdPercent: 80,
        updatedAt: DateTime.now(),
      );
    }
    try {
      return BudgetModel.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return BudgetModel(
        userId: userId,
        monthKey: monthKey,
        monthlyLimit: BudgetModel.defaultMonthlyLimit,
        warningThresholdPercent: 80,
        updatedAt: DateTime.now(),
      );
    }
  }

  @override
  Future<BudgetModel> saveBudget(BudgetModel budget) async {
    final prefs = await SharedPreferences.getInstance();
    final updated = budget.copyWith(updatedAt: DateTime.now());
    await prefs.setString(
      _key(updated.userId, updated.monthKey),
      jsonEncode(updated.toJson()),
    );
    return updated;
  }
}

class SupabaseBudgetRepository implements BudgetRepository {
  final SupabaseClient _client;
  static const String _table = 'budgets';

  SupabaseBudgetRepository(this._client);

  @override
  Future<BudgetModel> fetchBudget({
    required String userId,
    required String monthKey,
  }) async {
    final rows = await _client
        .from(_table)
        .select()
        .eq('user_id', userId)
        .eq('month_key', monthKey)
        .limit(1);

    final list = rows as List<dynamic>;
    if (list.isEmpty) {
      return BudgetModel(
        userId: userId,
        monthKey: monthKey,
        monthlyLimit: BudgetModel.defaultMonthlyLimit,
        warningThresholdPercent: 80,
        updatedAt: DateTime.now(),
      );
    }
    return BudgetModel.fromJson(list.first as Map<String, dynamic>);
  }

  @override
  Future<BudgetModel> saveBudget(BudgetModel budget) async {
    final updated = budget.copyWith(updatedAt: DateTime.now());
    final saved = await _client
        .from(_table)
        .upsert(updated.toJson(), onConflict: 'user_id,month_key')
        .select()
        .single();
    return BudgetModel.fromJson(saved);
  }
}
