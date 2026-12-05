import 'dart:math';
import 'models.dart';

enum ExType { intro, mcq, fill, build, match, listenType, speak }

class Exercise {
  final ExType type;
  final String prompt; // instruction/question shown
  final String? text; // main english text or arabic text
  final List<String> options;
  final int answer;
  final List<String> chips; // shuffled pieces for build
  final List<String> target; // correct order for build
  final List<List<String>> pairs; // match: [en, ar]
  final String? speak; // text to speak / expected
  final String? cardId;
  final String topic;
  final bool rtl; // text is Arabic
  final String? hint;
  final String? pic; // big emoji picture shown above the question
  final bool grid; // options are pictures shown in a grid
  final String? why; // short Arabic explanation shown after a wrong answer
  final Exercise Function()? alt; // a different form of the same item, used for the retry
  const Exercise(this.type,
      {this.prompt = '',
      this.text,
      this.options = const [],
      this.answer = 0,
      this.chips = const [],
      this.target = const [],
      this.pairs = const [],
      this.speak,
      this.cardId,
      this.topic = '',
      this.rtl = false,
      this.hint,
      this.pic,
      this.grid = false,
      this.why,
      this.alt});
}

/// Emoji pictures for concrete words (loaded from assets/emoji.json).
class Pics {
  static Map<String, String> map = {};
  static String? of(String en) => map[en.toLowerCase()];
}

const _contractions = {
  "don't": 'do not', "doesn't": 'does not', "didn't": 'did not', "can't": 'cannot',
  "won't": 'will not', "isn't": 'is not', "aren't": 'are not', "wasn't": 'was not',
  "weren't": 'were not', "haven't": 'have not', "hasn't": 'has not', "hadn't": 'had not',
  "wouldn't": 'would not', "shouldn't": 'should not', "couldn't": 'could not',
  "i'm": 'i am', "you're": 'you are', "we're": 'we are', "they're": 'they are',
  "he's": 'he is', "she's": 'she is', "it's": 'it is', "that's": 'that is',
  "there's": 'there is', "i've": 'i have', "you've": 'you have', "we've": 'we have',
  "they've": 'they have', "i'll": 'i will', "you'll": 'you will', "we'll": 'we will',
  "they'll": 'they will', "i'd": 'i would', "let's": 'let us', "what's": 'what is',
};

/// Case, punctuation, spacing and contraction tolerant form for answer checks.
String normEn(String s) {
  var t = s.toLowerCase().replaceAll('\u2019', "'").replaceAll('\u2018', "'");
  t = t.replaceAllMapped(RegExp(r"[a-z]+'[a-z]+"), (m) => _contractions[m[0]] ?? m[0]!);
  return _normBase(t);
}

String _normBase(String s) => s
    .replaceAll(RegExp(r"[^a-z0-9' ]"), ' ')
    .replaceAll(RegExp(r'\s+'), ' ')
    .trim();

List<String> splitWords(String s) =>
    s.split(RegExp(r'\s+')).where((e) => e.isNotEmpty).toList();

class ExerciseFactory {
  final Random rnd;
  final List<Word> pool; // distractor pool
  final List<Sentence> sentPool;
  ExerciseFactory(this.pool, this.sentPool, {Random? rnd}) : rnd = rnd ?? Random();

  List<T> _pick<T>(List<T> src, int n, bool Function(T) ok) {
    final c = src.where(ok).toList()..shuffle(rnd);
    return c.take(n).toList();
  }

  Exercise mcqEnAr(Word w, String topic) {
    final d = _pick<Word>(pool, 3, (x) => x.ar != w.ar && x.en != w.en);
    final opts = [w.ar, ...d.map((e) => e.ar)]..shuffle(rnd);
    return Exercise(ExType.mcq,
        prompt: 'ما معنى هذه الكلمة؟',
        text: w.en,
        speak: w.en,
        options: opts,
        answer: opts.indexOf(w.ar),
        cardId: w.id,
        topic: topic,
        why: 'معنى «${w.en}» هو «${w.ar}».',
        alt: () => mcqArEn(w, topic));
  }

