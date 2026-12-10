import 'package:flutter_test/flutter_test.dart';
import 'package:two_d_ledger_plus/parser/message_parser.dart';

void main() {
  group('MessageParser', () {
    final parser = MessageParser();

    test('parses number and amount separated by space', () {
      final result = parser.parse('12 1000');

      expect(result.items, hasLength(1));
      expect(result.items.first.number, '12');
      expect(result.items.first.amount, 1000);
      expect(result.invalidLines, isEmpty);
    });

    test('parses supported separators', () {
      const input = '''
12x1000
21*2000
34=3000
43-4000
56:5000
''';

      final result = parser.parse(input);

      expect(result.items, hasLength(5));
      expect(
        result.items.map((item) => item.number),
        containsAll(['12', '21', '34', '43', '56']),
      );
      expect(result.totalAmount, 15000);
    });

    test('parses Myanmar digits', () {
      final result = parser.parse('၁၂ ၁၀၀၀');

      expect(result.items, hasLength(1));
      expect(result.items.first.number, '12');
      expect(result.items.first.amount, 1000);
    });

    test('parses grouped numbers', () {
      final result = parser.parse('12/21/34 1000');

      expect(result.items, hasLength(3));
      expect(result.totalAmount, 3000);
      expect(
        result.items.map((item) => item.number),
        containsAll(['12', '21', '34']),
      );
    });

    test('parses k amount', () {
      final result = parser.parse('12 1.5k');

      expect(result.items.first.amount, 1500);
    });

    test('parses Myanmar amount units', () {
      final tenThousand = parser.parse('12 2သောင်း');
      final hundredThousand = parser.parse('21 1သိန်း');

      expect(tenThousand.items.first.amount, 20000);
      expect(hundredThousand.items.first.amount, 100000);
    });

    test('merges duplicate numbers', () {
      const input = '''
12 1000
12 2000
''';

      final result = parser.parse(input);

      expect(result.items, hasLength(1));
      expect(result.items.first.number, '12');
      expect(result.items.first.amount, 3000);
    });

    test('keeps duplicate numbers when merge is disabled', () {
      const input = '''
12 1000
12 2000
''';

      final result = parser.parse(
        input,
        mergeDuplicates: false,
      );

      expect(result.items, hasLength(2));
    });

    test('ignores total footer', () {
      const input = '''
12 1000
စုစုပေါင်း 1000
''';

      final result = parser.parse(input);

      expect(result.items, hasLength(1));
      expect(result.invalidLines, isEmpty);
    });

    test('reports invalid text', () {
      final result = parser.parse('not a voucher line');

      expect(result.items, isEmpty);
      expect(result.invalidLines, hasLength(1));
    });
  });
}
