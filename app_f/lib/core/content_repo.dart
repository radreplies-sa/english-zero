import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;
import 'models.dart';

class DictEntry {
  final String en, pos, ar, ipa;
  const DictEntry(this.en, this.pos, this.ar, this.ipa);
}

class ContentRepo {
  final Map<String, Level> levels;
  ContentRepo(this.levels);

  static Level parseLevel(String code, Map j) {
    final units = <Unit>[];
    for (final u in (j['units'] as List)) {
      final lessons = <Lesson>[];
      var i = 0;
      for (final l in (u['lessons'] as List)) {
        i++;
        final id = '${u['id']}:$i';
        switch (l['t']) {
          case 'vocab':
            lessons.add(Lesson(id, l['n'], LessonType.vocab,
                words: [for (final w in (l['w'] as List? ?? const [])) Word.fromJson(w)]));
          case 'grammar':
            lessons.add(Lesson(id, l['n'], LessonType.grammar,
                html: (l['h'] as String?) ?? '', qs: [for (final q in (l['q'] as List? ?? const [])) Q.fromJson(q)]));
          case 'sentences':
            lessons.add(Lesson(id, l['n'], LessonType.sentences,
                sents: [for (final s in (l['s'] as List? ?? const [])) Sentence.fromJson(s)]));
          case 'listen':
            lessons.add(Lesson(id, l['n'], LessonType.listen,
                sents: [for (final s in (l['s'] as List? ?? const [])) Sentence.fromJson(s)]));
          case 'speak':
            lessons.add(Lesson(id, l['n'], LessonType.speak,
                sents: [for (final s in (l['s'] as List? ?? const [])) Sentence.fromJson(s)]));
        }
      }
      units.add(Unit(u['id'], u['title'], u['icon'], u['kind'], code, lessons));
    }
    return Level(code, units);
  }

  static Future<ContentRepo> load() async {
    final m = <String, Level>{};
    for (final c in levelCodes) {
      final s = await rootBundle.loadString('assets/content/$c.json');
      m[c] = parseLevel(c, jsonDecode(s) as Map);
    }
    return ContentRepo(m);
  }

  List<Level> get all => [for (final c in levelCodes) levels[c]!];

  Unit? unitById(String id) {
    for (final l in levels.values) {
      for (final u in l.units) {
        if (u.id == id) return u;
      }
    }
    return null;
  }

  int get totalUnits => all.fold(0, (a, l) => a + l.units.length);
  int get totalLessons =>
      all.fold(0, (a, l) => a + l.units.fold(0, (b, u) => b + u.lessons.length));
  int get totalWords => all.fold(0, (a, l) => a + l.words.length);

  static Future<List<DictEntry>> loadDict() async {
    final s = await rootBundle.loadString('assets/dict.tsv');
    final out = <DictEntry>[];
    for (final line in const LineSplitter().convert(s)) {
      final p = line.split('\t');
      if (p.length < 3) continue;
      out.add(DictEntry(p[0], p[1], p[2], p.length > 3 ? p[3] : ''));
    }
    return out;
  }
}