  Exercise mcqArEn(Word w, String topic) {
    final d = _pick<Word>(pool, 3, (x) => x.en != w.en && x.ar != w.ar);
    final opts = [w.en, ...d.map((e) => e.en)]..shuffle(rnd);
    return Exercise(ExType.mcq,
        prompt: 'كيف تقول هذه الكلمة بالإنجليزية؟',
        text: w.ar,
        rtl: true,
        options: opts,
        answer: opts.indexOf(w.en),
        cardId: w.id,
        topic: topic,
        why: '«${w.ar}» بالإنجليزية هي: ${w.en}.',
        alt: () => hasPic(w) ? picToWord(w, topic) : listenWord(w, topic));
  }

  Exercise listenWord(Word w, String topic) => Exercise(ExType.listenType,
      prompt: 'اسمع الكلمة واكتبها',
      speak: w.en,
      text: w.en,
      cardId: w.id,
      topic: topic,
        why: 'الكلمة هي ${w.en} ومعناها «${w.ar}».',
      alt: () => mcqEnAr(w, topic),
      hint: w.ar);

  Exercise matchSet(List<Word> input, String topic) {
    final seen = <String>{};
    final ws = [for (final w in input) if (seen.add(w.ar)) w]; // unique meanings
    return _matchSet(ws, topic);
  }

  Exercise _matchSet(List<Word> ws, String topic) => Exercise(ExType.match,
      prompt: 'وصّل كل كلمة بمعناها',
      pairs: [for (final w in ws) [w.en, w.ar]],
      topic: topic);

  Exercise fromQ(Q q, String topic) {
    final stem = q.q;
    final fill = stem.contains('___');
    final opts = q.o.isEmpty ? const ['-'] : q.o;
    final ans = q.a.clamp(0, opts.length - 1);
    return Exercise(fill ? ExType.fill : ExType.mcq,
        prompt: fill ? 'اختر الكلمة المناسبة' : 'اختر الإجابة الصحيحة',
        text: stem,
        options: opts,
        answer: ans,
        topic: topic,
        why: q.why ??
            (fill
            ? 'الجملة الصحيحة: ${stem.replaceFirst('___', opts[ans])}'
            : 'راجع شرح القاعدة في «مرجع القواعد» من تبويب تدريب.'));
  }

  Exercise buildEn(Sentence s, String topic) {
    final t = splitWords(s.en);
    return Exercise(ExType.build,
        prompt: 'رتّب الكلمات لتكوّن الجملة بالإنجليزية',
        text: s.ar,
        rtl: true,
        target: t,
        chips: [...t]..shuffle(rnd),
        speak: s.en,
        topic: topic,
        why: 'الجملة الصحيحة: ${s.en}');
  }

  Exercise buildAr(Sentence s, String topic) {
    final t = splitWords(s.ar);
    return Exercise(ExType.build,
        prompt: 'رتّب الكلمات لتكوّن الترجمة العربية',
        text: s.en,
        target: t,
        chips: [...t]..shuffle(rnd),
        speak: s.en,
        rtl: false,
        topic: topic,
        why: 'الترجمة الصحيحة: ${s.ar}',
        hint: 'ar');
  }

  Exercise transMcq(Sentence s, String topic, {bool toAr = true}) {
    final correct = toAr ? s.ar : s.en;
    final cand = _pick<Sentence>(sentPool, 14, (x) => x.en != s.en);
    int len(Sentence x) => (toAr ? x.ar : x.en).length;
    cand.sort((a, b) => (len(a) - correct.length).abs().compareTo((len(b) - correct.length).abs()));
    final others = cand.take(3).toList();
    final opts = [correct, ...others.map((e) => toAr ? e.ar : e.en)]..shuffle(rnd);
    return Exercise(ExType.mcq,
        prompt: toAr ? 'اختر الترجمة الصحيحة' : 'How do you say this in English?',
        text: toAr ? s.en : s.ar,
        rtl: !toAr,
        speak: toAr ? s.en : null,
        options: opts,
        answer: opts.indexOf(correct),
        topic: topic,
        why: '${s.en} = ${s.ar}');
  }

  Exercise listenSentence(Sentence s, String topic) => Exercise(ExType.listenType,
      prompt: 'اسمع الجملة واكتبها',
      speak: s.en,
      text: s.en,
      topic: topic,
        why: '${s.en} = ${s.ar}',
      hint: s.ar);

  Exercise speakSentence(Sentence s, String topic) => Exercise(ExType.speak,
      prompt: 'انطق الجملة بصوت عالٍ',
      text: s.en,
      speak: s.en,
      topic: topic,
      hint: s.ar);

