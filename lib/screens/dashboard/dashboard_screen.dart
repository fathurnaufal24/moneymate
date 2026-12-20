import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../models/category_model.dart';
import '../../widgets/brand.dart';
import '../../widgets/charts/cashflow_bar_chart.dart';
import '../../providers/money_provider.dart';
import '../../widgets/budget_setting_sheet.dart';
import '../../widgets/transaction_detail_sheet.dart';
import '../../widgets/transaction_form_sheet.dart';
import '../../widgets/transaction_tile.dart';
import '../tools/currency_converter_sheet.dart';

/// Halaman Beranda / Dashboard utama MoneyMate.
class DashboardScreen extends StatelessWidget {
  final VoidCallback onSeeAllTransactions;

  const DashboardScreen({super.key, required this.onSeeAllTransactions});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final money = context.watch<MoneyProvider>();
    final recentTransactions = money.activeTransactions.take(5).toList();
    final summary = Column(
      children: [
        _BalanceCard(money: money),
        const SizedBox(height: 20),
        const _QuickActions(),
        const SizedBox(height: 20),
        _BudgetCard(money: money),
      ],
    );
    final history = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Transaksi Terbaru',
                style: theme.textTheme.titleMedium,
              ),
            ),
            TextButton(
              onPressed: onSeeAllTransactions,
              child: const Text('Lihat Semua'),
            ),
          ],
        ),
        const SizedBox(height: 4),
        if (money.isLoading && recentTransactions.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 32),
            child: Center(child: CircularProgressIndicator()),
          )
        else if (money.errorMessage != null && recentTransactions.isEmpty)
          _StateCard(
            icon: Icons.cloud_off_rounded,
            iconColor: AppTheme.expenseRose,
            title: 'Gagal memuat data',
            message: money.errorMessage!,
            action: FilledButton.icon(
              onPressed: () => money.loadAll(),
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Muat Ulang'),
            ),
          )
        else if (recentTransactions.isEmpty)
          _StateCard(
            icon: Icons.receipt_long_outlined,
            iconColor: theme.colorScheme.primary,
            title: 'Belum ada catatan transaksi',
            message: 'Tekan Catat untuk menambahkan pemasukan atau pengeluaran pertamamu.',
          )
        else
          Card(
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                for (final (i, tx) in recentTransactions.indexed) ...[
                  if (i > 0) const Divider(indent: 70, endIndent: 14),
                  TransactionTile(
                    transaction: tx,
                    showDate: true,
                    grouped: true,
                    onTap: () => TransactionDetailSheet.show(context, tx),
                  ),
                ],
              ],
            ),
          ),
      ],
    );
    return RefreshIndicator(
      onRefresh: money.loadAll,
      child: LayoutBuilder(
        builder: (context, constraints) => ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            if (constraints.maxWidth >= 800) ...[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: summary),
                  const SizedBox(width: 24),
                  Expanded(child: history),
                ],
              ),
              const SizedBox(height: 22),
              CashflowBarChart(points: money.lastSevenDaysCashflow()),
            ] else ...[
              summary,
              const SizedBox(height: 12),
              history,
            ],
          ],
        ),
      ),
    );
  }
}

class _StateCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String message;
  final Widget? action;

  const _StateCard({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.message,
    this.action,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 34, color: iconColor),
            ),
            const SizedBox(height: 14),
            Text(
              title,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              message,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall,
            ),
            if (action != null) ...[const SizedBox(height: 16), action!],
          ],
        ),
      ),
    );
  }
}

class _BalanceCard extends StatelessWidget {
  final MoneyProvider money;
  const _BalanceCard({required this.money});

