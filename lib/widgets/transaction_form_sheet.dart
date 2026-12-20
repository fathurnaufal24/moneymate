import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/theme/app_theme.dart';
import '../core/utils/formatters.dart';
import '../core/utils/rupiah_input_formatter.dart';
import '../models/category_model.dart';
import '../models/transaction_model.dart';
import '../providers/money_provider.dart';

/// Modal form tambah & edit transaksi (Modul f_05_create).
class TransactionFormSheet extends StatefulWidget {
  final TransactionModel? existing;
  final TransactionType initialType;

  const TransactionFormSheet({
    super.key,
    this.existing,
    this.initialType = TransactionType.expense,
  });

  static Future<bool?> show(
    BuildContext context, {
    TransactionModel? existing,
    TransactionType initialType = TransactionType.expense,
  }) {
    return showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => TransactionFormSheet(
        existing: existing,
        initialType: existing?.type ?? initialType,
      ),
    );
  }

  @override
  State<TransactionFormSheet> createState() => _TransactionFormSheetState();
}

class _TransactionFormSheetState extends State<TransactionFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _amountController;
  late final TextEditingController _noteController;

  late TransactionType _type;
  late String _categoryId;
  late DateTime _selectedDate;
  bool _isSaving = false;

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    _type = existing?.type ?? widget.initialType;
    _categoryId =
        existing?.categoryId ?? CategoryCatalog.forType(_type).first.id;
    _selectedDate = existing?.date ?? DateTime.now();

    _titleController = TextEditingController(text: existing?.title ?? '');
    _amountController = TextEditingController(
      text: existing != null
          ? CurrencyFormatter.groupDigits(existing.amount.round().toString())
          : '',
    );
    _noteController = TextEditingController(text: existing?.note ?? '');
  }

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _onTypeChanged(TransactionType newType) {
    if (_type == newType) return;
    setState(() {
      _type = newType;
      _categoryId = CategoryCatalog.forType(newType).first.id;
    });
  }

  void _addQuickAmount(int delta) {
    final current =
        int.tryParse(_amountController.text.replaceAll('.', '')) ?? 0;
    final next = current + delta;
    _amountController.text = CurrencyFormatter.groupDigits(next.toString());
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _selectedDate = DateTime(
        picked.year,
        picked.month,
        picked.day,
        _selectedDate.hour,
        _selectedDate.minute,
      );
    });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final parsedAmount =
        RupiahInputFormatter.parse(_amountController.text) ?? 0;
    if (parsedAmount <= 0) return;

    setState(() => _isSaving = true);
    try {
      final money = context.read<MoneyProvider>();
      if (_isEditing) {
        final updated = widget.existing!.copyWith(
          title: _titleController.text.trim(),
          amount: parsedAmount,
          type: _type,
          categoryId: _categoryId,
          date: _selectedDate,
          note: _noteController.text.trim(),
        );
        await money.updateTransaction(updated);
      } else {
        await money.addTransaction(
          title: _titleController.text.trim(),
          amount: parsedAmount,
          type: _type,
          categoryId: _categoryId,
          date: _selectedDate,
          note: _noteController.text.trim(),
        );
      }
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menyimpan transaksi: $e'),
          backgroundColor: AppTheme.expenseRose,
        ),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final categories = CategoryCatalog.forType(_type);
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 4, 20, bottomInset + 24),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _isEditing ? 'Edit Transaksi' : 'Catat Transaksi Baru',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 16),
              SegmentedButton<TransactionType>(
                expandedInsets: EdgeInsets.zero,
                showSelectedIcon: false,
                segments: const [
                  ButtonSegment(
                    value: TransactionType.expense,
                    icon: Icon(Icons.arrow_upward_rounded),
                    label: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text('Pengeluaran'),
                    ),
                  ),
                  ButtonSegment(
                    value: TransactionType.income,
                    icon: Icon(Icons.arrow_downward_rounded),
                    label: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text('Pemasukan'),
                    ),
                  ),
                ],
                selected: {_type},
                onSelectionChanged: (selection) {
                  _onTypeChanged(selection.first);
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _amountController,
                textInputAction: TextInputAction.next,
                keyboardType: TextInputType.number,
                inputFormatters: const [RupiahInputFormatter()],
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
                decoration: const InputDecoration(
                  labelText: 'Nominal (Rp)',
                  prefixText: 'Rp ',
                  hintText: '25.000',
                ),
                validator: (val) {
                  final parsed = RupiahInputFormatter.parse(val);
                  if (parsed == null || !parsed.isFinite || parsed <= 0) {
                    return 'Masukkan nominal lebih dari Rp 0';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  for (final preset in const [10000, 25000, 50000, 100000])
                    ActionChip(
                      label: Text('+${preset ~/ 1000}rb'),
                      onPressed: () => _addQuickAmount(preset),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _titleController,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  labelText: 'Judul Transaksi',
                  hintText: _type == TransactionType.expense
                      ? 'Contoh: Makan siang di kantin'
                      : 'Contoh: Uang bulanan dari orang tua',
                ),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'Judul transaksi wajib diisi';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              Text(
                'Kategori',
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: categories.map((cat) {
                  final selected = cat.id == _categoryId;
                  return ChoiceChip(
                    selected: selected,
                    onSelected: (_) => setState(() => _categoryId = cat.id),
                    avatar: Icon(
                      cat.icon,
                      size: 18,
                      color: selected ? theme.colorScheme.primary : cat.color,
                    ),
                    label: Text(cat.label),
                    selectedColor: theme.colorScheme.secondaryContainer,
                    side: selected
                        ? BorderSide(color: theme.colorScheme.primary)
                        : null,
                    labelStyle: TextStyle(
                      color: selected ? theme.colorScheme.primary : null,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
              InkWell(
                onTap: _pickDate,
                borderRadius: BorderRadius.circular(14),
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Tanggal Transaksi',
                    prefixIcon: Icon(Icons.calendar_today_rounded),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          DateFormatter.formatFullDate(_selectedDate),
                        ),
                      ),
                      Text(
                        'Ubah',
                        style: TextStyle(
                          color: theme.colorScheme.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _noteController,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Catatan (Opsional)',
                  hintText: 'Tambahkan keterangan singkat...',
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _isSaving ? null : _submit,
                  icon: _isSaving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Icon(
                          _isEditing ? Icons.save_rounded : Icons.check_rounded,
                        ),
                  label: Text(
                    _isEditing ? 'Simpan Perubahan' : 'Simpan Transaksi',
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
