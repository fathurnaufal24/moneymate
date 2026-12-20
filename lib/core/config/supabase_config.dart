/// Konfigurasi koneksi Supabase untuk mode Cloud Sync & Auth.
///
/// Secara default bernilai kosong agar aplikasi berjalan langsung dalam
/// Mode Penyimpanan Lokal (offline-ready) saat pengujian tanpa kredensial.
/// Untuk mengaktifkan Supabase Cloud:
/// 1. Jalankan dengan flag:
///    `flutter run --dart-define=SUPABASE_URL=https://xxx.supabase.co --dart-define=SUPABASE_ANON_KEY=sb_publishable_xxx`
/// 2. Atau isi langsung konstanta fallback di bawah dengan kredensial proyek
///    Supabase milik kelompok Anda.
class SupabaseConfig {
  const SupabaseConfig._();

  static const String url = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: '',
  );

  static const String publishableKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue: '',
  );

  static bool get isConfigured =>
      url.trim().isNotEmpty && publishableKey.trim().isNotEmpty;
}