  List<MapEntry<String, String>> _picOthers(Word w, int n) {
    final mine = Pics.of(w.en);
    final c = Pics.map.entries
        .where((x) => x.key != w.en.toLowerCase() && x.value != mine)
        .toList()
      ..shuffle(rnd);
    final seen = <String>{};
    final out = <MapEntry<String, String>>[];
    for (final x in c) {
      if (seen.add(x.value)) out.add(x);
      if (out.length == n) break;
    }
    return out;
  }

  bool hasPic(Word w) => Pics.of(w.en) != null;

  Exercise picToWord(Word w, String topic) {
    final opts = [w.en, ..._picOthers(w, 3).map((e) => e.key)]..shuffle(rnd);
    return Exercise(ExType.mcq,
        prompt: 'ما الكلمة التي تصف هذه الصورة؟',
        pic: Pics.of(w.en),
        options: opts,
        answer: opts.indexOf(w.en),
        cardId: w.id,
        topic: topic,
        why: 'الصورة تعني ${w.en} («${w.ar}»).',
        alt: () => wordToPic(w, topic));
  }

  Exercise wordToPic(Word w, String topic) {
    final pic = Pics.of(w.en)!;
    final opts = [pic, ..._picOthers(w, 3).map((e) => e.value)]..shuffle(rnd);
    return Exercise(ExType.mcq,
        prompt: 'اختر الصورة المناسبة للكلمة',
        text: w.en,
        speak: w.en,
        grid: true,
        options: opts,
        answer: opts.indexOf(pic),
        cardId: w.id,
        topic: topic,
        why: '«${w.en}» تعني «${w.ar}» وهذه صورتها.',
        alt: () => mcqEnAr(w, topic));
  }

  bool canSpell(Word w) =>
      RegExp(r'^[A-Za-z]{3,9}$').hasMatch(w.en);

  Exercise spellWord(Word w, String topic) {
    final t = w.en.toLowerCase().split('');
    return Exercise(ExType.build,
        prompt: 'رتّب الحروف لتكتب الكلمة بالإنجليزية',
        text: w.ar,
        rtl: true,
        pic: Pics.of(w.en),
        target: t,
        chips: ([...t]..shuffle(rnd)),
        speak: w.en,
        hint: 'spell',
        cardId: w.id,
        topic: topic,
        why: 'الإملاء الصحيح: ${w.en}',
        alt: () => hasPic(w) ? picToWord(w, topic) : mcqEnAr(w, topic));
  }

  bool canPicSentence(Word w) =>
      hasPic(w) &&
      w.ex.isNotEmpty &&
      w.ex.toLowerCase().contains(w.en.toLowerCase());

  Exercise picSentence(Word w, String topic) {
    final others = _pick<Sentence>(sentPool, 3,
        (x) => !x.en.toLowerCase().contains(w.en.toLowerCase()));
    final opts = [w.ex, ...others.map((e) => e.en)]..shuffle(rnd);
    return Exercise(ExType.mcq,
        prompt: 'أي جملة تناسب هذه الصورة؟',
        pic: Pics.of(w.en),
        options: opts,
        answer: opts.indexOf(w.ex),
        cardId: w.id,
        topic: topic,
        why: 'الجملة الصحيحة: ${w.ex}');
  }

  /// Picture practice: a mix of the picture exercise types.
  List<Exercise> pictureSet(List<Word> words, int n, String topic) {
    final ws = words.where(hasPic).toList()..shuffle(rnd);
    final out = <Exercise>[];
    var i = 0;
    for (final w in ws) {
      if (out.length >= n) break;
      switch (i % 4) {
        case 0:
          out.add(picToWord(w, topic));
        case 1:
          out.add(wordToPic(w, topic));
        case 2:
          out.add(canSpell(w) ? spellWord(w, topic) : picToWord(w, topic));
        default:
          out.add(canPicSentence(w) ? picSentence(w, topic) : wordToPic(w, topic));
      }
      i++;
    }
    return out;
  }

  /// Spelling practice from letters (works with or without a picture).
  List<Exercise> spellSet(List<Word> words, int n, String topic) {
    final ws = words.where(canSpell).toList()..shuffle(rnd);
    return [for (final w in ws.take(n)) spellWord(w, topic)];
  }

