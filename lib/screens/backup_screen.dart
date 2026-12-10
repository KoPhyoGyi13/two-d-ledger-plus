import 'package:flutter/material.dart';

import '../backup/backup_service.dart';
import '../export/csv_export_service.dart';

class BackupScreen extends StatefulWidget {
  const BackupScreen({super.key});

  @override
  State<BackupScreen> createState() => _BackupScreenState();
}

class _BackupScreenState extends State<BackupScreen> {
  final BackupService _backup = BackupService();
  final CsvExportService _csv = CsvExportService();

  bool _busy = false;

  Future<void> _run(Future<void> Function() action, String done) async {
    setState(() => _busy = true);

    try {
      await action();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(done)),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString())),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Backup / Export'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: ListTile(
              leading: const Icon(Icons.backup_outlined),
              title: const Text('Share JSON Backup'),
              subtitle: const Text('Keep backup files private.'),
              onTap: _busy
                  ? null
                  : () => _run(_backup.shareBackup, 'Backup shared'),
            ),
          ),
          Card(
            child: ListTile(
              leading: const Icon(Icons.restore),
              title: const Text('Restore JSON Backup'),
              subtitle: const Text('Current local data will be replaced.'),
              onTap: _busy
                  ? null
                  : () =>
                      _run(_backup.restoreFromPickedFile, 'Backup restored'),
            ),
          ),
          Card(
            child: ListTile(
              leading: const Icon(Icons.table_chart_outlined),
              title: const Text('Share Ledger CSV'),
              onTap:
                  _busy ? null : () => _run(_csv.shareLedgerCsv, 'CSV shared'),
            ),
          ),
          if (_busy)
            const Padding(
              padding: EdgeInsets.all(16),
              child: Center(child: CircularProgressIndicator()),
            ),
        ],
      ),
    );
  }
}
