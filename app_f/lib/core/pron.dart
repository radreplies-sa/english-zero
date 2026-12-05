/// Pronunciation check by comparing recognised words with the target words.
/// Pure Dart, no Flutter imports, so it can be unit tested.
/// It does NOT measure phonemes: it only sees what the speech recogniser wrote.

enum WordState { ok, close, missed }

class PronWord {
  final String word;
  final WordState state;
  final String? heardAs;
  const PronWord(this.word, this.state, [this.heardAs]);
}

class PronReport {
  final List<PronWord> words;
  final List<String> extra;
  final int score;
  final bool heardNothing;
  const PronReport(this.words, this.extra, this.score, this.heardNothing);
  bool get perfect => !heardNothing && words.isNotEmpty && words.every((w) => w.state == WordState.ok);
  List<PronWord> get problems => [for (final w in words) if (w.state != WordState.ok) w];
}

const _contractions = {
  "don't": 'do not', "doesn't": 'does not', "didn't": 'did not', "can't": 'cannot',
  "won't": 'will not', "isn't": 'is not', "aren't": 'are not', "wasn't": 'was not',
  "weren't": 'were not', "haven't": 'have not', "hasn't": 'has not',
  "i'm": 'i am', "you're": 'you are', "we're": 'we are', "they're": 'they are',
  "he's": 'he is', "she's": 'she is', "it's": 'it is', "that's": 'that is',
  "there's": 'there is', "i've": 'i have', "you've": 'you have', "we've": 'we have',
  "i'll": 'i will', "you'll": 'you will', "we'll": 'we will', "let's": 'let us',
  "what's": 'what is', "i'd": 'i would',
};

const _numbers = {
  '0': 'zero', '1': 'one', '2': 'two', '3': 'three', '4': 'four', '5': 'five',
  '6': 'six', '7': 'seven', '8': 'eight', '9': 'nine', '10': 'ten',
  '11': 'eleven', '12': 'twelve', '20': 'twenty', '30': 'thirty', '100': 'hundred',
};

/// Lower-case words without punctuation; contractions and small numbers expanded.
List<String> pronTokens(String s) {
  var t = s.toLowerCase().replaceAll('\u2019', "'").replaceAll('\u2018', "'");
  t = t.replaceAllMapped(RegExp(r"[a-z]+'[a-z]+"), (m) => _contractions[m[0]] ?? m[0]!);
  t = t.replaceAll(RegExp(r"[^a-z0-9' ]"), ' ');
  final out = <String>[];
  for (final w in t.split(RegExp(r'\s+'))) {
    if (w.isEmpty) continue;
    out.add(_numbers[w] ?? w);
  }
  return out;
}

int editDistance(String a, String b) {
  if (a == b) return 0;
  if (a.isEmpty) return b.length;
  if (b.isEmpty) return a.length;
  var prev = List<int>.generate(b.length + 1, (i) => i);
  for (var i = 1; i <= a.length; i++) {
    final cur = List<int>.filled(b.length + 1, 0);
    cur[0] = i;
    for (var j = 1; j <= b.length; j++) {
      final cost = a[i - 1] == b[j - 1] ? 0 : 1;
      var v = prev[j] + 1;
      if (cur[j - 1] + 1 < v) v = cur[j - 1] + 1;
      if (prev[j - 1] + cost < v) v = prev[j - 1] + cost;
      cur[j] = v;
    }
    prev = cur;
  }
  return prev[b.length];
}

bool _similar(String a, String b) {
  final n = a.length < b.length ? a.length : b.length;
  final limit = n <= 3 ? 0 : (n <= 6 ? 1 : 2);
  return limit > 0 && editDistance(a, b) <= limit;
}

