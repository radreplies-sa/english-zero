import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';
import '../core/srs.dart';

int todayNum([DateTime? d]) {
  final n = d ?? DateTime.now();
  return DateTime(n.year, n.month, n.day).difference(DateTime(2020)).inDays;
}

class CardRow {
  final String id, en, ar, ex, unit;
  final double ease;
  final int interval, reps, due, lapses;
  CardRow(this.id, this.en, this.ar, this.ex, this.unit, this.ease,
      this.interval, this.reps, this.due, this.lapses);
  factory CardRow.fromMap(Map<String, Object?> m) => CardRow(
      m['id'] as String,
      m['en'] as String,
      m['ar'] as String,
      (m['ex'] ?? '') as String,
      (m['unit'] ?? '') as String,
      (m['ease'] as num).toDouble(),
      m['interval'] as int,
      m['reps'] as int,
      m['due'] as int,
      m['lapses'] as int);
}

class AppDb {
  final Database db;
  AppDb(this.db);

  static Future<AppDb> open({String? path}) async {
    final dir = path ?? p.join(await getDatabasesPath(), 'english_zero.db');
    final db = await openDatabase(dir, version: 1, onCreate: (d, v) async {
      await d.execute('CREATE TABLE kv(k TEXT PRIMARY KEY, v TEXT)');
      await d.execute(
          'CREATE TABLE progress(id TEXT PRIMARY KEY, stars INTEGER, best INTEGER, at INTEGER)');
      await d.execute(
          'CREATE TABLE cards(id TEXT PRIMARY KEY, en TEXT, ar TEXT, ex TEXT, unit TEXT, ease REAL, interval INTEGER, reps INTEGER, due INTEGER, lapses INTEGER)');
      await d.execute(
          'CREATE TABLE topic_stats(unit TEXT PRIMARY KEY, correct INTEGER, wrong INTEGER)');
      await d.execute('CREATE TABLE xp_log(day INTEGER PRIMARY KEY, xp INTEGER)');
      await d.execute('CREATE TABLE badges(id TEXT PRIMARY KEY, at INTEGER)');
    });
    return AppDb(db);
  }

  // settings
  Future<String?> getKv(String k) async {
    final r = await db.query('kv', where: 'k=?', whereArgs: [k]);
    return r.isEmpty ? null : r.first['v'] as String;
  }

  Future<void> setKv(String k, String v) => db.insert('kv', {'k': k, 'v': v},
      conflictAlgorithm: ConflictAlgorithm.replace);

  Future<Map<String, String>> allKv() async {
    final r = await db.query('kv');
    return {for (final m in r) m['k'] as String: m['v'] as String};
  }

  // progress
  Future<Map<String, int>> progressStars() async {
    final r = await db.query('progress');
    return {for (final m in r) m['id'] as String: m['stars'] as int};
  }

  Future<void> saveProgress(String id, int stars, int score) async {
    final old = await db.query('progress', where: 'id=?', whereArgs: [id]);
    final oldStars = old.isEmpty ? 0 : old.first['stars'] as int;
    final oldBest = old.isEmpty ? 0 : old.first['best'] as int;
    await db.insert(
        'progress',
        {
          'id': id,
          'stars': stars > oldStars ? stars : oldStars,
          'best': score > oldBest ? score : oldBest,
          'at': DateTime.now().millisecondsSinceEpoch
        },
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  // xp
  Future<void> addXp(int xp) async {
    final day = todayNum();
    final r = await db.query('xp_log', where: 'day=?', whereArgs: [day]);
    final cur = r.isEmpty ? 0 : r.first['xp'] as int;
    await db.insert('xp_log', {'day': day, 'xp': cur + xp},
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<Map<int, int>> xpByDay() async {
    final r = await db.query('xp_log');
    return {for (final m in r) m['day'] as int: m['xp'] as int};
  }

  // topic stats
  Future<void> recordAnswer(String topic, bool ok) async {
    if (topic.isEmpty) return;
    final r = await db.query('topic_stats', where: 'unit=?', whereArgs: [topic]);
    var c = r.isEmpty ? 0 : r.first['correct'] as int;
    var w = r.isEmpty ? 0 : r.first['wrong'] as int;
    if (ok) {
      c++;
    } else {
      w++;
    }
    await db.insert('topic_stats', {'unit': topic, 'correct': c, 'wrong': w},
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<Map<String, List<int>>> topicStats() async {
    final r = await db.query('topic_stats');
    return {
      for (final m in r) m['unit'] as String: [m['correct'] as int, m['wrong'] as int]
    };
  }

  // cards
  Future<void> ensureCard(String id, String en, String ar, String ex, String unit) async {
    await db.insert(
        'cards',
        {
          'id': id,
          'en': en,
          'ar': ar,
          'ex': ex,
          'unit': unit,
          'ease': 2.5,
          'interval': 0,
          'reps': 0,
          'due': todayNum(),
          'lapses': 0
        },
        conflictAlgorithm: ConflictAlgorithm.ignore);
  }

  Future<List<CardRow>> dueCards({int limit = 20}) async {
    final r = await db.query('cards',
        where: 'due<=?',
        whereArgs: [todayNum()],
        orderBy: 'lapses DESC, due ASC, ease ASC',
        limit: limit);
    return r.map(CardRow.fromMap).toList();
  }

  Future<int> dueCount() async {
    final r = await db.rawQuery('SELECT COUNT(*) c FROM cards WHERE due<=?', [todayNum()]);
    return r.first['c'] as int;
  }

  Future<int> cardCount() async {
    final r = await db.rawQuery('SELECT COUNT(*) c FROM cards');
    return r.first['c'] as int;
  }

  Future<List<CardRow>> weakCards({int limit = 15}) async {
    final r = await db.query('cards',
        where: 'lapses>0', orderBy: 'lapses DESC, ease ASC', limit: limit);
    return r.map(CardRow.fromMap).toList();
  }

  Future<void> gradeCard(String id, int quality) async {
    final r = await db.query('cards', where: 'id=?', whereArgs: [id]);
    if (r.isEmpty) return;
    final c = CardRow.fromMap(r.first);
    final n = sm2(SrsState(ease: c.ease, interval: c.interval, reps: c.reps, lapses: c.lapses), quality);
    await db.update(
        'cards',
        {
          'ease': n.ease,
          'interval': n.interval,
          'reps': n.reps,
          'lapses': n.lapses,
          'due': todayNum() + n.interval
        },
        where: 'id=?',
        whereArgs: [id]);
  }

  // badges
  Future<Set<String>> badgeIds() async {
    final r = await db.query('badges');
    return {for (final m in r) m['id'] as String};
  }

  Future<void> addBadge(String id) => db.insert(
      'badges', {'id': id, 'at': DateTime.now().millisecondsSinceEpoch},
      conflictAlgorithm: ConflictAlgorithm.ignore);
}
