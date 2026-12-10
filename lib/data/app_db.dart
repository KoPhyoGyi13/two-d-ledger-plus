import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class AppDb {
  AppDb._();
  static final AppDb instance = AppDb._();

  static Database? _db;
  static DatabaseFactory? _factoryOverride;
  static String? _pathOverride;

  static void configureForTest(
      {required DatabaseFactory factory, required String path}) {
    _factoryOverride = factory;
    _pathOverride = path;
    _db = null;
  }

  static Future<void> close() async {
    final d = _db;
    _db = null;
    if (d != null && d.isOpen) await d.close();
  }

  Future<Database> get database async {
    _db ??= await _open();
    return _db!;
  }

  Future<Database> _open() async {
    final factory = _factoryOverride ?? databaseFactory;
    final path =
        _pathOverride ?? join(await getDatabasesPath(), 'two_d_ledger_plus.db');
    return factory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: 1,
        onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
        onCreate: _create,
      ),
    );
  }

  Future<void> _create(Database db, int v) async {
    await db.execute('''
      CREATE TABLE customers(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL, phone TEXT NOT NULL DEFAULT '',
        note TEXT NOT NULL DEFAULT '', created_at TEXT NOT NULL)''');
    await db.execute('''
      CREATE TABLE vouchers(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        customer_id INTEGER NOT NULL, title TEXT NOT NULL,
        total_amount INTEGER NOT NULL DEFAULT 0, raw_text TEXT NOT NULL DEFAULT '',
        created_at TEXT NOT NULL,
        FOREIGN KEY(customer_id) REFERENCES customers(id) ON DELETE CASCADE)''');
    await db.execute('''
      CREATE TABLE voucher_items(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        voucher_id INTEGER NOT NULL, number TEXT NOT NULL,
        amount INTEGER NOT NULL DEFAULT 0, remark TEXT NOT NULL DEFAULT '',
        FOREIGN KEY(voucher_id) REFERENCES vouchers(id) ON DELETE CASCADE)''');
    await db.execute('''
      CREATE TABLE payments(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        customer_id INTEGER NOT NULL, amount INTEGER NOT NULL DEFAULT 0,
        note TEXT NOT NULL DEFAULT '', created_at TEXT NOT NULL,
        FOREIGN KEY(customer_id) REFERENCES customers(id) ON DELETE CASCADE)''');
    await db.execute('CREATE INDEX idx_v_cust ON vouchers(customer_id)');
    await db.execute('CREATE INDEX idx_i_v ON voucher_items(voucher_id)');
    await db.execute('CREATE INDEX idx_i_num ON voucher_items(number)');
    await db.execute('CREATE INDEX idx_p_cust ON payments(customer_id)');
  }
}
