class Customer {
  final int? id;
  final String name;
  final String phone;
  final String note;
  final String createdAt;
  const Customer(
      {this.id,
      required this.name,
      this.phone = '',
      this.note = '',
      required this.createdAt});

  Map<String, Object?> toMap() => {
        'id': id,
        'name': name,
        'phone': phone,
        'note': note,
        'created_at': createdAt
      };

  factory Customer.fromMap(Map<String, Object?> m) => Customer(
        id: m['id'] as int?,
        name: m['name'] as String,
        phone: (m['phone'] as String?) ?? '',
        note: (m['note'] as String?) ?? '',
        createdAt: m['created_at'] as String,
      );
}

class Voucher {
  final int? id;
  final int customerId;
  final String title;
  final int totalAmount;
  final String rawText;
  final String createdAt;
  const Voucher(
      {this.id,
      required this.customerId,
      required this.title,
      this.totalAmount = 0,
      this.rawText = '',
      required this.createdAt});

  Map<String, Object?> toMap() => {
        'id': id,
        'customer_id': customerId,
        'title': title,
        'total_amount': totalAmount,
        'raw_text': rawText,
        'created_at': createdAt,
      };

  factory Voucher.fromMap(Map<String, Object?> m) => Voucher(
        id: m['id'] as int?,
        customerId: (m['customer_id'] as num).toInt(),
        title: m['title'] as String,
        totalAmount: (m['total_amount'] as num?)?.toInt() ?? 0,
        rawText: (m['raw_text'] as String?) ?? '',
        createdAt: m['created_at'] as String,
      );
}

class VoucherItem {
  final int? id;
  final int voucherId;
  final String number;
  final int amount;
  final String remark;
  const VoucherItem(
      {this.id,
      required this.voucherId,
      required this.number,
      required this.amount,
      this.remark = ''});

  Map<String, Object?> toMap() => {
        'id': id,
        'voucher_id': voucherId,
        'number': number,
        'amount': amount,
        'remark': remark
      };

  factory VoucherItem.fromMap(Map<String, Object?> m) => VoucherItem(
        id: m['id'] as int?,
        voucherId: (m['voucher_id'] as num).toInt(),
        number: m['number'] as String,
        amount: (m['amount'] as num).toInt(),
        remark: (m['remark'] as String?) ?? '',
      );
}

class Payment {
  final int? id;
  final int customerId;
  final int amount;
  final String note;
  final String createdAt;
  const Payment(
      {this.id,
      required this.customerId,
      required this.amount,
      this.note = '',
      required this.createdAt});

  Map<String, Object?> toMap() => {
        'id': id,
        'customer_id': customerId,
        'amount': amount,
        'note': note,
        'created_at': createdAt
      };

  factory Payment.fromMap(Map<String, Object?> m) => Payment(
        id: m['id'] as int?,
        customerId: (m['customer_id'] as num).toInt(),
        amount: (m['amount'] as num).toInt(),
        note: (m['note'] as String?) ?? '',
        createdAt: m['created_at'] as String,
      );
}

class LedgerRow {
  final String number;
  final int totalAmount;
  const LedgerRow({required this.number, required this.totalAmount});
  factory LedgerRow.fromMap(Map<String, Object?> m) => LedgerRow(
        number: m['number'] as String,
        totalAmount: (m['total_amount'] as num?)?.toInt() ?? 0,
      );
}

class CustomerBalance {
  final int customerId;
  final String customerName;
  final int voucherTotal;
  final int paidTotal;
  const CustomerBalance(
      {required this.customerId,
      required this.customerName,
      required this.voucherTotal,
      required this.paidTotal});
  int get balance => voucherTotal - paidTotal;
  factory CustomerBalance.fromMap(Map<String, Object?> m) => CustomerBalance(
        customerId: (m['customer_id'] as num).toInt(),
        customerName: m['customer_name']?.toString() ?? '',
        voucherTotal: (m['voucher_total'] as num?)?.toInt() ?? 0,
        paidTotal: (m['paid_total'] as num?)?.toInt() ?? 0,
      );
}
