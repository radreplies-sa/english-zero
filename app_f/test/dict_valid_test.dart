import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('dict.tsv: 4 columns, no empty fields, no stray whitespace, IPA balanced', () {
    final lines = File('assets/dict.tsv').readAsStringSync().split('\n');
    expect(lines.last, '');
    lines.removeLast();
    expect(lines.length, greaterThan(19000));
    final hidden = RegExp(r'[\u0000-\u0008\u000B-\u001F\u007F\u200B-\u200F\u202A-\u202E\uFEFF]');
    for (var n = 0; n < lines.length; n++) {
      final p = lines[n].split('\t');
      expect(p.length, 4, reason: 'line ${n + 1} columns');
      for (final c in p) {
        expect(c, c.trim(), reason: 'line ${n + 1} whitespace');
        expect(c.contains('  '), isFalse, reason: 'line ${n + 1} double space');
        expect(hidden.hasMatch(c), isFalse, reason: 'line ${n + 1} hidden char');
      }
      expect(p[0].isNotEmpty && p[1].isNotEmpty && p[2].isNotEmpty, isTrue, reason: 'line ${n + 1} empty');
      final ipa = p[3];
      if (ipa.isNotEmpty) {
        expect('/'.allMatches(ipa).length, 2, reason: 'line ${n + 1} IPA slashes');
        expect(ipa.startsWith('/') && ipa.endsWith('/'), isTrue, reason: 'line ${n + 1} IPA ends');
        expect('('.allMatches(ipa).length, ')'.allMatches(ipa).length, reason: 'line ${n + 1} IPA parens');
      }
      expect(RegExp(r' [،؛؟]').hasMatch(p[2]), isFalse, reason: 'line ${n + 1} space before punctuation');
    }
  });
}
