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
    final file = File(path);
    await file.writeAsString(text);

    await Share.shareXFiles(
      [XFile(path)],
      text: '2D Ledger Plus backup',
    );
  }

  Future<void> restoreFromPickedFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['json'],
    );

    if (result == null || result.files.single.path == null) {
      return;
    }

    final text = await File(result.files.single.path!).readAsString();
    final map = jsonDecode(text) as Map<String, dynamic>;

    final db = await AppDb.instance.database;

    await db.transaction((txn) async {
      await txn.delete('voucher_items');
      await txn.delete('vouchers');
      await txn.delete('payments');
      await txn.delete('customers');

      for (final row in (map['customers'] as List? ?? [])) {
        await txn.insert('customers', Map<String, Object?>.from(row as Map));
      }

      for (final row in (map['vouchers'] as List? ?? [])) {
        await txn.insert('vouchers', Map<String, Object?>.from(row as Map));
      }

      for (final row in (map['voucher_items'] as List? ?? [])) {
        await txn.insert(
            'voucher_items', Map<String, Object?>.from(row as Map));
      }

      for (final row in (map['payments'] as List? ?? [])) {
        await txn.insert('payments', Map<String, Object?>.from(row as Map));
      }
    });
  }
}
