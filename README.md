# MoneyMate — Aplikasi Pengelola Keuangan Mahasiswa Berbasis Flutter

Project UAS Mata Kuliah **Pemrograman Perangkat Bergerak / Android Lanjut** (Kelas A1).

**Tim Pengembang:**
- Faturrahman Naufal (Ketua)
- Akhmad Amin Aziza
- Naufal Raka Siwi

---

## Pratinjau MoneyMate

| Masuk | Beranda | Mode gelap | Laporan |
| --- | --- | --- | --- |
| ![Masuk](docs/preview/login.png) | ![Beranda](docs/preview/beranda.png) | ![Mode gelap](docs/preview/mode-gelap.png) | ![Laporan](docs/preview/laporan.png) |

Pada [layar lebar](docs/preview/desktop.png), menu berpindah ke samping dan beranda menampilkan grafik arus kas. Di ponsel, buka **Laporan** lalu ketuk hari pada grafik untuk memeriksa pemasukan dan pengeluaran hari itu.

Ilustrasi digambar langsung dengan Flutter. Font [Plus Jakarta Sans](assets/fonts/OFL.txt) disertakan dalam aplikasi agar tersedia saat offline.

## Ringkasan Integrasi Proposal UTS + Modul Perkuliahan

MoneyMate menggabungkan seluruh fitur pada proposal UTS dengan seluruh kompetensi modul praktikum `mobile-lanjut`:

| Modul / Proposal | Implementasi di MoneyMate | File Utama |
|---|---|---|
| `f_01_aplikasi_pertama` & `aplikasi_counter` | Struktur Flutter Material 3, state management `Provider`, tema Light & Dark Mode | `lib/main.dart`, `lib/core/theme/app_theme.dart` |
| `f_02_navigasi` | Navigasi adaptif 4 halaman utama: Beranda, Riwayat, Laporan, Profil | `lib/screens/main_shell.dart` |
| `f_02_api` | Integrasi REST API eksternal (Kalkulator Kurs Live IDR via `http`) dengan state loading, error, dan retry | `lib/services/currency_api_service.dart`, `lib/screens/tools/currency_converter_sheet.dart` |
| `f_04_database` | Repository pattern dengan dukungan Cloud PostgreSQL Supabase (`supabase_flutter`) & fallback lokal persisten (`SharedPreferences`) | `lib/repositories/transaction_repository.dart`, `lib/repositories/budget_repository.dart` |
| `f_05_create` | Full CRUD Transaksi (Tambah, Detail, Edit, Hapus) & Pengaturan Anggaran Bulanan | `lib/widgets/transaction_form_sheet.dart`, `lib/widgets/transaction_detail_sheet.dart`, `lib/widgets/budget_setting_sheet.dart` |
| `f_10_softdelete` | Soft Delete (`deleted_at`), halaman **Tong Sampah**, Pulihkan (Restore), Pulihkan Semua, Hapus Permanen, & Kosongkan Sampah | `lib/screens/trash/trash_screen.dart` |
| `f_11_authentication` | Autentikasi Register (Sign Up), Login, Session Persistence, Logout, serta Mode Demo instan | `lib/screens/auth/login_screen.dart`, `lib/screens/auth/register_screen.dart`, `lib/repositories/auth_repository.dart` |
| Laporan Keuangan (Proposal UTS) | Ringkasan arus kas per periode, grafik batang 7 hari, grafik donat distribusi kategori, dan salin ringkasan laporan | `lib/screens/reports/reports_screen.dart`, `lib/widgets/charts/` |

---

## Struktur Direktori

```text
moneymate/
├── lib/
│   ├── core/
│   │   ├── config/supabase_config.dart
│   │   ├── theme/app_theme.dart
│   │   └── utils/
│   │       ├── formatters.dart
│   │       └── id_generator.dart
│   ├── models/
│   │   ├── app_user.dart
│   │   ├── budget_model.dart
│   │   ├── category_model.dart
│   │   ├── exchange_rate_model.dart
│   │   └── transaction_model.dart
│   ├── providers/
│   │   ├── auth_provider.dart
│   │   └── money_provider.dart
│   ├── repositories/
│   │   ├── auth_repository.dart
│   │   ├── budget_repository.dart
│   │   └── transaction_repository.dart
│   ├── screens/
│   │   ├── auth/
│   │   ├── dashboard/
│   │   ├── profile/
│   │   ├── reports/
│   │   ├── tools/
│   │   ├── transactions/
│   │   ├── trash/
│   │   └── main_shell.dart
│   ├── services/
│   │   └── currency_api_service.dart
│   ├── widgets/
│   │   ├── charts/
│   │   ├── budget_setting_sheet.dart
│   │   ├── transaction_detail_sheet.dart
│   │   ├── transaction_form_sheet.dart
│   │   └── transaction_tile.dart
│   └── main.dart
├── supabase/
│   └── schema.sql
└── test/
    ├── moneymate_unit_test.dart
    └── widget_test.dart
```

---

## Cara Menjalankan Aplikasi

### 1. Mode Lokal / Demo (Langsung Jalan Tanpa Setup Server)
```bash
cd moneymate
flutter pub get
flutter run
```
Pada halaman login, Anda bisa **Daftar Akun Baru** secara lokal atau menekan **Coba Mode Demo (Data Sampel)**.

### 2. Mode Cloud Sync dengan Supabase
1. Buat project baru di [Supabase](https://supabase.com).
2. Buka **SQL Editor** di dashboard Supabase, lalu jalankan isi file `supabase/schema.sql`.
3. Jalankan aplikasi dengan menyertakan kredensial Supabase Anda:
```bash
flutter run \
  --dart-define=SUPABASE_URL=https://PROJECT_ID.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=YOUR_SUPABASE_PUBLISHABLE_OR_ANON_KEY
```

---

## Verifikasi & Pengujian

Jalankan analisis statis dan seluruh unit + widget test:
```bash
flutter analyze
flutter test
```
