import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'package:flutter_test/flutter_test.dart';
import 'package:english_zero/core/exercises.dart';
import 'package:english_zero/core/models.dart';
import 'package:english_zero/services/speech.dart';

void main() {
  test('speakScore is order aware', () {
    final same = speakScore('i like green tea', 'i like green tea');
    final shuffled = speakScore('i like green tea', 'tea green like i');
    expect(same, 100);
    expect(shuffled < same, true);
  });

  test('exercises carry why and a distinct alt', () {
    final words = [
      for (var i = 0; i < 12; i++) Word('word$i', 'كلمة$i', 'Example $i.', '')
    ];
    final f = ExerciseFactory(words, const [], rnd: Random(1));
    final e = f.mcqEnAr(words[0], '');
    expect(e.why != null && e.why!.isNotEmpty, true);
    expect(e.alt != null, true);
    final a = e.alt!();
    expect(a.options.length, e.options.length);
  });
  test('content has no sensitive or malformed sentences', () {
    final bad = RegExp(r'\b(fuck\w*|rape\w*|sex|porn\w*|trump|biden|putin|hitler|kill\w*|murder\w*|alcohol|wine|beer|pork)\b', caseSensitive: false);
    for (final c in ['A1', 'A2', 'B1', 'B2', 'C1', 'C2']) {
      final d = jsonDecode(File('assets/content/$c.json').readAsStringSync()) as Map;
      for (final u in d['units']) {
        for (final l in u['lessons']) {
          for (final s in (l['s'] ?? []) as List) {
            expect(bad.hasMatch(s['en']), false, reason: s['en']);
            expect(RegExp(r'[,?]|\s[؟،.]').hasMatch(s['ar']), false, reason: s['ar']);
          }
          for (final w in (l['w'] ?? []) as List) {
            expect(bad.hasMatch(w['ex'] ?? ''), false, reason: w['ex']);
          }
        }
      }
    }
  });
}
