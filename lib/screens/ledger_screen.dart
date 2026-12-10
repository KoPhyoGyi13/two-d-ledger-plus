import 'package:flutter/material.dart';

import '../core/l10n.dart';
import '../core/money.dart';
import '../data/models.dart';
import '../data/repository.dart';

class LedgerScreen extends StatefulWidget {
  const LedgerScreen({super.key});

  @override
  State<LedgerScreen> createState() => _LedgerScreenState();
}

class _LedgerScreenState extends State<LedgerScreen> {
  final Repository _repo = Repository();

  List<LedgerRow> _rows = [];
  int _total = 0;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  Future<void> _reload() async {
    final rows = await _repo.getLedgerSummary();
    final total = await _repo.getGrandTotal();

    if (mounted) {
      setState(() {
        _rows = rows;
        _total = total;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(L10n.t('ledger')),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _reload,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Card(
                    child: ListTile(
                      title: Text(L10n.t('total')),
                      trailing: Text(
                        Money.format(_total),
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ),
                  ),
                  ..._rows.map(
                    (row) => Card(
                      child: ListTile(
                        leading: CircleAvatar(child: Text(row.number)),
                        trailing: Text(Money.format(row.totalAmount)),
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
