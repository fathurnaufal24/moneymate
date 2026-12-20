import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../providers/auth_provider.dart';
import '../../providers/money_provider.dart';
import '../../widgets/budget_setting_sheet.dart';
import '../tools/currency_converter_sheet.dart';
import '../trash/trash_screen.dart';

/// Halaman Profil, Pengaturan Anggaran, Tong Sampah, Tema, & Autentikasi.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _confirmLogout(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Keluar dari Akun?'),
        content: const Text(
          'Anda akan keluar dari sesi saat ini dan kembali ke halaman login.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppTheme.expenseRose,
            ),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      await context.read<AuthProvider>().logout();
    }
  }

  void _showTeamInfo(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Tentang MoneyMate'),
        content: const SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'MoneyMate: Aplikasi Pengelola Keuangan Mahasiswa Berbasis Flutter',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              SizedBox(height: 10),
              Text('Mata Kuliah: Pemrograman Perangkat Bergerak Lanjut'),
              SizedBox(height: 8),
              Text('Tim Pengembang (Kelas A1):'),
              Text('• Faturrahman Naufal (Ketua)'),
              Text('• Akhmad Amin Aziza'),
              Text('• Naufal Raka Siwi'),
              SizedBox(height: 12),
              Text(
                'Cakupan Modul Terintegrasi:\n'
                '• Multi-screen BottomNav (f_02_navigasi)\n'
                '• REST API Kurs Live (f_02_api)\n'
                '• Database Cloud Supabase & Lokal (f_04_database)\n'
                '• Full CRUD Transaksi & Anggaran (f_05_create)\n'
                '• Soft Delete & Restore Trash (f_10_softdelete)\n'
                '• Autentikasi Login & Sign Up (f_11_authentication)',
                style: TextStyle(fontSize: 12),
              ),
            ],
          ),
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final auth = context.watch<AuthProvider>();
    final money = context.watch<MoneyProvider>();
    final user = auth.user;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundColor: AppTheme.brand,
                  child: Text(
                    user?.initials ?? 'MM',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 18,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user?.name ?? 'Mahasiswa',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        user?.email ?? '-',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      if (user?.university.isNotEmpty == true) ...[
                        const SizedBox(height: 2),
                        Text(
                          user!.university,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        Text(
          'Keuangan',
          style: theme.textTheme.labelLarge?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 8),

        Card(
          child: Column(
            children: [
              ListTile(
                leading: Icon(
                  Icons.savings_outlined,
                  color: theme.colorScheme.primary,
                ),
                title: const Text('Anggaran Bulanan'),
                subtitle: Text(
                  'Batas saat ini: ${CurrencyFormatter.formatIdr(money.monthlyBudgetLimit)}',
                ),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => BudgetSettingSheet.show(context),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(
                  Icons.delete_sweep_outlined,
                  color: AppTheme.expenseRose,
                ),
                title: const Text('Tong Sampah (Soft Delete)'),
                subtitle: Text(
                  '${money.trashCount} transaksi dapat dipulihkan',
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (money.trashCount > 0)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.expenseRose.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '${money.trashCount}',
                          style: const TextStyle(
                            color: AppTheme.expenseRose,
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    const SizedBox(width: 4),
                    const Icon(Icons.chevron_right_rounded),
                  ],
                ),
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const TrashScreen(),
                    ),
                  );
                },
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(
                  Icons.currency_exchange_rounded,
                  color: Color(0xFF0284C7),
                ),
                title: const Text('Kalkulator kurs'),
                subtitle: const Text('Konversi IDR ke USD, SGD, MYR, EUR, JPY'),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => CurrencyConverterSheet.show(context),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        Text(
          'Pengaturan',
          style: theme.textTheme.labelLarge?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 8),

        Card(
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.dark_mode_outlined),
                title: const Text('Tema Tampilan'),
                subtitle: Text(switch (money.themeMode) {
                  ThemeMode.light => 'Mode Terang',
                  ThemeMode.dark => 'Mode Gelap',
                  ThemeMode.system => 'Mengikuti Sistem',
                }),
                trailing: DropdownButton<ThemeMode>(
                  value: money.themeMode,
                  underline: const SizedBox.shrink(),
                  onChanged: (mode) {
                    if (mode != null) money.setThemeMode(mode);
                  },
                  items: const [
                    DropdownMenuItem(
                      value: ThemeMode.system,
                      child: Text('Sistem'),
                    ),
                    DropdownMenuItem(
                      value: ThemeMode.light,
                      child: Text('Terang'),
                    ),
                    DropdownMenuItem(
                      value: ThemeMode.dark,
                      child: Text('Gelap'),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              ListTile(
                leading: Icon(
                  money.isCloudSyncActive
                      ? Icons.cloud_done_outlined
                      : Icons.storage_rounded,
                  color: money.isCloudSyncActive
                      ? AppTheme.incomeGreen
                      : AppTheme.warningAmber,
                ),
                title: const Text('Penyimpanan data'),
                subtitle: Text(
                  money.isCloudSyncActive
                      ? 'Data tersimpan di Supabase'
                      : 'Data tersimpan di perangkat ini',
                ),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.info_outline_rounded),
                title: const Text('Tentang MoneyMate'),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => _showTeamInfo(context),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        OutlinedButton.icon(
          onPressed: () => _confirmLogout(context),
          icon: const Icon(Icons.logout_rounded),
          label: const Text('Keluar dari Akun'),
          style: OutlinedButton.styleFrom(
            foregroundColor: AppTheme.expenseRose,
            side: BorderSide(
              color: AppTheme.expenseRose.withValues(alpha: 0.4),
            ),
          ),
        ),
      ],
    );
  }
}
