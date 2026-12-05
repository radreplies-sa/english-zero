import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'exercises.dart';
import 'models.dart';
import 'content_repo.dart';

Future<dynamic> _json(String path) async => jsonDecode(await rootBundle.loadString(path));

final prepProvider = FutureProvider<Map>((ref) async => (await _json('assets/prep.json')) as Map);
final dialoguesProvider = FutureProvider<List>((ref) async => (await _json('assets/dialogues.json')) as List);
final grammarExtraProvider = FutureProvider<List>((ref) async => (await _json('assets/grammar_extra.json')) as List);

Future<void> loadPics() async {
  final m = await _json('assets/emoji.json') as Map;
  Pics.map = {for (final e in m.entries) e.key as String: e.value as String};
}

/// All words of the course (optionally one level), without duplicates.
List<Word> allWords(ContentRepo r, {String? level}) {
  final lv = level == null ? null : r.levels[level];
  final src = lv == null ? r.all : [lv];
  final seen = <String>{};
  final out = <Word>[];
  for (final l in src) {
    for (final w in l.words) {
      if (seen.add(w.id)) out.add(w);
    }
  }
  return out;
}

List<Sentence> allSents(ContentRepo r) => [for (final l in r.all) ...l.sents];
