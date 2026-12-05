import 'package:flutter_test/flutter_test.dart';
import 'package:english_zero/core/pron.dart';

void main() {
  test('perfect match ignores case and punctuation', () {
    final r = comparePron('Where is the bank?', 'where is the bank');
    expect(r.perfect, isTrue);
    expect(r.score, 100);
  });

  test('missed and close words are marked', () {
    final r = comparePron('I like green tea', 'I like greed tea');
    expect(r.words[0].state, WordState.ok);
    expect(r.words[2].word, 'green');
    expect(r.words[2].state, WordState.close);
    expect(r.words[2].heardAs, 'greed');
    expect(r.score, 88);
    final m = comparePron('I like green tea', 'I like');
    expect(m.words[2].state, WordState.missed);
    expect(m.words[3].state, WordState.missed);
    expect(m.score, 50);
  });

  test('nothing heard', () {
    final r = comparePron('hello', '');
    expect(r.heardNothing, isTrue);
    expect(r.score, 0);
    expect(pronFeedback(r), contains('لم نسمع'));
  });

  test('contractions and numbers are tolerated', () {
    expect(comparePron("I'm five", 'i am 5').perfect, isTrue);
    expect(comparePron('I am five', "I'm 5").perfect, isTrue);
  });

  test('word order counts and extra words are listed', () {
    final r = comparePron('good morning', 'morning good please');
    expect(r.perfect, isFalse);
    expect(r.extra, contains('please'));
  });

  test('tips are short Arabic hints for hard sounds', () {
    final r = comparePron('think about it', 'thing about it');
    expect(r.words[0].state, WordState.close);
    final tips = pronTips(r);
    expect(tips.first, startsWith('th'));
    expect(tips.length, lessThanOrEqualTo(3));
    expect(pronTips(comparePron('hello', 'hello')), isEmpty);
  });
}
