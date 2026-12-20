import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../models/transaction_model.dart';
import '../../providers/money_provider.dart';

/// Halaman Tong Sampah (Modul f_10_softdelete: Soft Delete, Restore, Permanent Delete).
class TrashScreen extends StatelessWidget {
  const TrashScreen({super.key});

  Future<void> _confirmPermanentDelete(
    BuildContext context,
    TransactionModel tx,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Permanen?'),
        content: Text(
          'Transaksi "${tx.title}" akan dihapus permanen dan tidak bisa dikembalikan.',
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
            child: const Text('Hapus Permanen'),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      await context.read<MoneyProvider>().permanentDeleteTransaction(tx.id);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('"${tx.title}" dihapus permanen.')),
        );
      }
    }
  }

  Future<void> _confirmEmptyTrash(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Kosongkan Tong Sampah?'),
        content: const Text(
          'Semua transaksi di Tong Sampah akan dihapus permanen dan tidak dapat dipulihkan lagi.',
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
            child: const Text('Kosongkan'),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      await context.read<MoneyProvider>().emptyTrash();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Tong Sampah berhasil dikosongkan.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final money = context.watch<MoneyProvider>();
    final trashed = money.trashedTransactions;

    return Scaffold(
      appBar: AppBar(
        title: Text('Tong Sampah (${trashed.length})'),
        actions: [
          if (trashed.isNotEmpty) ...[
            IconButton(
              tooltip: 'Pulihkan Semua',
              onPressed: () async {
                await money.restoreAllTrashed();
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Semua transaksi berhasil dipulihkan.'),
                    ),
                  );
                }
              },
              icon: const Icon(Icons.restore_from_trash_rounded),
            ),
            IconButton(
              tooltip: 'Kosongkan Sampah',
              onPressed: () => _confirmEmptyTrash(context),
              icon: const Icon(
                Icons.delete_forever_rounded,
                color: AppTheme.expenseRose,
              ),
            ),
          ],
        ],
      ),
      body: trashed.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.delete_sweep_outlined,
                      size: 64,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'Tong Sampah Kosong',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Transaksi yang dihapus sementara (soft delete) akan muncul di sini dan masih bisa dipulihkan.',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: trashed.length,
              itemBuilder: (context, index) {
                final tx = trashed[index];
                final category = tx.category;
                final deletedLabel = tx.deletedAt != null
                    ? 'Dihapus ${DateFormatter.formatShortDate(tx.deletedAt!)} • ${DateFormatter.formatTime(tx.deletedAt!)}'
                    : 'Dihapus sementara';

                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 42,
                              height: 42,
                              decoration: BoxDecoration(
                                color: category.color.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(
                                category.icon,
                                color: category.color,
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    tx.title,
                                    style: theme.textTheme.titleSmall?.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    deletedLabel,
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: theme.colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              CurrencyFormatter.formatIdr(
                                tx.amount,
                                withSign: true,
                                isIncome: tx.isIncome,
                              ),
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: tx.isIncome
                                    ? AppTheme.incomeGreen
                                    : AppTheme.expenseRose,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () =>
                                    _confirmPermanentDelete(context, tx),
                                icon: const Icon(
                                  Icons.delete_forever_outlined,
                                  size: 18,
                                ),
                                label: const Text('Hapus Permanen'),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: AppTheme.expenseRose,
                                  side: BorderSide(
                                    color: AppTheme.expenseRose
                                        .withValues(alpha: 0.35),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: FilledButton.icon(
                                onPressed: () async {
                                  await money.restoreTransaction(tx.id);
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          '"${tx.title}" berhasil dipulihkan!',
                                        ),
                                      ),
                                    );
                                  }
                                },
                                icon: const Icon(
                                  Icons.restore_rounded,
                                  size: 18,
                                ),
                                label: const Text('Pulihkan'),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
