import 'package:flutter/material.dart';

import '../core/money.dart';
import '../data/models.dart';
import '../data/repository.dart';

class VoucherHistoryScreen extends StatefulWidget {
  const VoucherHistoryScreen({super.key});

  @override
  State<VoucherHistoryScreen> createState() => _VoucherHistoryScreenState();
}

class _VoucherHistoryScreenState extends State<VoucherHistoryScreen> {
  final Repository _repo = Repository();
  List<Voucher> _rows = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  Future<void> _reload() async {
    final rows = await _repo.getVoucherHistory();

    if (mounted) {
      setState(() {
        _rows = rows;
        _loading = false;
      });
    }
  }

  Future<void> _showDetail(Voucher v) async {
    final customer = await _repo.getCustomerById(v.customerId);
    final items = await _repo.getVoucherItems(v.id!);

    if (!mounted) return;

    await showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (_) {
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(v.title, style: Theme.of(context).textTheme.titleLarge),
            Text(customer?.name ?? 'Unknown customer'),
            const SizedBox(height: 12),
            ...items.map(
              (i) => ListTile(
                leading: CircleAvatar(child: Text(i.number)),
                title: Text(Money.format(i.amount)),
              ),
            ),
            const Divider(),
            ListTile(
              title: const Text('Total'),
              trailing: Text(Money.format(v.totalAmount)),
            ),
            FilledButton.icon(
              onPressed: () async {
                await _repo.deleteVoucher(v.id!);
                if (mounted) Navigator.pop(context);
                await _reload();
              },
              icon: const Icon(Icons.delete),
              label: const Text('Delete Voucher'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Voucher History'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _reload,
              child: ListView.builder(
                padding: const EdgeInsets.all(12),
                itemCount: _rows.length,
                itemBuilder: (context, index) {
                  final v = _rows[index];

                  return Card(
                    child: ListTile(
                      title: Text(v.title),
                      subtitle: Text(v.createdAt),
                      trailing: Text(Money.format(v.totalAmount)),
                      onTap: () => _showDetail(v),
                    ),
                  );
                },
              ),
            ),
    );
  }
}
