class Word {
  final String en, ar, ex, exAr;
  const Word(this.en, this.ar, this.ex, this.exAr);
  factory Word.fromJson(Map j) =>
      Word(j['en'], j['ar'], j['ex'] ?? '', j['exAr'] ?? '');
  String get id => en.toLowerCase();
}

class Sentence {
  final String en, ar;
  const Sentence(this.en, this.ar);
  factory Sentence.fromJson(Map j) => Sentence(j['en'], j['ar']);
}

class Q {
  final String q;
  final List<String> o;
  final int a;
  final String? why;
  const Q(this.q, this.o, this.a, [this.why]);
  factory Q.fromJson(Map j) =>
      Q(j['q'], (j['o'] as List).cast<String>(), j['a'], j['why'] as String?);
}

enum LessonType { vocab, grammar, sentences, listen, speak }

class Lesson {
  final String id, name;
  final LessonType type;
  final List<Word> words;
  final List<Sentence> sents;
  final List<Q> qs;
  final String html;
  const Lesson(this.id, this.name, this.type,
      {this.words = const [],
      this.sents = const [],
      this.qs = const [],
      this.html = ''});
}

class Unit {
  final String id, title, icon, kind, level;
  final List<Lesson> lessons;
  const Unit(this.id, this.title, this.icon, this.kind, this.level, this.lessons);
  String get testId => '$id:test';
  List<Word> get words => [for (final l in lessons) ...l.words];
  List<Sentence> get sents => [for (final l in lessons) ...l.sents];
  List<Q> get qs => [for (final l in lessons) ...l.qs];
}

class Level {
  final String code;
  final List<Unit> units;
  const Level(this.code, this.units);
  String get examId => '$code:exam';
  List<Word> get words => [for (final u in units) ...u.words];
  List<Sentence> get sents => [for (final u in units) ...u.sents];
  List<Q> get qs => [for (final u in units) ...u.qs];
}

const levelCodes = ['A1', 'A2', 'B1', 'B2', 'C1', 'C2'];
const levelNamesAr = {
  'A1': 'مبتدئ',
  'A2': 'أساسي',
  'B1': 'متوسط',
  'B2': 'فوق المتوسط',
  'C1': 'متقدم',
  'C2': 'احترافي',
};
