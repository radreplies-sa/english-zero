# Review checklist (Gemini reviews #1-#5), status as of v0.3.1 build
Legend: DONE / NOT REAL / OPEN (v0.4)

## #1 gap list
- SRS for weak words: DONE (SM-2 cards + review tab + missed items repeat in lesson)
- Varied exercises: DONE (mcq, fill, build, match, listen, speak) + v0.3 picture types, spelling
- Streak/XP/levels: DONE (+ one free missed day in v0.3)
- CEFR levels: DONE (A1-C2, 151 units)
- Grammar explanations + dialogues before exercises: DONE (63 topics, 12 dialogues)
- Self-assessment writing/speaking: PARTLY (checklists + timers); model answers OPEN
## #2
- Fast matching/visual MCQ/cloze: DONE (match, picture MCQ, fill)
- Instant error correction with explanation: OPEN
- SM-2 re-ask in different forms: OPEN
- Streak freeze: DONE (1 free day, not a stored balance)
- Daily/weekly challenges: OPEN
- Visual path map: OPEN
- Consistent pronunciation not device dependent: NOT POSSIBLE free (device TTS; speed control added)
- B2-C2 academic/idiom vocab: PARTLY (120 academic words); idioms OPEN
- Connected dialogues formal/informal: PARTLY (12 dialogues); formal/informal OPEN
- Study plan with target date: OPEN
- Data pipeline checks: DONE (no empty/bad chars; 117 duplicate sentences across lessons, harmless)
- Answer tolerance (case, spaces, contractions): DONE
- Progress vs SM-2 state: NOT REAL (separate tables, saved per answer)
- Large JSON loading: NOT REAL (assets are small, ~1 MB total)
- Audio/timer leaks: DONE (listen timer, speed/memory timers cancelled on dispose)
## #3 gen.py/srs/exercises/main
- gen.py hardcoded paths/with/parse_q: NOT NEEDED (one-off build script, content already generated and validated)
- freeze balance stored: NOT REAL (one free day per streak)
- normEn both sides: DONE (applied to both)
- RangeError in forUnitTest/forLevelExam/placement: NOT REAL (every level has >=15 units; tests validate)
- wordToPic Pics.of!: NOT REAL (only called after hasPic check)
- transMcq distractor length: OPEN (minor)
- main.dart mounted: DONE; friendly init error screen: OPEN; NotoArabicTest fallback: NOT REAL (system Arabic font used)
- Wrong answers replayed in lesson: DONE (once); explanation: OPEN
- Weak words into practice screens: OPEN
## #4 UI part 1
- exercise_view match _enOf duplicate meanings: DONE (unique meanings in matchSet)
- _feedback options range: NOT REAL (answer index validated in tests)
- Timer(14s) cancel: DONE
- Key per exercise: NOT REAL (ValueKey per position already)
- Factory re-created in build (home): OPEN (check)
- placement formula: NOT REAL (perfect score reaches C2)
- profile _dayName: NOT REAL (2020 base matches todayNum)
- review tap speaks: OPEN (UX)
- models fromJson safe casts: OPEN (content validated by tests)
- speakScore order-aware: OPEN
- reminders tz fallback: OPEN
## #5 games etc
- Speed round Random, feedback: DONE (0.3.1)
- Memory empty guard: DONE
- Share channel handled in MainActivity: DONE (Intent.ACTION_SEND, falls back to clipboard)
- WritingPage target explicit: OPEN
- QuizBlock didUpdateWidget: NOT REAL (new widget per page)
- allWords level guard: DONE
- Unify XP/daily goal/challenges: OPEN
- Dialogues role-play/add to review: OPEN
- Model answers, per-skill readiness: OPEN
## #6 runner/db/state/dictionary/rich/settings
- retried wrong answer requeue, gradeCard on retry: OPEN
- ValueKey hashCode: OPEN
- db batching: NOT REAL at this scale
- badges snapshot: OPEN (minor)
- dictionary ranking before cap: OPEN
- rich.dart unknown tags fallback: OPEN
- RadioGroup compiles: DONE (CI analyze + APK built with it)
