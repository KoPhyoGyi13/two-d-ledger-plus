import 'package:flutter/material.dart';

import '../core/l10n.dart';
import '../data/models.dart';
import '../data/repository.dart';
import '../widgets/empty_state.dart';

class CustomersScreen extends StatefulWidget {
  const CustomersScreen({super.key});

  @override
  State<CustomersScreen> createState() => _CustomersScreenState();
}

class _CustomersScreenState extends State<CustomersScreen> {
  final Repository _repo = Repository();

  List<Customer> _customers = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  Future<void> _reload() async {
    final rows = await _repo.getCustomers();

    if (mounted) {
      setState(() {
        _customers = rows;
        _loading = false;
      });
    }
  }

  Future<void> _openForm([Customer? customer]) async {
    final name = TextEditingController(text: customer?.name ?? '');
    final phone = TextEditingController(text: customer?.phone ?? '');
    final note = TextEditingController(text: customer?.note ?? '');

    final ok = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title:
              Text(customer == null ? L10n.t('addCustomer') : 'Edit Customer'),
          content: SingleChildScrollView(
            child: Column(
              children: [
                TextField(
                  controller: name,
                  decoration: InputDecoration(labelText: L10n.t('name')),
                ),
                TextField(
                  controller: phone,
                  decoration: InputDecoration(labelText: L10n.t('phone')),
                ),
                TextField(
                  controller: note,
                  decoration: InputDecoration(labelText: L10n.t('note')),
                ),
              ],
            ),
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

    if (ok != true || name.text.trim().isEmpty) return;

    if (customer == null) {
      await _repo.addCustomer(
        Customer(
          name: name.text.trim(),
          phone: phone.text.trim(),
          note: note.text.trim(),
          createdAt: DateTime.now().toIso8601String(),
        ),
      );
    } else {
      await _repo.updateCustomer(
        Customer(
          id: customer.id,
          name: name.text.trim(),
          phone: phone.text.trim(),
          note: note.text.trim(),
          createdAt: customer.createdAt,
        ),
      );
    }

    await _reload();
  }

  Future<void> _delete(Customer c) async {
    if (c.id == null) return;

    await _repo.deleteCustomer(c.id!);
    await _reload();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(L10n.t('customers')),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openForm(),
        child: const Icon(Icons.add),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _customers.isEmpty
              ? EmptyState(
                  icon: Icons.people_outline,
                  title: L10n.t('noData'),
                  message: 'Create your first customer.',
                  buttonText: L10n.t('addCustomer'),
                  onPressed: () => _openForm(),
                )
              : RefreshIndicator(
                  onRefresh: _reload,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: _customers.length,
                    itemBuilder: (context, index) {
                      final c = _customers[index];

                      return Card(
                        child: ListTile(
                          leading:
                              const CircleAvatar(child: Icon(Icons.person)),
                          title: Text(c.name),
                          subtitle: Text(
                            [
                              if (c.phone.isNotEmpty) c.phone,
                              if (c.note.isNotEmpty) c.note,
                            ].join(' • '),
                          ),
                          onTap: () => _openForm(c),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete_outline),
                            onPressed: () => _delete(c),
                          ),
                        ),
                      );
                    },
                  ),
                ),
    );
  }
}
