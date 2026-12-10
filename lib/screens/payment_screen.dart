import 'package:flutter/material.dart';

import '../core/money.dart';
import '../data/models.dart';
import '../data/repository.dart';

class PaymentScreen extends StatefulWidget {
  const PaymentScreen({super.key});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  final Repository _repo = Repository();
  final TextEditingController _amount = TextEditingController();
  final TextEditingController _note = TextEditingController();

  List<Customer> _customers = [];
  Customer? _customer;
  List<Payment> _payments = [];
  CustomerBalance? _balance;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final customers = await _repo.getCustomers();

    _customer ??= customers.isEmpty ? null : customers.first;

    final payments = _customer?.id == null
        ? <Payment>[]
        : await _repo.getPayments(_customer!.id!);
    final balance = _customer?.id == null
        ? null
        : await _repo.getCustomerBalance(_customer!.id!);

    if (mounted) {
      setState(() {
        _customers = customers;
        _payments = payments;
        _balance = balance;
        _loading = false;
      });
    }
  }

  Future<void> _add() async {
    if (_customer?.id == null) return;

    final value = Money.parse(_amount.text);
    if (value <= 0) return;

    await _repo.addPayment(
      Payment(
        customerId: _customer!.id!,
        amount: value,
        note: _note.text.trim(),
        createdAt: DateTime.now().toIso8601String(),
      ),
    );

    _amount.clear();
    _note.clear();
    await _load();
  }

  Future<void> _delete(Payment p) async {
    if (p.id == null) return;
    await _repo.deletePayment(p.id!);
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    final balance = _balance;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Payments'),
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
                  onChanged: (value) async {
                    setState(() => _customer = value);
                    await _load();
                  },
                  decoration: const InputDecoration(labelText: 'Customer'),
                ),
                if (balance != null) ...[
                  const SizedBox(height: 12),
                  Card(
                    child: Column(
                      children: [
                        ListTile(
                          title: const Text('Voucher Total'),
                          trailing: Text(Money.format(balance.voucherTotal)),
                        ),
                        ListTile(
                          title: const Text('Paid Total'),
                          trailing: Text(Money.format(balance.paidTotal)),
                        ),
                        ListTile(
                          title: const Text('Balance'),
                          trailing: Text(Money.format(balance.balance)),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                TextField(
                  controller: _amount,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Amount'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _note,
                  decoration: const InputDecoration(labelText: 'Note'),
                ),
                const SizedBox(height: 8),
                FilledButton.icon(
                  onPressed: _add,
                  icon: const Icon(Icons.add),
                  label: const Text('Add Payment'),
                ),
                const SizedBox(height: 12),
                ..._payments.map(
                  (p) => Card(
                    child: ListTile(
                      title: Text(Money.format(p.amount)),
                      subtitle: Text('${p.note}\n${p.createdAt}'),
                      isThreeLine: true,
                      trailing: IconButton(
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () => _delete(p),
                      ),
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
