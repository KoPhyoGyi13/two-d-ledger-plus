class EscPosBuilder {
  static List<int> textReceipt({
    required String title,
    required List<String> lines,
    int paperChars = 32,
  }) {
    final bytes = <int>[];

    bytes.addAll([0x1B, 0x40]);
    bytes.addAll([0x1B, 0x61, 0x01]);
    bytes.addAll('$title\n'.codeUnits);
    bytes.addAll(('-' * paperChars).codeUnits);
    bytes.add(0x0A);
    bytes.addAll([0x1B, 0x61, 0x00]);

    for (final line in lines) {
      bytes.addAll(line.codeUnits);
      bytes.add(0x0A);
    }

    bytes.addAll(('-' * paperChars).codeUnits);
    bytes.addAll([0x0A, 0x0A, 0x0A]);
    return bytes;
  }
}
