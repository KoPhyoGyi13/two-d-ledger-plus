import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:two_d_ledger_plus/data/app_db.dart';
import 'package:two_d_ledger_plus/data/models.dart';
import 'package:two_d_ledger_plus/data/repository.dart';

void main() {
  late Repository repository;

  setUpAll(() {
    sqfliteFfiInit();
  });

  setUp(() async {
    await AppDb.close();

    AppDb.configureForTest(
      factory: databaseFactoryFfi,
      path: inMemoryDatabasePath,
    );

    repository = Repository();
  });

  tearDown(() async {
    await AppDb.close();
  });

  test('creates and reads a customer', () async {
    final id = await repository.addCustomer(
      Customer(
        name: 'Customer A',
        phone: '09123456789',
        note: 'Test',
        createdAt: DateTime(2026, 12, 10).toIso8601String(),
      ),
    );

    final customer = await repository.getCustomerById(id);

    expect(customer, isNotNull);
    expect(customer!.name, 'Customer A');
    expect(customer.phone, '09123456789');
  });

  test('creates voucher and calculates ledger totals', () async {
    final customerId = await repository.addCustomer(
      Customer(
        name: 'Customer A',
        createdAt: DateTime(2026, 12, 10).toIso8601String(),
      ),
    );

    await repository.createVoucher(
      voucher: Voucher(
        customerId: customerId,
        title: 'Test Voucher',
        totalAmount: 3000,
        rawText: '12 1000\n21 2000',
        createdAt: DateTime(2026, 12, 10).toIso8601String(),
      ),
      items: const [
        VoucherItem(
          voucherId: 0,
          number: '12',
          amount: 1000,
        ),
        VoucherItem(
          voucherId: 0,
          number: '21',
          amount: 2000,
        ),
      ],
    );

    final rows = await repository.getLedgerSummary();
    final total = await repository.getGrandTotal();

    expect(rows, hasLength(2));
    expect(total, 3000);
    expect(
      rows.firstWhere((row) => row.number == '12').totalAmount,
      1000,
    );
    expect(
      rows.firstWhere((row) => row.number == '21').totalAmount,
      2000,
    );
  });

  test('calculates customer payment and balance', () async {
    final customerId = await repository.addCustomer(
      Customer(
        name: 'Customer A',
        createdAt: DateTime(2026, 12, 10).toIso8601String(),
      ),
    );

    await repository.createVoucher(
      voucher: Voucher(
        customerId: customerId,
        title: 'Test Voucher',
        totalAmount: 5000,
        createdAt: DateTime(2026, 12, 10).toIso8601String(),
      ),
      items: const [
        VoucherItem(
          voucherId: 0,
          number: '12',
          amount: 5000,
        ),
      ],
    );

    await repository.addPayment(
      Payment(
        customerId: customerId,
        amount: 2000,
        note: 'Partial payment',
        createdAt: DateTime(2026, 12, 10).toIso8601String(),
      ),
    );

    final balance = await repository.getCustomerBalance(customerId);

    expect(balance, isNotNull);
    expect(balance!.voucherTotal, 5000);
    expect(balance.paidTotal, 2000);
    expect(balance.balance, 3000);
  });

  test('deleting a customer cascades vouchers and payments', () async {
    final customerId = await repository.addCustomer(
      Customer(
        name: 'Delete Test',
        createdAt: DateTime(2026, 12, 10).toIso8601String(),
      ),
    );

    await repository.createVoucher(
      voucher: Voucher(
        customerId: customerId,
        title: 'Delete Test Voucher',
        totalAmount: 1000,
        createdAt: DateTime(2026, 12, 10).toIso8601String(),
      ),
      items: const [
        VoucherItem(
          voucherId: 0,
          number: '12',
          amount: 1000,
        ),
      ],
    );

    await repository.addPayment(
      Payment(
        customerId: customerId,
        amount: 500,
        createdAt: DateTime(2026, 12, 10).toIso8601String(),
      ),
    );

    await repository.deleteCustomer(customerId);

    expect(await repository.getCustomerById(customerId), isNull);
    expect(await repository.getGrandTotal(), 0);
    expect(await repository.getPayments(customerId), isEmpty);
  });
}
