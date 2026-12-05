import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'package:flutter_test/flutter_test.dart';
import 'package:english_zero/core/content_repo.dart';
import 'package:english_zero/core/exercises.dart';
import 'package:english_zero/core/models.dart';

dynamic j(String p) => jsonDecode(File(p).readAsStringSync());

void validQ(Map q, String where) {
  final o = q['o'] as List;
  expect(o.length, greaterThanOrEqualTo(2), reason: where);
  expect(q['a'] as int, inInclusiveRange(0, o.length - 1), reason: where);
  expect(o.toSet().length, o.length, reason: '$where duplicate options');
}

void main() {
  test('emoji map is big and picture exercises are valid', () {
    final m = j('assets/emoji.json') as Map;
    expect(m.length, greaterThan(300));
    Pics.map = {for (final e in m.entries) e.key as String: e.value as String};
    final words = <Word>[];
    final sents = <Sentence>[];
    for (final c in levelCodes) {
      final lv = ContentRepo.parseLevel(c, j('assets/content/$c.json') as Map);
      words.addAll(lv.words);
      sents.addAll(lv.sents);
    }
    final f = ExerciseFactory(words, sents, rnd: Random(7));
    final set = f.pictureSet(words, 60, '');
    expect(set.length, greaterThan(40));
    for (final e in set) {
      if (e.type == ExType.mcq) {
        expect(e.options.toSet().length, e.options.length);
        expect(e.answer, inInclusiveRange(0, e.options.length - 1));
      } else {
        expect(e.type, ExType.build);
        expect(e.target.join(), isNotEmpty);
      }
    }
    expect(f.spellSet(words, 10, '').length, 10);
  });

  test('dialogues, prep and extra grammar are well formed', () {
    final d = j('assets/dialogues.json') as List;
    expect(d.length, 12);
    for (final x in d) {
      expect((x['lines'] as List).length, greaterThanOrEqualTo(6));
      for (final q in x['qs']) {
        validQ(q as Map, x['id']);
      }
    }
    final p = j('assets/prep.json') as Map;
    expect((p['vocab'] as List).length, greaterThanOrEqualTo(100));
    for (final r in [...p['reading'] as List, ...p['listening'] as List]) {
      for (final q in r['qs']) {
        validQ(q as Map, r['id']);
      }
    }
    final g = j('assets/grammar_extra.json') as List;
    expect(g.length, greaterThanOrEqualTo(14));
    for (final t in g) {
      expect((t['q'] as List).length, greaterThanOrEqualTo(6));
      for (final q in t['q']) {
        validQ(q as Map, t['n']);
      }
    }
  });
}