PronReport comparePron(String expected, String heard) {
  final e = pronTokens(expected);
  final h = pronTokens(heard);
  if (e.isEmpty) return const PronReport([], [], 0, true);
  if (h.isEmpty) {
    return PronReport([for (final w in e) PronWord(w, WordState.missed)], const [], 0, true);
  }
  // Align by longest common subsequence so word order counts.
  final dp = List.generate(e.length + 1, (_) => List<int>.filled(h.length + 1, 0));
  for (var i = 1; i <= e.length; i++) {
    for (var j = 1; j <= h.length; j++) {
      if (e[i - 1] == h[j - 1]) {
        dp[i][j] = dp[i - 1][j - 1] + 1;
      } else {
        dp[i][j] = dp[i - 1][j] >= dp[i][j - 1] ? dp[i - 1][j] : dp[i][j - 1];
      }
    }
  }
  final okE = List<bool>.filled(e.length, false);
  final usedH = List<bool>.filled(h.length, false);
  var i = e.length, j = h.length;
  while (i > 0 && j > 0) {
    if (e[i - 1] == h[j - 1]) {
      okE[i - 1] = true;
      usedH[j - 1] = true;
      i--;
      j--;
    } else if (dp[i - 1][j] >= dp[i][j - 1]) {
      i--;
    } else {
      j--;
    }
  }
  final words = <PronWord>[];
  for (var k = 0; k < e.length; k++) {
    if (okE[k]) {
      words.add(PronWord(e[k], WordState.ok));
      continue;
    }
    String? near;
    for (var m = 0; m < h.length; m++) {
      if (!usedH[m] && _similar(e[k], h[m])) {
        near = h[m];
        usedH[m] = true;
        break;
      }
    }
    words.add(near != null
        ? PronWord(e[k], WordState.close, near)
        : PronWord(e[k], WordState.missed));
  }
  final extra = [for (var m = 0; m < h.length; m++) if (!usedH[m]) h[m]];
  var pts = 0.0;
  for (final w in words) {
    if (w.state == WordState.ok) pts += 1;
    if (w.state == WordState.close) pts += 0.5;
  }
  return PronReport(words, extra, (pts * 100 / e.length).round(), false);
}

/// Encouraging Arabic feedback for a report.
String pronFeedback(PronReport r) {
  if (r.heardNothing) {
    return 'لم نسمع كلاماً واضحاً. اقترب من الميكروفون وانطق ببطء ثم أعد المحاولة.';
  }
  if (r.perfect) return 'ممتاز! فهم الجهاز كل الكلمات كما هي. نطقك واضح.';
  if (r.score >= 70) return 'جيد جداً! بقيت كلمات قليلة. استمع إليها بالبطيء ثم أعد المحاولة.';
  if (r.score >= 40) return 'محاولة جيدة. ركّز على الكلمات الحمراء والبرتقالية واستمع لها بالبطيء.';
  return 'لا بأس، هذه بداية. استمع للنطق البطيء، كرره بعده، ثم أعد المحاولة. التكرار هو الطريق.';
}

/// General Arabic tips for sounds that are often hard for Arabic speakers.
/// These are general hints about the word letters, not a measurement of the user's voice.
List<String> pronTips(PronReport r, {int max = 3}) {
  final tips = <String>[];
  void add(String t) {
    if (tips.length < max && !tips.contains(t)) tips.add(t);
  }

  for (final w in r.problems) {
    final s = w.word;
    if (s.contains('th')) add('th: ضع طرف اللسان بين الأسنان وانفخ الهواء (مثل think و this). ليست س ولا ز.');
    if (RegExp(r'p(?!h)').hasMatch(s)) add('p: صوت شفوي انفجاري بدون اهتزاز، ليس ب (مثل pen).');
    if (s.contains('v')) add('v: عضّ الشفة السفلى بخفة مع الأسنان العليا (مثل very). ليست ف عادية ولا ب.');
    if (s.contains('ng')) add('ng: صوت أنفي واحد في آخر الكلمة بدون g واضحة (مثل sing).');
    if (s.contains('r')) add('r: لا تُكرر اللسان كالراء العربية، ارفع اللسان دون أن يلمس سقف الفم.');
    if (s.contains('ch') || s.contains('sh')) add('sh و ch: sh مثل ش، و ch مثل تش (cheese).');
    if (s.endsWith('ed') && s.length > 3) add('ed: في آخر الفعل الماضي تُنطق t أو d أو id حسب الصوت قبلها.');
    if (s.length >= 7) add('الكلمات الطويلة: قسّمها لمقاطع وانطق المقطع المشدد بقوة (stress).');
  }
  if (tips.isEmpty && r.problems.isNotEmpty) {
    add('انطق كل كلمة بوضوح وببطء، وانتبه لآخر حرف في الكلمة فهو يضيع كثيراً.');
  }
  return tips;
}