  /// Build the practice set for a lesson. Intro cards are added by the UI.
  List<Exercise> forLesson(Lesson l, String topic) {
    final out = <Exercise>[];
    switch (l.type) {
      case LessonType.vocab:
        final ws = [...l.words]..shuffle(rnd);
        for (final w in ws) {
          out.add(mcqEnAr(w, topic));
        }
        for (final w in ws.take((ws.length * 0.6).ceil())) {
          out.add(mcqArEn(w, topic));
        }
        if (ws.length >= 4) out.add(matchSet(ws.take(5).toList(), topic));
        for (final w in ws.take(3)) {
          out.add(listenWord(w, topic));
        }
        final pw = ws.where(hasPic).toList();
        for (final w in pw.take(2)) {
          out.add(picToWord(w, topic));
        }
        if (pw.length > 2) out.add(wordToPic(pw[2], topic));
        final sp = pw.where(canSpell).toList();
        if (sp.isNotEmpty) out.add(spellWord(sp.first, topic));
        final ps = pw.where(canPicSentence).toList();
        if (ps.isNotEmpty) out.add(picSentence(ps.first, topic));
      case LessonType.grammar:
        for (final q in l.qs) {
          out.add(fromQ(q, topic));
        }
      case LessonType.sentences:
        final s = [...l.sents]..shuffle(rnd);
        for (final x in s.take(5)) {
          out.add(buildEn(x, topic));
        }
        for (final x in s.skip(5)) {
          out.add(transMcq(x, topic));
        }
        for (final x in s.take(2)) {
          out.add(buildAr(x, topic));
        }
        for (final x in s.skip(2).take(2)) {
          out.add(transMcq(x, topic, toAr: false));
        }
      case LessonType.listen:
        for (final x in l.sents) {
          out.add(listenSentence(x, topic));
        }
      case LessonType.speak:
        for (final x in l.sents) {
          out.add(speakSentence(x, topic));
        }
    }
    return out;
  }

  /// Unit test: ~10 mixed questions.
  List<Exercise> forUnitTest(Unit u) {
    final out = <Exercise>[];
    final ws = [...u.words]..shuffle(rnd);
    for (final w in ws.take(4)) {
      out.add(mcqEnAr(w, u.id));
    }
    for (final w in ws.skip(4).take(2)) {
      out.add(mcqArEn(w, u.id));
    }
    final qs = [...u.qs]..shuffle(rnd);
    for (final q in qs.take(3)) {
      out.add(fromQ(q, u.id));
    }
    final ss = [...u.sents]..shuffle(rnd);
    for (final s in ss.take(2)) {
      out.add(buildEn(s, u.id));
    }
    if (ss.length > 2) out.add(listenSentence(ss[2], u.id));
    out.shuffle(rnd);
    return out;
  }

  /// Level exam: 20 questions across the whole level.
  List<Exercise> forLevelExam(Level lv) {
    final out = <Exercise>[];
    final ws = [...lv.words]..shuffle(rnd);
    for (final w in ws.take(8)) {
      out.add(mcqEnAr(w, lv.code));
    }
    for (final w in ws.skip(8).take(3)) {
      out.add(mcqArEn(w, lv.code));
    }
    final qs = [...lv.qs]..shuffle(rnd);
    for (final q in qs.take(6)) {
      out.add(fromQ(q, lv.code));
    }
    final ss = [...lv.sents]..shuffle(rnd);
    for (final s in ss.take(2)) {
      out.add(buildEn(s, lv.code));
    }
    for (final s in ss.skip(2).take(2)) {
      out.add(listenSentence(s, lv.code));
    }
    out.shuffle(rnd);
    return out;
  }

  /// Placement test: 4 questions per level, easy to hard (24 total).
  static List<Exercise> placement(List<Level> levels, Random rnd) {
    final out = <Exercise>[];
    for (final lv in levels) {
      final f = ExerciseFactory(lv.words, lv.sents, rnd: rnd);
      final ws = [...lv.words]..shuffle(rnd);
      final qs = [...lv.qs]..shuffle(rnd);
      out.add(f.mcqEnAr(ws[0], lv.code));
      out.add(f.mcqEnAr(ws[1], lv.code));
      out.add(f.fromQ(qs[0], lv.code));
      out.add(f.fromQ(qs[1], lv.code));
    }
    return out;
  }
}
