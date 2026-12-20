import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../models/category_model.dart';
import '../../models/transaction_model.dart';
import '../../providers/money_provider.dart';
import '../../widgets/transaction_detail_sheet.dart';
import '../../widgets/transaction_tile.dart';
import '../trash/trash_screen.dart';

/// Halaman Riwayat Transaksi dengan pencarian, filter, grouping tanggal,
/// serta aksi swipe-to-soft-delete (Modul f_04_database, f_05_create, f_10_softdelete).
class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({super.key});

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  final TextEditingController _searchController = TextEditingController();
  TransactionType? _typeFilter;
  String? _categoryFilter;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final money = context.watch<MoneyProvider>();

    final filtered = money.filterTransactions(
      query: _searchController.text,
      typeFilter: _typeFilter,
      categoryId: _categoryFilter,
    );

    final availableCategories = _typeFilter == null
        ? CategoryCatalog.all
        : CategoryCatalog.forType(_typeFilter!);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _searchController,
                      decoration: InputDecoration(
                        hintText: 'Cari transaksi atau kategori...',
                        prefixIcon: const Icon(Icons.search_rounded),
                        suffixIcon: _searchController.text.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear_rounded),
                                onPressed: () {
                                  _searchController.clear();
                                  setState(() {});
                                },
                              )
                            : null,
                      ),
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filledTonal(
                    tooltip: 'Tong Sampah',
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const TrashScreen(),
                        ),
                      );
                    },
                    icon: Badge(
                      isLabelVisible: money.trashCount > 0,
                      label: Text('${money.trashCount}'),
                      child: const Icon(Icons.delete_outline_rounded),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  for (final type in [null, ...TransactionType.values])
                    Expanded(
                      flex: type == null ? 7 : 11,
                      child: Padding(
                        padding: const EdgeInsets.only(right: 4),
                        child: ChoiceChip(
                          padding: EdgeInsets.zero,
                          labelPadding: const EdgeInsets.symmetric(
                            horizontal: 6,
                          ),
                          label: Center(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(type?.label ?? 'Semua'),
                            ),
                          ),
                          selected: _typeFilter == type,
                          onSelected: (active) => setState(() {
                            _typeFilter = active ? type : null;
                            _categoryFilter = null;
                          }),
                        ),
                      ),
                    ),
                  PopupMenuButton<String>(
                    tooltip: 'Filter Kategori',
                    onSelected: (catId) {
                      setState(() {
                        _categoryFilter = catId == 'ALL' ? null : catId;
                      });
                    },
                    itemBuilder: (context) => [
                      const PopupMenuItem(
                        value: 'ALL',
                        child: Text('Semua Kategori'),
                      ),
                      ...availableCategories.map(
                        (cat) => PopupMenuItem(
                          value: cat.id,
                          child: Row(
                            children: [
                              Icon(cat.icon, size: 18, color: cat.color),
                              const SizedBox(width: 8),
                              Text(cat.label),
                            ],
                          ),
                        ),
                      ),
                    ],
                    icon: Badge(
                      isLabelVisible: _categoryFilter != null,
                      child: const Icon(Icons.tune_rounded),
                    ),
                  ),
                ],
              ),
              if (_categoryFilter != null)
                Align(
                  alignment: Alignment.centerLeft,
                  child: InputChip(
                    label: Text(
                      availableCategories
                          .firstWhere((c) => c.id == _categoryFilter)
                          .label,
                    ),
                    onDeleted: () => setState(() => _categoryFilter = null),
                  ),
                ),
            ],
          ),
        ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: () => money.loadAll(),
            child: filtered.isEmpty
                ? ListView(
                    children: [
                      const SizedBox(height: 80),
                      Icon(
                        Icons.search_off_rounded,
                        size: 56,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(height: 12),
                      Center(
                        child: Text(
                          'Tidak ada transaksi yang cocok',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Center(
                        child: Text(
                          'Coba ubah filter atau tambah catatan baru.',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
                  )
                : _GroupedTransactionList(transactions: filtered),
          ),
        ),
      ],
    );
  }
}

class _GroupedTransactionList extends StatelessWidget {
  final List<TransactionModel> transactions;

  const _GroupedTransactionList({required this.transactions});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final grouped = <String, List<TransactionModel>>{};

    for (final tx in transactions) {
      final key = DateFormatter.formatGroupHeader(tx.date);
      grouped.putIfAbsent(key, () => []).add(tx);
    }

    final entries = grouped.entries.toList();

    return ListView.builder(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
      itemCount: entries.length,
      itemBuilder: (context, groupIndex) {
        final group = entries[groupIndex];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(
                group.key,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            ...group.value.map((tx) {
              return Dismissible(
                key: ValueKey(tx.id),
                direction: DismissDirection.endToStart,
                background: Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  alignment: Alignment.centerRight,
                  decoration: BoxDecoration(
                    color: AppTheme.expenseRose,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Tong Sampah',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(width: 8),
                      Icon(Icons.delete_outline_rounded, color: Colors.white),
                    ],
                  ),
                ),
                onDismissed: (_) async {
                  final money = context.read<MoneyProvider>();
                  final messenger = ScaffoldMessenger.of(context);
                  await money.softDeleteTransaction(tx.id);
                  messenger.showSnackBar(
                    SnackBar(
                      content: Text('"${tx.title}" dipindahkan ke Tong Sampah'),
                      action: SnackBarAction(
                        label: 'Urungkan',
                        onPressed: () => money.restoreTransaction(tx.id),
                      ),
                    ),
                  );
                },
                child: TransactionTile(
                  transaction: tx,
                  onTap: () => TransactionDetailSheet.show(context, tx),
                ),
              );
            }),
          ],
        );
      },
    );
  }
}
