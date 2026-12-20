import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../providers/money_provider.dart';
import '../widgets/brand.dart';
import '../widgets/transaction_form_sheet.dart';
import 'dashboard/dashboard_screen.dart';
import 'profile/profile_screen.dart';
import 'reports/reports_screen.dart';
import 'transactions/transactions_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _selectedIndex = 0;

  static const _tabs = [
    ('Beranda', Icons.home_outlined, Icons.home_rounded),
    ('Riwayat', Icons.receipt_long_outlined, Icons.receipt_long_rounded),
    ('Laporan', Icons.pie_chart_outline_rounded, Icons.pie_chart_rounded),
    ('Profil', Icons.person_outline_rounded, Icons.person_rounded),
  ];
  static const _titles = [
    'MoneyMate',
    'Riwayat Transaksi',
    'Laporan Keuangan',
    'Profil & Pengaturan',
  ];

  void _select(int index) {
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final wide = MediaQuery.sizeOf(context).width >= 1040;
    final home = _selectedIndex == 0;
    final trashCount = context.select<MoneyProvider, int>((m) => m.trashCount);
    final add = FloatingActionButton.extended(
      onPressed: () => TransactionFormSheet.show(context),
      icon: const Icon(Icons.add_rounded),
      label: const Text('Catat'),
      elevation: 0,
      extendedPadding: const EdgeInsets.symmetric(horizontal: 16),
    );
    Widget icon(int index, bool selected) => Badge(
      isLabelVisible: index == 3 && trashCount > 0,
      label: Text('$trashCount'),
      child: Icon(selected ? _tabs[index].$3 : _tabs[index].$2),
    );
    return Scaffold(
      body: SafeArea(
        bottom: wide,
        child: Row(
          children: [
            if (wide)
              Material(
                color: theme.colorScheme.surface,
                child: SizedBox(
                  width: 232,
                  child: ListView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 30,
                    ),
                    children: [
                      const FittedBox(
                        fit: BoxFit.scaleDown,
                        child: MoneyMateLogo(),
                      ),
                      const SizedBox(height: 34),
                      add,
                      const SizedBox(height: 26),
                      for (final (i, tab) in _tabs.indexed)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: ListTile(
                            selected: _selectedIndex == i,
                            selectedTileColor:
                                theme.colorScheme.secondaryContainer,
                            selectedColor: theme.colorScheme.primary,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                            leading: icon(i, _selectedIndex == i),
                            title: Text(
                              tab.$1,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            onTap: () => _select(i),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            Expanded(
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: wide && home ? 1136 : 760,
                  ),
                  child: Column(
                    children: [
                      Padding(
                        padding: EdgeInsets.fromLTRB(
                          18,
                          wide ? 26 : 12,
                          18,
                          12,
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: home
                                  ? _Greeting(onTap: () => _select(3))
                                  : Text(
                                      _titles[_selectedIndex],
                                      style: theme.textTheme.titleLarge,
                                    ),
                            ),
                            if (!wide && _selectedIndex <= 1) ...[
                              const SizedBox(width: 8),
                              SizedBox(height: 48, child: add),
                            ],
                          ],
                        ),
                      ),
                      Expanded(
                        child: IndexedStack(
                          index: _selectedIndex,
                          children: [
                            DashboardScreen(
                              onSeeAllTransactions: () => _select(1),
                            ),
                            const TransactionsScreen(),
                            const ReportsScreen(),
                            const ProfileScreen(),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: wide
          ? null
          : DecoratedBox(
              position: DecorationPosition.foreground,
              decoration: BoxDecoration(
                border: Border(
                  top: BorderSide(color: theme.colorScheme.outlineVariant),
                ),
              ),
              child: NavigationBar(
                selectedIndex: _selectedIndex,
                onDestinationSelected: _select,
                destinations: [
                  for (final (i, tab) in _tabs.indexed)
                    NavigationDestination(
                      icon: icon(i, false),
                      selectedIcon: icon(i, true),
                      label: tab.$1,
                    ),
                ],
              ),
            ),
    );
  }
}

class _Greeting extends StatelessWidget {
  const _Greeting({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    final cloud = context.select<MoneyProvider, bool>(
      (money) => money.isCloudSyncActive,
    );
    final theme = Theme.of(context);
    return Row(
      children: [
        IconButton(
          padding: EdgeInsets.zero,
          tooltip: 'Buka profil',
          onPressed: onTap,
          icon: CircleAvatar(
            radius: 23,
            backgroundColor: theme.colorScheme.secondaryContainer,
            foregroundColor: theme.colorScheme.primary,
            child: Text(
              user?.initials ?? 'MM',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Halo, ${user?.name.split(' ').first ?? 'Mahasiswa'}!',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: 2),
              Text(
                cloud
                    ? 'Penyimpanan cloud'
                    : user?.isDemo == true
                    ? 'Mode demo • Lokal'
                    : 'Penyimpanan lokal',
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
