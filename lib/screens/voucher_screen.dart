import 'package:flutter/material.dart';

import '../core/l10n.dart';
import '../core/money.dart';
import '../data/models.dart';
import '../data/repository.dart';
import '../parser/message_parser.dart';
import 'voucher_history_screen.dart';

class VoucherScreen extends StatefulWidget {
  const VoucherScreen({super.key});

  @override
  State<VoucherScreen> createState() => _VoucherScreenState();
}

class _VoucherScreenState extends State<VoucherScreen> {
  final Repository _repo = Repository();
  final MessageParser _parser = MessageParser();
  final TextEditingController _raw = TextEditingController();

  List<Customer> _customers = [];
  Customer? _customer;
  List<ParsedItem> _items = [];
  List<InvalidParsedLine> _invalid = [];
  bool _merge = true;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadCustomers();
  }

  Future<void> _loadCustomers() async {
    final rows = await _repo.getCustomers();

    if (mounted) {
      setState(() {
        _customers = rows;
        _customer = rows.isEmpty ? null : rows.first;
        _loading = false;
      });
    }
  }

  void _parse() {
    final result = _parser.parse(_raw.text, mergeDuplicates: _merge);

    setState(() {
      _items = result.items;
      _invalid = result.invalidLines;
    });
  }

  Future<void> _save() async {
    if (_customer?.id == null || _items.isEmpty) return;

    final total = _items.fold<int>(0, (sum, item) => sum + item.amount);
    final now = DateTime.now();

    await _repo.createVoucher(
      voucher: Voucher(
        customerId: _customer!.id!,
        title: 'Voucher ${now.toIso8601String().substring(0, 16)}',
        totalAmount: total,
        rawText: _raw.text,
        createdAt: now.toIso8601String(),
      ),
      items: _items
          .map(
            (e) => VoucherItem(
              voucherId: 0,
              number: e.number,
              amount: e.amount,
            ),
          )
          .toList(),
    );

    _raw.clear();

    setState(() {
      _items = [];
      _invalid = [];
    });

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Voucher saved')),
      );
    }
  }

  Future<void> _editItem(int index) async {
    final item = _items[index];
    final number = TextEditingController(text: item.number);
    final amount = TextEditingController(text: item.amount.toString());

    final ok = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Edit Item'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: number,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Number'),
              ),
              TextField(
                controller: amount,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Amount'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(L10n.t('cancel')),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(L10n.t('save')),
            ),
          ],
        );
      },
    );

    if (ok != true) return;

    setState(() {
      _items[index] = item.copyWith(
        number: number.text.padLeft(2, '0'),
        amount: Money.parse(amount.text),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final total = _items.fold<int>(0, (sum, item) => sum + item.amount);

    return Scaffold(
      appBar: AppBar(
        title: Text(L10n.t('voucher')),
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const VoucherHistoryScreen()),
              );
            },
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                DropdownButtonFormField<Customer>(
                  value: _customer,
                  items: _customers
                      .map(
                        (c) => DropdownMenuItem(
                          value: c,
                          child: Text(c.name),
                        ),
                      )
                      .toList(),
                  onChanged: (value) => setState(() => _customer = value),
                  decoration: const InputDecoration(labelText: 'Customer'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _raw,
                  minLines: 6,
                  maxLines: 10,
                  decoration: InputDecoration(
                    labelText: L10n.t('voucher'),
                    hintText: '12 1000\n21/34 2k\n၁၂ ၁၀၀၀',
                  ),
                ),
                SwitchListTile(
                  value: _merge,
                  onChanged: (v) => setState(() => _merge = v),
                  title: const Text('Merge duplicate numbers'),
                ),
                FilledButton.icon(
                  onPressed: _parse,
                  icon: const Icon(Icons.auto_fix_high),
                  label: Text(L10n.t('parse')),
                ),
                const SizedBox(height: 12),
                Card(
                  child: ListTile(
                    title: Text('${_items.length} items'),
                    trailing: Text(
                      Money.format(total),
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                ),
                ..._items.asMap().entries.map((entry) {
                  final index = entry.key;
                  final item = entry.value;

                  return Card(
                    child: ListTile(
                      leading: CircleAvatar(child: Text(item.number)),
                      title: Text(Money.format(item.amount)),
                      subtitle: Text(item.rawLine),
                      onTap: () => _editItem(index),
                      trailing: IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => setState(() => _items.removeAt(index)),
                      ),
                    ),
                  );
                }),
                if (_invalid.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Text('Invalid lines',
                      style: Theme.of(context).textTheme.titleMedium),
                  ..._invalid.map(
                    (e) => ListTile(
                      leading: const Icon(Icons.warning_amber),
                      title: Text(e.rawLine),
                      subtitle: Text(e.reason),
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: _items.isEmpty ? null : _save,
                  icon: const Icon(Icons.save),
                  label: Text(L10n.t('saveVoucher')),
                ),
              ],
            ),
    );
  }
}
