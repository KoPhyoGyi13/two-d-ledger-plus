class ParsedItem {
  final String number;
  final int amount;
  final String rawLine;

  const ParsedItem({
    required this.number,
    required this.amount,
    required this.rawLine,
  });

  ParsedItem copyWith({
    String? number,
    int? amount,
    String? rawLine,
  }) {
    return ParsedItem(
      number: number ?? this.number,
      amount: amount ?? this.amount,
      rawLine: rawLine ?? this.rawLine,
    );
  }
}

class InvalidParsedLine {
  final String rawLine;
  final String reason;

  const InvalidParsedLine({
    required this.rawLine,
    required this.reason,
  });
}

class ParseResult {
  final List<ParsedItem> items;
  final List<InvalidParsedLine> invalidLines;

  const ParseResult({
    required this.items,
    required this.invalidLines,
  });

  int get totalAmount {
    return items.fold<int>(0, (total, item) => total + item.amount);
  }
}

class MessageParser {
  static const Map<String, String> _myDigits = {
    '၀': '0',
    '၁': '1',
    '၂': '2',
    '၃': '3',
    '၄': '4',
    '၅': '5',
    '၆': '6',
    '၇': '7',
    '၈': '8',
    '၉': '9',
  };

  ParseResult parse(
    String raw, {
    bool mergeDuplicates = true,
  }) {
    final items = <ParsedItem>[];
    final invalid = <InvalidParsedLine>[];

    for (final originalLine in raw.split(RegExp(r'\r?\n'))) {
      final line = _normalize(originalLine).trim();

      if (line.isEmpty || _isIgnored(line)) {
        continue;
      }

      final parsed = _parseLine(line, originalLine);

      if (parsed.isEmpty) {
        invalid.add(
          InvalidParsedLine(
            rawLine: originalLine,
            reason: 'Cannot parse number and amount',
          ),
        );
      } else {
        items.addAll(parsed);
      }
    }

    if (!mergeDuplicates) {
      return ParseResult(items: items, invalidLines: invalid);
    }

    final byNumber = <String, ParsedItem>{};

    for (final item in items) {
      final existing = byNumber[item.number];

      if (existing == null) {
        byNumber[item.number] = item;
      } else {
        byNumber[item.number] = ParsedItem(
          number: item.number,
          amount: existing.amount + item.amount,
          rawLine: '${existing.rawLine}\n${item.rawLine}',
        );
      }
    }

    final merged = byNumber.values.toList()
      ..sort((a, b) => int.parse(a.number).compareTo(int.parse(b.number)));

    return ParseResult(items: merged, invalidLines: invalid);
  }

  List<ParsedItem> _parseLine(String line, String originalLine) {
    final amountMatch = RegExp(
      r'([0-9]+(?:\.[0-9]+)?\s*(?:k|သောင်း|သိန်း)?)\s*$',
      caseSensitive: false,
    ).firstMatch(line);

    if (amountMatch == null) return [];

    final amount = _parseAmount(amountMatch.group(1)!);

    if (amount <= 0) return [];

    final prefix = line.substring(0, amountMatch.start);

    final numberMatches = RegExp(r'[0-9]{1,2}').allMatches(prefix).toList();

    if (numberMatches.isEmpty) return [];

    return numberMatches.map((m) {
      return ParsedItem(
        number: _padNumber(m.group(0)!),
        amount: amount,
        rawLine: originalLine,
      );
    }).toList();
  }

  String _normalize(String value) {
    var out = value;

    _myDigits.forEach((my, en) {
      out = out.replaceAll(my, en);
    });

    out = out.replaceAll(',', '/');
    out = out.replaceAll('×', 'x');
    out = out.replaceAll('X', 'x');
    out = out.replaceAll(RegExp(r'\s+'), ' ');

    return out;
  }

  bool _isIgnored(String line) {
    final lower = line.toLowerCase();

    return lower.contains('total') ||
        lower.contains('date') ||
        lower.contains('စုစုပေါင်း') ||
        lower.contains('ပေါင်း') ||
        lower.contains('ရက်စွဲ');
  }

  String _padNumber(String value) {
    final n = int.tryParse(value) ?? 0;
    return n.toString().padLeft(2, '0');
  }

  int _parseAmount(String raw) {
    final value = raw.trim().toLowerCase();

    if (value.endsWith('သိန်း')) {
      final n = double.tryParse(value.replaceAll('သိန်း', '').trim()) ?? 0;
      return (n * 100000).round();
    }

    if (value.endsWith('သောင်း')) {
      final n = double.tryParse(value.replaceAll('သောင်း', '').trim()) ?? 0;
      return (n * 10000).round();
    }

    if (value.endsWith('k')) {
      final n = double.tryParse(value.replaceAll('k', '').trim()) ?? 0;
      return (n * 1000).round();
    }

    return double.tryParse(value)?.round() ?? 0;
  }
}
