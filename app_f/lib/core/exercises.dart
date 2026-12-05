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
      this.hint});
}

String normEn(String s) => s
    .toLowerCase()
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
        topic: topic);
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
        topic: topic);
  }

  Exercise listenWord(Word w, String topic) => Exercise(ExType.listenType,
      prompt: 'اسمع الكلمة واكتبها',
      speak: w.en,
      text: w.en,
      cardId: w.id,
      topic: topic,
      hint: w.ar);

  Exercise matchSet(List<Word> ws, String topic) => Exercise(ExType.match,
      prompt: 'وصّل كل كلمة بمعناها',
      pairs: [for (final w in ws) [w.en, w.ar]],
      topic: topic);

  Exercise fromQ(Q q, String topic) {
    final stem = q.q;
    final fill = stem.contains('___');
    return Exercise(fill ? ExType.fill : ExType.mcq,
        prompt: fill ? 'اختر الكلمة المناسبة' : 'اختر الإجابة الصحيحة',
        text: stem,
        options: q.o,
        answer: q.a,
        topic: topic);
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
        topic: topic);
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
        hint: 'ar');
  }

  Exercise transMcq(Sentence s, String topic, {bool toAr = true}) {
    final others = _pick<Sentence>(sentPool, 3, (x) => x.en != s.en);
    final correct = toAr ? s.ar : s.en;
    final opts = [correct, ...others.map((e) => toAr ? e.ar : e.en)]..shuffle(rnd);
    return Exercise(ExType.mcq,
        prompt: toAr ? 'اختر الترجمة الصحيحة' : 'How do you say this in English?',
        text: toAr ? s.en : s.ar,
        rtl: !toAr,
        speak: toAr ? s.en : null,
        options: opts,
        answer: opts.indexOf(correct),
        topic: topic);
  }

  Exercise listenSentence(Sentence s, String topic) => Exercise(ExType.listenType,
      prompt: 'اسمع الجملة واكتبها',
      speak: s.en,
      text: s.en,
      topic: topic,
      hint: s.ar);

  Exercise speakSentence(Sentence s, String topic) => Exercise(ExType.speak,
      prompt: 'انطق الجملة بصوت عالٍ',
      text: s.en,
      speak: s.en,
      topic: topic,
      hint: s.ar);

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
