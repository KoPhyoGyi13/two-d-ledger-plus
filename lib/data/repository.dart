import 'package:sqflite/sqflite.dart';
import 'app_db.dart';
import 'models.dart';

class Repository {
  final AppDb _db = AppDb.instance;

  Future<int> addCustomer(Customer c) async =>
      (await _db.database).insert('customers', c.toMap());

  Future<int> updateCustomer(Customer c) async => (await _db.database)
      .update('customers', c.toMap(), where: 'id=?', whereArgs: [c.id]);

  Future<int> deleteCustomer(int id) async =>
      (await _db.database).delete('customers', where: 'id=?', whereArgs: [id]);

  Future<List<Customer>> getCustomers() async {
    final rows = await (await _db.database)
        .query('customers', orderBy: 'name COLLATE NOCASE ASC');
    return rows.map(Customer.fromMap).toList();
  }

  Future<Customer?> getCustomerById(int id) async {
    final rows = await (await _db.database)
        .query('customers', where: 'id=?', whereArgs: [id], limit: 1);
    return rows.isEmpty ? null : Customer.fromMap(rows.first);
  }

  Future<int> createVoucher(
      {required Voucher voucher, required List<VoucherItem> items}) async {
    final db = await _db.database;
    return db.transaction((txn) async {
      final vid = await txn.insert('vouchers', voucher.toMap());
      for (final it in items) {
        await txn.insert(
            'voucher_items',
            VoucherItem(
                    voucherId: vid,
                    number: it.number,
                    amount: it.amount,
                    remark: it.remark)
                .toMap());
      }
      return vid;
    });
  }

  Future<List<Voucher>> getVoucherHistory() async {
    final rows = await (await _db.database)
        .query('vouchers', orderBy: 'created_at DESC, id DESC');
    return rows.map(Voucher.fromMap).toList();
  }

  Future<List<VoucherItem>> getVoucherItems(int voucherId) async {
    final rows = await (await _db.database).query('voucher_items',
        where: 'voucher_id=?', whereArgs: [voucherId], orderBy: 'id ASC');
    return rows.map(VoucherItem.fromMap).toList();
  }

  Future<void> deleteVoucher(int voucherId) async {
    final db = await _db.database;
    await db.transaction((txn) async {
      await txn.delete('voucher_items',
          where: 'voucher_id=?', whereArgs: [voucherId]);
      await txn.delete('vouchers', where: 'id=?', whereArgs: [voucherId]);
    });
  }

  Future<List<LedgerRow>> getLedgerSummary({int? customerId}) async {
    final db = await _db.database;
    final where = customerId == null ? '' : 'WHERE v.customer_id = ?';
    final args = customerId == null ? <Object?>[] : [customerId];
    final rows = await db.rawQuery('''
      SELECT vi.number AS number, SUM(vi.amount) AS total_amount
      FROM voucher_items vi JOIN vouchers v ON v.id = vi.voucher_id
      $where GROUP BY vi.number ORDER BY CAST(vi.number AS INTEGER) ASC''',
        args);
    return rows.map(LedgerRow.fromMap).toList();
  }

  Future<int> getGrandTotal({int? customerId}) async {
    final db = await _db.database;
    final where = customerId == null ? '' : 'WHERE v.customer_id = ?';
    final args = customerId == null ? <Object?>[] : [customerId];
    final rows = await db.rawQuery('''
      SELECT SUM(vi.amount) AS total FROM voucher_items vi
      JOIN vouchers v ON v.id = vi.voucher_id $where''', args);
    return (rows.first['total'] as num?)?.toInt() ?? 0;
  }

  Future<int> addPayment(Payment p) async =>
      (await _db.database).insert('payments', p.toMap());

  Future<int> deletePayment(int id) async =>
      (await _db.database).delete('payments', where: 'id=?', whereArgs: [id]);

  Future<List<Payment>> getPayments(int customerId) async {
    final rows = await (await _db.database).query('payments',
        where: 'customer_id=?',
        whereArgs: [customerId],
        orderBy: 'created_at DESC, id DESC');
    return rows.map(Payment.fromMap).toList();
  }

  Future<List<CustomerBalance>> getCustomerBalances() async {
    final db = await _db.database;
    final rows = await db.rawQuery('''
      SELECT c.id AS customer_id, c.name AS customer_name,
        COALESCE(vt.total,0) AS voucher_total, COALESCE(pt.total,0) AS paid_total
      FROM customers c
      LEFT JOIN (SELECT customer_id, SUM(total_amount) total FROM vouchers GROUP BY customer_id) vt
        ON vt.customer_id = c.id
      LEFT JOIN (SELECT customer_id, SUM(amount) total FROM payments GROUP BY customer_id) pt
        ON pt.customer_id = c.id
      ORDER BY c.name COLLATE NOCASE ASC''');
    return rows.map(CustomerBalance.fromMap).toList();
  }

  Future<CustomerBalance?> getCustomerBalance(int customerId) async {
    final all = await getCustomerBalances();
    for (final b in all) {
      if (b.customerId == customerId) return b;
    }
    return null;
  }
}
