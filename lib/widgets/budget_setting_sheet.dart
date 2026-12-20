import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/utils/formatters.dart';
import '../core/utils/rupiah_input_formatter.dart';
import '../providers/money_provider.dart';

/// Modal pengaturan batas anggaran bulanan mahasiswa.
class BudgetSettingSheet extends StatefulWidget {
  const BudgetSettingSheet({super.key});

  static Future<bool?> show(BuildContext context) {
    return showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => const BudgetSettingSheet(),
    );
  }

  @override
  State<BudgetSettingSheet> createState() => _BudgetSettingSheetState();
}

class _BudgetSettingSheetState extends State<BudgetSettingSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _limitController;
  late double _warningPercent;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final current = context.read<MoneyProvider>().currentBudget;
    _limitController = TextEditingController(
      text: CurrencyFormatter.groupDigits(
        current.monthlyLimit.round().toString(),
      ),
    );
    _warningPercent = current.warningThresholdPercent.toDouble();
  }

  @override
  void dispose() {
    _limitController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final limit = RupiahInputFormatter.parse(_limitController.text) ?? 0;

    setState(() => _isSaving = true);
    try {
      await context.read<MoneyProvider>().saveMonthlyBudget(
        monthlyLimit: limit,
        warningThresholdPercent: _warningPercent.round(),
      );
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(20, 4, 20, bottomInset + 24),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Atur Anggaran Bulanan',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Periode ${DateFormatter.formatMonthYear(DateTime.now())}',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _limitController,
              onChanged: (_) => setState(() {}),
              keyboardType: TextInputType.number,
              inputFormatters: const [RupiahInputFormatter()],
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
              ),
              decoration: const InputDecoration(
                labelText: 'Batas Pengeluaran Bulanan',
                prefixText: 'Rp ',
              ),
              validator: (val) {
                final parsed = RupiahInputFormatter.parse(val);
                if (parsed == null || !parsed.isFinite || parsed < 50000) {
                  return 'Minimal anggaran Rp 50.000';
                }
                return null;
              },
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                for (final preset in const [1000000, 1500000, 2000000, 3000000])
                  ChoiceChip(
                    label: Text(CurrencyFormatter.formatCompactIdr(preset)),
                    selected:
                        RupiahInputFormatter.parse(_limitController.text) ==
                        preset,
                    onSelected: (_) {
                      setState(
                        () => _limitController.text =
                            CurrencyFormatter.groupDigits(preset.toString()),
                      );
                    },
                  ),
              ],
            ),
            const SizedBox(height: 18),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    'Ingatkan saat terpakai',
                    style: theme.textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Text(
                  '${_warningPercent.round()}%',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: theme.colorScheme.primary,
                  ),
                ),
              ],
            ),
            Slider(
              value: _warningPercent,
              min: 50,
              max: 95,
              divisions: 9,
              label: '${_warningPercent.round()}%',
              onChanged: (value) => setState(() => _warningPercent = value),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _isSaving ? null : _save,
                icon: _isSaving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.savings_rounded),
                label: const Text('Simpan Anggaran'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