  @override
  Widget build(BuildContext context) {
    final hidden = money.hideBalance;
    Widget metric(String label, double value, IconData icon, Color color) =>
        Expanded(
          child: Row(
            children: [
              Icon(icon, size: 20, color: color),
              const SizedBox(width: 6),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        label,
                        style: const TextStyle(
                          color: Color(0xffdce7ff),
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        hidden ? 'Rp ••••' : CurrencyFormatter.formatIdr(value),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(
            color: Color(0x292747b0),
            offset: Offset(0, 9),
            blurRadius: 18,
          ),
        ],
      ),
      child: LakeScene(
        balance: true,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Flexible(
                    child: Text(
                      'Total Saldo Saat Ini',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: .92),
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: hidden ? 'Tampilkan saldo' : 'Sembunyikan saldo',
                    onPressed: money.toggleHideBalance,
                    icon: Icon(
                      hidden
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      color: Colors.white,
                      size: 19,
                    ),
                  ),
                ],
              ),
              FractionallySizedBox(
                widthFactor: .82,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    hidden
                        ? 'Rp •••••••'
                        : CurrencyFormatter.formatIdr(money.totalBalance),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 34,
                      height: 1.15,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -1.2,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                DateFormatter.formatMonthYear(DateTime.now()),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  vertical: 13,
                  horizontal: 12,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xce142e80),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.white24),
                ),
                child: Row(
                  children: [
                    metric(
                      'Pemasukan',
                      money.currentMonthIncome,
                      Icons.south_west_rounded,
                      const Color(0xff64f1c5),
                    ),
                    Container(
                      height: 32,
                      width: 1,
                      color: Colors.white24,
                      margin: const EdgeInsets.symmetric(horizontal: 9),
                    ),
                    metric(
                      'Pengeluaran',
                      money.currentMonthExpense,
                      Icons.north_east_rounded,
                      const Color(0xffffac87),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickActions extends StatelessWidget {
  const _QuickActions();
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    Widget action(
      String label,
      IconData icon,
      Color color,
      VoidCallback onTap,
    ) {
      return Expanded(
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 3),
            child: Column(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: .13),
                    borderRadius: BorderRadius.circular(17),
                  ),
                  child: Icon(icon, color: color, size: 24),
                ),
                const SizedBox(height: 8),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    label,
                    style: theme.textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final dark = theme.brightness == Brightness.dark;
    return Row(
      children: [
        action(
          'Pemasukan',
          Icons.south_west_rounded,
          AppTheme.income(context),
          () => TransactionFormSheet.show(
            context,
            initialType: TransactionType.income,
          ),
        ),
        action(
          'Pengeluaran',
          Icons.north_east_rounded,
          theme.colorScheme.error,
          () => TransactionFormSheet.show(context),
        ),
        action(
          'Anggaran',
          Icons.savings_outlined,
          theme.colorScheme.primary,
          () => BudgetSettingSheet.show(context),
        ),
        action(
          'Kurs',
          Icons.currency_exchange_rounded,
          dark ? const Color(0xffc3a7ff) : const Color(0xff7541c5),
          () => CurrencyConverterSheet.show(context),
        ),
      ],
    );
  }
}

class _BudgetCard extends StatelessWidget {
  const _BudgetCard({required this.money});
  final MoneyProvider money;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ratio = money.budgetUsageRatio;
    final color = money.isOverBudget
        ? theme.colorScheme.error
        : money.isNearBudgetLimit
        ? AppTheme.warningAmber
        : theme.colorScheme.primary;
    final left = money.remainingMonthlyBudget;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => BudgetSettingSheet.show(context),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Anggaran bulan ini',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '${(ratio * 100).toStringAsFixed(0)}%',
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: color,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(
                    Icons.chevron_right_rounded,
                    color: theme.colorScheme.onSurfaceVariant,
                    size: 19,
                  ),
                ],
              ),
              const SizedBox(height: 13),
              TweenAnimationBuilder<double>(
                duration: const Duration(milliseconds: 550),
                curve: Curves.easeOutCubic,
                tween: Tween(begin: 0, end: ratio.clamp(0.0, 1.0)),
                builder: (context, value, _) => LinearProgressIndicator(
                  value: value,
                  minHeight: 9,
                  color: color,
                  borderRadius: BorderRadius.circular(8),
                  backgroundColor: color.withValues(alpha: .12),
                ),
              ),
              const SizedBox(height: 10),
              Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: CurrencyFormatter.formatIdr(
                        money.currentMonthExpense,
                      ),
                      style: TextStyle(
                        color: theme.colorScheme.onSurface,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    TextSpan(
                      text:
                          ' dari ${CurrencyFormatter.formatIdr(money.monthlyBudgetLimit)} terpakai',
                    ),
                  ],
                ),
                style: theme.textTheme.bodySmall,
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(
                    money.isOverBudget || money.isNearBudgetLimit
                        ? Icons.warning_amber_rounded
                        : Icons.lightbulb_outline_rounded,
                    size: 16,
                    color: color,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      left < 0
                          ? 'Melebihi batas ${CurrencyFormatter.formatIdr(-left)}'
                          : left == 0
                          ? 'Anggaran bulan ini sudah habis'
                          : '${money.isNearBudgetLimit ? "Hampir habis. " : ""}Sisa ${CurrencyFormatter.formatIdr(money.recommendedDailySpend)} per hari',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: color,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
