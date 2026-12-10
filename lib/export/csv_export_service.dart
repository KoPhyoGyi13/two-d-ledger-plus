import 'dart:io';
import 'package:csv/csv.dart';
import 'package:share_plus/share_plus.dart';

import '../data/repository.dart';

class CsvExportService {
  final Repository _repo = Repository();

  Future<void> shareLedgerCsv() async {
    final rows = await _repo.getLedgerSummary();
    final data = <List<Object?>>[
      ['number', 'amount'],
      ...rows.map((r) => [r.number, r.totalAmount]),
    ];

    final csv = const ListToCsvConverter().convert(data);
    final path = '${Directory.systemTemp.path}/ledger.csv';
    await File(path).writeAsString(csv);

    await Share.shareXFiles(
      [XFile(path)],
      text: '2D Ledger Plus ledger CSV',
    );
  }
}
