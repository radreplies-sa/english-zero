import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_to_text.dart';

class SpeechService {
  final FlutterTts _tts = FlutterTts();
  final SpeechToText _stt = SpeechToText();
  bool _ttsReady = false;
  /// Base speaking speed (slow and clear by default). 0.2 very slow, 0.36 slow, 0.5 normal.
  double baseRate = 0.34;
  bool sttAvailable = false;
  bool _sttInit = false;
  /// Set by the screen that is listening. Receives the plugin error code (for example error_no_match).
  void Function(String code)? onError;
  void Function(String status)? onStatus;

  Future<void> _initTts() async {
    if (_ttsReady) return;
    try {
      await _tts.setLanguage('en-US');
      await _tts.setSpeechRate(baseRate);
      await _tts.setPitch(1.0);
    } catch (_) {}
    _ttsReady = true;
  }

  Future<void> speak(String text, {double? rate}) async {
    try {
      await _initTts();
      await _tts.setSpeechRate(rate ?? baseRate);
      await _tts.stop();
      await _tts.speak(text);
    } catch (_) {}
  }

  Future<void> stopSpeak() async {
    try {
      await _tts.stop();
    } catch (_) {}
  }

  Future<bool> initStt() async {
    if (_sttInit) return sttAvailable;
    _sttInit = true;
    try {
      sttAvailable = await _stt.initialize(
          onError: (e) => onError?.call(e.errorMsg), onStatus: (st) => onStatus?.call(st));
    } catch (_) {
      sttAvailable = false;
    }
    return sttAvailable;
  }

  bool get listening => _stt.isListening;

  /// Listens once; onResult gets partial/final text.
  Future<void> listen(void Function(String text, bool done) onResult, {bool onDevice = true}) async {
    if (!await initStt()) return;
    await _stt.listen(
      onResult: (r) => onResult(r.recognizedWords, r.finalResult),
      localeId: 'en_US',
      listenFor: const Duration(seconds: 12),
      pauseFor: const Duration(seconds: 3),
      listenOptions: SpeechListenOptions(
          onDevice: onDevice, partialResults: true, cancelOnError: true),
    );
  }

  Future<void> stopListening() async {
    try {
      await _stt.stop();
    } catch (_) {}
  }
}

/// Score 0..100: share of expected words found in the transcript, in order-insensitive way.
int speakScore(String expected, String heard) {
  List<String> t(String s) => s
      .toLowerCase()
      .replaceAll(RegExp(r"[^a-z0-9' ]"), ' ')
      .split(RegExp(r'\s+'))
      .where((e) => e.isNotEmpty)
      .toList();
  final e = t(expected);
  final h = t(heard);
  if (e.isEmpty) return 0;
  final pool = [...h];
  var hit = 0;
  for (final w in e) {
    final i = pool.indexOf(w);
    if (i >= 0) {
      hit++;
      pool.removeAt(i);
    }
  }
  // longest common subsequence rewards the right word order
  final dp = List.generate(e.length + 1, (_) => List.filled(h.length + 1, 0));
  for (var i = 1; i <= e.length; i++) {
    for (var j = 1; j <= h.length; j++) {
      dp[i][j] = e[i - 1] == h[j - 1]
          ? dp[i - 1][j - 1] + 1
          : (dp[i - 1][j] > dp[i][j - 1] ? dp[i - 1][j] : dp[i][j - 1]);
    }
  }
  final lcs = dp[e.length][h.length];
  return ((hit * 0.6 + lcs * 0.4) * 100 / e.length).round();
}
