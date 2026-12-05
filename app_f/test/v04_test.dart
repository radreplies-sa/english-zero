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
}
