# English Zero — English من الصفر

تطبيق أندرويد مجاني لتعليم الإنجليزية من الصفر إلى الاحتراف للناطقين بالعربية.
A free Flutter app that teaches English to Arabic speakers, from zero (A1) to C2.

## المحتوى / Content

- 151 units across six CEFR levels (A1, A2, B1, B2, C1, C2): 15 / 27 / 31 / 32 / 24 / 22.
- Every unit: vocabulary lessons, an Arabic-explained grammar lesson with questions,
  sentence building, listening/dictation and speaking practice.
- 3,000+ validated vocabulary entries with real example sentences, plus an offline
  English–Arabic dictionary of ~20,000 words (`app_f/assets/dict.tsv`).
- SM-2 spaced repetition, XP, streaks and badges; works fully offline.

All content is original, generated from open data:
[Tatoeba](https://tatoeba.org) sentence pairs and
[Wiktionary](https://kaikki.org) (kaikki.org) dictionaries.

## Layout

- `app_f/` — the Flutter app (`lib/`, `test/`, `android/`, generated content in `assets/content/`).
- `app/assets/data_a.js`, `app/assets/data_b.js` — hand-written unit data (levels and topics).
- `dl.sh` — downloads the open-data sources (Tatoeba + kaikki/Wiktionary exports).
- `export_units.js`, `gen.py`, `extra1.py`–`extra3.py` — content pipeline: raw units →
  per-level JSON in `app_f/assets/content/` (151 units).
- `data/` — intermediate artifacts (`units_raw.json`, `dict2.json`, `vocab_validated.json`).
- `docs/` — the download page served by GitHub Pages.
- `.github/workflows/build.yml` — builds the signed release APK, updates `docs/english-zero.apk`
  and attaches the APK to a GitHub Release.

## Build

Needs JDK 17, Flutter 3.50.1 and Android SDK 34+.

```bash
cd app_f
flutter pub get
flutter test            # 14 tests (engine + headless render smoke test)
flutter build apk --release
```

Release signing uses `android/key.properties` + `android/app/upload.jks`, which are
intentionally **not** in this repo (they are injected from Actions secrets during CI builds).

## Download

https://radreplies-sa.github.io/english-zero/
