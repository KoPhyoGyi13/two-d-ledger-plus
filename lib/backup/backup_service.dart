import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:share_plus/share_plus.dart';

import '../data/app_db.dart';

class BackupService {
  Future<Map<String, dynamic>> exportJsonMap() async {
    final db = await AppDb.instance.database;

    return {
      'version': 1,
      'created_at': DateTime.now().toIso8601String(),
      'customers': await db.query('customers'),
      'vouchers': await db.query('vouchers'),
      'voucher_items': await db.query('voucher_items'),
      'payments': await db.query('payments'),
    };
  }

  Future<void> shareBackup() async {
    final map = await exportJsonMap();
    final text = const JsonEncoder.withIndent('  ').convert(map);
    final path = '${Directory.systemTemp.path}/two_d_ledger_plus_backup.json';

    await File(path).writeAsString(text);

    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(path)],
        text: '2D Ledger Plus backup',
      ),
    );
  }

  Future<void> restoreFromPickedFile() async {
    final dynamic result = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['json'],
    );

    if (result == null) return;

    final List<dynamic> files =
        result is List ? result : (result.files as List<dynamic>);

    if (files.isEmpty) return;

    final String? selectedPath = files.first.path as String?;
    if (selectedPath == null) return;

    final text = await File(selectedPath).readAsString();
    final decoded = jsonDecode(text);

    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Invalid backup file');
    }

    final db = await AppDb.instance.database;

    await db.transaction((txn) async {
      await txn.delete('voucher_items');
      await txn.delete('vouchers');
      await txn.delete('payments');
      await txn.delete('customers');

      for (final table in const [
        'customers',
        'vouchers',
        'voucher_items',
        'payments',
      ]) {
        for (final row in decoded[table] as List? ?? const []) {
          await txn.insert(table, Map<String, Object?>.from(row as Map));
        }
      }
    });
  }
}
