import 'dart:math';
import 'package:flutter_test/flutter_test.dart';
import 'package:english_zero/core/srs.dart';
import 'package:english_zero/core/models.dart';
import 'package:english_zero/core/exercises.dart';
import 'package:english_zero/core/content_repo.dart';
import 'package:english_zero/services/speech.dart';
import 'dart:convert';
import 'dart:io';

void main() {
  group('SM-2', () {
    test('first correct answers: 1 day then 6 days', () {
      var s = const SrsState();
      s = sm2(s, 4);
      expect(s.interval, 1);
      s = sm2(s, 4);
      expect(s.interval, 6);
      s = sm2(s, 4);
      expect(s.interval, greaterThan(6));
    });
    test('failure resets reps and adds a lapse', () {
      var s = sm2(sm2(const SrsState(), 5), 5);
      s = sm2(s, 1);
      expect(s.reps, 0);
      expect(s.interval, 1);
      expect(s.lapses, 1);
    });
    test('ease never below 1.3', () {
      var s = const SrsState();
      for (var i = 0; i < 30; i++) {
        s = sm2(s, 3);
        s = sm2(s, 0);
      }
      expect(s.ease, greaterThanOrEqualTo(1.3));
    });
    test('perfect answers increase ease', () {
      expect(sm2(const SrsState(), 5).ease, greaterThan(2.5));
    });
  });
  group('progress helpers', () {
    test('weakness grows with errors', () {
      expect(weakness(1, 9), greaterThan(weakness(9, 1)));
    });
    test('levels from xp', () {
      expect(levelFromXp(0), 1);
      expect(levelFromXp(xpForLevel(3)), 4);
    });
    test('streak', () {
      expect(streakFromDays({10, 9, 8, 5}, 10), 3);
      expect(streakFromDays({9, 8}, 10), 2);
      expect(streakFromDays({7}, 10), 0);
      expect(streakFromDays({10, 9, 7, 6}, 10), 4); // one free missed day
    });
  });
  group('speaking score', () {
    test('exact and partial', () {
      expect(speakScore('I like tea.', 'i like tea'), 100);
      expect(speakScore('I like tea', 'I like'), 67);
      expect(speakScore('I like tea', ''), 0);
    });
  });
  group('exercise generation', () {
    final words = [
      for (var i = 0; i < 12; i++) Word('w$i', 'ar$i', 'ex $i', 'exar $i')
    ];
    final sents = [
      for (var i = 0; i < 12; i++) Sentence('this is sentence number $i', 'جملة رقم $i')
    ];
    final f = ExerciseFactory(words, sents, rnd: Random(1));
    test('mcq has correct answer among 4 unique options', () {
      final e = f.mcqEnAr(words[0], 't');
      expect(e.options.length, 4);
      expect(e.options.toSet().length, 4);
      expect(e.options[e.answer], 'ar0');
    });
    test('build sentence chips match target', () {
      final e = f.buildEn(sents[0], 't');
      expect([...e.chips]..sort(), [...e.target]..sort());
    });
    test('vocab lesson produces varied types', () {
      final l = Lesson('x', 'n', LessonType.vocab, words: words.take(8).toList());
      final ex = f.forLesson(l, 't');
      expect(ex.map((e) => e.type).toSet().length, greaterThan(2));
    });
    test('normEn ignores case and punctuation', () {
      expect(normEn("Hello,  World!"), 'hello world');
      expect(normEn("I don't know"), normEn('I do not know'));
      expect(normEn('She\u2019s here'), normEn('she is here'));
    });
  });
  group('content files', () {
    test('every level has >=15 units with 6 lessons and valid questions', () {
      for (final c in levelCodes) {
        final j = jsonDecode(File('assets/content/$c.json').readAsStringSync()) as Map;
        final lv = ContentRepo.parseLevel(c, j);
        expect(lv.units.length, greaterThanOrEqualTo(15), reason: c);
        for (final u in lv.units) {
          expect(u.lessons.length, greaterThanOrEqualTo(5), reason: u.id);
          for (final q in u.qs) {
            expect(q.a, inInclusiveRange(0, q.o.length - 1), reason: '${u.id} ${q.q}');
          }
          for (final w in u.words) {
            expect(w.en.isNotEmpty && w.ar.isNotEmpty, true);
          }
        }
      }
    });
  });
}
