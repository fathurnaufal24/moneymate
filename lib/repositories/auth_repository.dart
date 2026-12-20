import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/utils/id_generator.dart';
import '../models/app_user.dart';

/// Kontrak autentikasi MoneyMate (Modul f_11_authentication).
abstract class AuthRepository {
  Future<AppUser?> getCurrentUser();

  Future<AppUser> login({
    required String email,
    required String password,
  });

  Future<AppUser> register({
    required String name,
    required String email,
    required String password,
    String university = '',
  });

  Future<AppUser> loginAsDemo();

  Future<void> logout();
}

/// Implementasi autentikasi lokal persisten menggunakan SharedPreferences.
/// Cocok untuk mode offline & pengujian UAS tanpa koneksi server eksternal.
class LocalAuthRepository implements AuthRepository {
  static const String _usersKey = 'moneymate_local_users_v1';
  static const String _currentUserKey = 'moneymate_current_user_v1';

  static const String demoUserId = '00000000-0000-4000-8000-000000000001';

  @override
  Future<AppUser?> getCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_currentUserKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      return AppUser.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<AppUser> login({
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    final prefs = await SharedPreferences.getInstance();
    final accounts = _readAccounts(prefs);

    final matched = accounts.where(
      (item) => (item['email']?.toString().toLowerCase() ?? '') == normalizedEmail,
    );

    if (matched.isEmpty) {
      throw Exception('Email belum terdaftar. Silakan daftar terlebih dahulu.');
    }

    final account = matched.first;
    if ((account['password']?.toString() ?? '') != password) {
      throw Exception('Kata sandi salah. Periksa kembali password Anda.');
    }

    final user = AppUser.fromJson(account);
    await prefs.setString(_currentUserKey, jsonEncode(user.toJson()));
    return user;
  }

  @override
  Future<AppUser> register({
    required String name,
    required String email,
    required String password,
    String university = '',
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    final prefs = await SharedPreferences.getInstance();
    final accounts = _readAccounts(prefs);

    final exists = accounts.any(
      (item) => (item['email']?.toString().toLowerCase() ?? '') == normalizedEmail,
    );
    if (exists) {
      throw Exception('Email sudah terdaftar. Silakan langsung masuk.');
    }

    final user = AppUser(
      id: IdGenerator.uuidV4(),
      name: name.trim(),
      email: normalizedEmail,
      university: university.trim(),
      isDemo: false,
      createdAt: DateTime.now(),
    );

    final storedRecord = {
      ...user.toJson(),
      'password': password,
    };
    accounts.add(storedRecord);

    await prefs.setString(_usersKey, jsonEncode(accounts));
    await prefs.setString(_currentUserKey, jsonEncode(user.toJson()));
    return user;
  }

  @override
  Future<AppUser> loginAsDemo() async {
    final prefs = await SharedPreferences.getInstance();
    final demoUser = AppUser(
      id: demoUserId,
      name: 'Faturrahman Naufal',
      email: 'fatur.mahasiswa@kampus.ac.id',
      university: 'Informatika • Kelas A1',
      isDemo: true,
      createdAt: DateTime.now(),
    );
    await prefs.setString(_currentUserKey, jsonEncode(demoUser.toJson()));
    return demoUser;
  }

  @override
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_currentUserKey);
  }

  List<Map<String, dynamic>> _readAccounts(SharedPreferences prefs) {
    final raw = prefs.getString(_usersKey);
    if (raw == null || raw.isEmpty) return [];
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded.cast<Map<String, dynamic>>();
    } catch (_) {
      return [];
    }
  }
}

/// Implementasi autentikasi Cloud menggunakan Supabase Auth (Modul f_11_authentication).
class SupabaseAuthRepository implements AuthRepository {
  final SupabaseClient _client;
  final LocalAuthRepository _demoFallback = LocalAuthRepository();

  SupabaseAuthRepository(this._client);

  @override
  Future<AppUser?> getCurrentUser() async {
    final sbUser = _client.auth.currentUser;
    if (sbUser != null) {
      return _fromSupabaseUser(sbUser);
    }
    return _demoFallback.getCurrentUser();
  }

  @override
  Future<AppUser> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _client.auth.signInWithPassword(
        email: email.trim(),
        password: password,
      );
      final user = response.user;
      if (user == null) {
        throw Exception('Gagal login ke Supabase. Silakan coba lagi.');
      }
      return _fromSupabaseUser(user);
    } on AuthException catch (e) {
      throw Exception(e.message);
    }
  }

  @override
  Future<AppUser> register({
    required String name,
    required String email,
    required String password,
    String university = '',
  }) async {
    try {
      final response = await _client.auth.signUp(
        email: email.trim(),
        password: password,
        data: {
          'full_name': name.trim(),
          'university': university.trim(),
        },
      );
      final user = response.user;
      if (user == null) {
        throw Exception(
          'Pendaftaran berhasil, silakan cek email Anda untuk verifikasi.',
        );
      }
      return _fromSupabaseUser(user);
    } on AuthException catch (e) {
      throw Exception(e.message);
    }
  }

  @override
  Future<AppUser> loginAsDemo() {
    return _demoFallback.loginAsDemo();
  }

  @override
  Future<void> logout() async {
    await _demoFallback.logout();
    if (_client.auth.currentSession != null) {
      await _client.auth.signOut();
    }
  }

  AppUser _fromSupabaseUser(User user) {
    final metadata = user.userMetadata ?? <String, dynamic>{};
    return AppUser(
      id: user.id,
      name: metadata['full_name']?.toString().isNotEmpty == true
          ? metadata['full_name'].toString()
          : (user.email?.split('@').first ?? 'Mahasiswa'),
      email: user.email ?? '',
      university: metadata['university']?.toString() ?? '',
      isDemo: false,
      createdAt: DateTime.tryParse(user.createdAt) ?? DateTime.now(),
    );
  }
}
