# Review checklist (Gemini reviews #1-#5), status as of v0.4.5 build
Legend: DONE / NOT REAL / OPEN (v0.4)

## #1 gap list
- SRS for weak words: DONE (SM-2 cards + review tab + missed items repeat in lesson)
- Varied exercises: DONE (mcq, fill, build, match, listen, speak) + v0.3 picture types, spelling
- Streak/XP/levels: DONE (+ one free missed day in v0.3)
- CEFR levels: DONE (A1-C2, 151 units)
- Grammar explanations + dialogues before exercises: DONE (63 topics, 12 dialogues)
- Self-assessment writing/speaking: PARTLY (checklists + timers); model answers DONE (4 Task 2 models + criteria)
## #2
- Fast matching/visual MCQ/cloze: DONE (match, picture MCQ, fill)
- Instant error correction with explanation: DONE (why line per exercise type)
- SM-2 re-ask in different forms: DONE (retry uses a different form of the item)
- Streak freeze: DONE (1 free day, not a stored balance)
- Daily challenge: DONE (10 questions, +30 XP once a day at 70%+); weekly: OPEN
- Visual path map: OPEN
- Consistent pronunciation not device dependent: NOT POSSIBLE free (device TTS; speed control added)
- B2-C2 academic/idiom vocab: PARTLY (120 academic words); idioms OPEN
- Connected dialogues formal/informal: PARTLY (12 dialogues); formal/informal OPEN
- Study plan with target date: DONE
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
- transMcq distractor length: DONE
- main.dart mounted: DONE; friendly init error screen: DONE; NotoArabicTest fallback: NOT REAL (system Arabic font used)
- Wrong answers replayed in lesson: DONE (once); explanation: DONE
- Weak words into practice screens: DONE (my weak words card)
## #4 UI part 1
- exercise_view match _enOf duplicate meanings: DONE (unique meanings in matchSet)
- _feedback options range: NOT REAL (answer index validated in tests)
- Timer(14s) cancel: DONE
- Key per exercise: NOT REAL (ValueKey per position already)
- Factory re-created in build (home): checked, factories are created on tap, not in build
- placement formula: NOT REAL (perfect score reaches C2)
- profile _dayName: NOT REAL (2020 base matches todayNum)
- review tap speaks: DONE (intro and review)
- models fromJson safe casts: OPEN (content validated by tests)
- speakScore order-aware: DONE (+ test)
- reminders tz fallback: DONE (Asia/Riyadh)
## #5 games etc
- Speed round Random, feedback: DONE (0.3.1)
- Memory empty guard: DONE
- Share channel handled in MainActivity: DONE (Intent.ACTION_SEND, falls back to clipboard)
- WritingPage target explicit: OPEN
- QuizBlock didUpdateWidget: NOT REAL (new widget per page)
- allWords level guard: DONE
- Unify XP/daily goal/challenges: PARTLY (challenge XP goes through the same XP log)
- Dialogues role-play/add to review: DONE
- Model answers, per-skill readiness: DONE (mastery bars by lesson completion, not an exam score)
## #6 runner/db/state/dictionary/rich/settings
- retried wrong answer requeue, gradeCard on retry: DONE
- ValueKey hashCode: DONE (stable key)
- db batching: NOT REAL at this scale
- badges snapshot: OPEN (minor)
- dictionary ranking before cap: DONE (exact, prefix, contains; no early cap)
- rich.dart unknown tags fallback: DONE
- RadioGroup compiles: DONE (CI analyze + APK built with it)
## Later suggestions
- Content audit (v0.4): 186 sentences removed (sensitive, political, violent, off-tone), 158 Arabic punctuation fixes, 181 unsuitable word examples replaced or blanked. Sentences come from Tatoeba (CC BY 2.0); Arabic translations are community-made and were checked by rules, not by a human translator.
- Still OPEN: idioms list, weekly challenge, visual path map, formal/informal dialogues, a human read of B2-C2 Arabic translations, real-phone testing.
## #7 (review of v0.4.0 files)
- audit_content.py plural nationality words, "so " pattern, closing bracket in fix(): DONE (v0.4.1; rerun changed no data)
- fromQ guard for empty options / answer out of range: DONE (clamped)
- alt() keeps cardId and topic: NOT REAL (alt builds through the same factory call with the same word id and topic)
- WritingPage model must be a String: DONE (type check)
- Daily challenges: already DONE in v0.4.0 (weekly challenge still OPEN)
- Visual path map between units and levels: OPEN
- _picOption ex.answer guard: NOT REAL (it only compares i == ex.answer, no indexing)
- _intro with empty introWords: DONE (guard added, skips to the exercises)
## #8 (CI/test/service files)
- content_repo null-safe reads of w/s/q/h: DONE (v0.4.3)
- reminders hour/minute clamp: DONE (v0.4.3)
- shots_test: label taps already check the label exists first (NOT REAL); font file existence check: DONE; dictionary is an AppBar button (test only taps labels that exist)
- build.yml pushes APK on each main push: kept as is. The download link depends on it and a change could break the Pages link; history growth accepted for now.
## #9 (home/review/profile/practice)
- profile division guard: DONE (units empty guard; every level has 15+ units so it never happened)
- review empty state buttons: NOT REAL (it already has "تدريب نقاط الضعف" and "تحديث")
- levelNamesAr null-safe in home/study_plan: DONE; repo.levels[...]! in practice/home: NOT REAL (all six codes are always loaded)
- current unit badge on the path: OPEN (optional)
## #10 (state/db/study_plan)
- unitUnlocked bounds guard: DONE
- SRS interval >= 0 in gradeCard: NOT REAL (sm2 interval is at least 1 day, clamp 1..3650)
- study_plan finished text (remaining == 0) and date-reached text: DONE
- levelNamesAr null-safe: DONE (#9)
- lib file list sent to Main (all 27 files); settings.dart and dictionary.dart exist.
## #11 (final round)
- onboarding placement can never reach top level: NOT REAL (24 answers all right gives 144/25 = 5 = C2); added t<=0 guard and clamp to levelCodes length; _startIndex simplified: DONE
- sm2 quality clamp: DONE (assert replaced by clamp); interval already clamped 1..3650
- settings reminder-time SnackBar: DONE
- grammar_hub stable id (FNV hash instead of hashCode): DONE; search by level/description: OPEN (minor)
- quiz_block empty qs guard: DONE
- Thanks and sources screen (sadaqa jariya note, Tatoeba CC BY 2.0 FR, Wiktionary CC BY-SA 4.0, wordfreq Apache 2.0): DONE (Settings > About, renamed "شكر ومصادر")
## #12
- build.gradle.kts without key.properties: DONE (release config only if key.properties exists; falls back to debug signing locally; CI unchanged)
- Dictionary glosses for very common words: DONE (about 150 hand-written entries for ~130 common words in tools/dict_overrides.tsv replace the raw Wiktionary rows; rest of the dictionary is still raw Wiktionary)
- prep.json strategy truncated: NOT REAL (the sample file was cut by my sampling script; all 8 entries are complete; test added)
- Arabic sentences: DONE (best friend, TV sets, stray ىَ forms, 9 missing/wrong ؟ or . marks); full human review of translations still OPEN
## #13
- Due badge refresh on early exit from review/lesson: DONE (refresh after every card grade and after intro cards are added)
- ensureCard loop without await: DONE (sequential, awaited)
- audit_examples.py exec: DONE (normal import; audit_content.py has a main guard)
- docs/index.html version text 0.2.0: DONE (0.4.5)
## v0.4.6
- Welcome glow on every launch (sadaqa jariya note, fade in, soft pulse, fade out after about 6.5 s, ignores touches): DONE

## v0.4.7
- Dictionary typography cleanup: removed stray space before Arabic comma/semicolon in 7,693 glosses (plus 73 hand-written override glosses, same fix, meanings untouched); verified typography-only diff, all other columns byte-identical: DONE
- Checked Gemini's duplicate-merge and notes-column claims against dict.tsv: no exact duplicates exist (1,732 repeated words are legit homograph entries with different POS/gloss, kept); 27 Latin parenthetical notes are intentional hand-written overrides, kept: DONE

## v0.4.8
- Dictionary: removed 35 vulgar/slur rows, fixed 60 wrong or vulgar glosses, closed 7 broken IPA strings; 19,938 to 19,903 rows, 4 columns each, overrides untouched: DONE
- dialogues.json: answer positions no longer cluster at option 2 (spread 0/1/2), 7 option sets rebalanced in length; all answers checked against the lines: DONE
- grammar_extra.json: 15 rules, tags and [[ ]] {{ }} tokens balanced, answer positions spread, one nonsense distractor and one stray-space question fixed: DONE
- prep.json: all reading/listening answers checked against the texts; l4 gender-based question replaced (text has no gender); 2 mcq option sets rebalanced; positions spread; writing items without model are intentional open exercises (app guards for missing model): DONE
- emoji.json: removed 33 risky/unclear keys (incl. stupid, prison, jail, neck), replaced 22 with emoji that render on older Android, added 15 animal keys; keys already lowercase/trimmed: DONE
- Note: tools/gen_dialogues.py and tools/gen_grammar.py regenerate the old JSON; do not re-run them over the fixed files.

## v0.4.9
- Dictionary: Gemini points checked. Same word+POS conflicts: none exist (drunkard, oppressor, outcast have different POS). Real: wrong drunkard gloss and 8 odd glosses fixed (lightsaber, tumbler, feed, nourish, supply, outcast, oppressor adj): DONE
- Dictionary tab added to the bottom navigation (6 tabs); 57 double-space headwords fixed; sewage/longevity/harmless fixed; 7 truncated "a <adjective>" fragment rows removed; "a/an" headwords kept (326, not 79, searchable as is): DONE

## v0.5.0
- Pronunciation check (lib/core/pron.dart, lib/ui/pron_sheet.dart): mic in dictionary, review cards, new-word cards, speaking exercise; word-by-word green/orange/red, slow TTS, retry, Arabic feedback and tips, honest note, on-device first with opt-in online, graceful no-STT and no-permission messages; unit tests in test/pron_test.dart: DONE
- Dictionary validation: tools/validate_dict.py plus test/dict_valid_test.dart (runs in CI): DONE
- Dictionary: 6 more rows removed (bullshit, boner, midget, gypsy, cripple verb), 4 glosses fixed (suicide attack, terrorism, wild ass, excommunicated): DONE
- Spelling review: commit adultery = زنى (verb) and adultery = زنا (noun) are both correct by part of speech; no change needed: DONE
- [ ] v0.5.0 content: no vulgar/violent/sexual/religiously sensitive items in packs or sentences (57 words + 12 sentences removed, 27 examples and 14 sentences neutralized, see tools/flagged_terms.txt)
- [ ] pack glosses match their Arabic example (71 fixed); 113 empty examples filled; prep.json writing items all have a model; American spelling applied (note in IELTS strategy)
- [ ] v0.5.1: 5 new grammar lessons (have got, few/little/enough, phrasal verbs, reporting passive, reduced relatives) with per-question Arabic explanations (field "why", shown after a wrong answer); plus 324 more explanations (Gemini wording, each checked against the answer key by me)
- [ ] v0.5.1: 47 pack rows fixed from Gemini review of review_pack_4-6 (tools/fix_pack_review.py): glosses, typos, name/number mismatches, vulgar/religious/violent examples replaced
- [ ] v0.5.2: after every lesson (vocab, sentences, listen, speak; all levels) a "تمرين نطق كلمات الدرس" button opens a per-item check: mic, per-word result with the expected word. Limit text states it compares recognized words, not sounds. Needs a real-device test.
- [ ] v0.5.3: welcome note shortened to 4 s (2 pulses), wording "عن صاحبه وعن والدته", touches still ignored
- [ ] v0.5.3: study plan. Minutes goal 10/15/20/30/50/60 + intensive (x1.5) in Settings; active-time counter (app open and screen touched in the last 60 s, stored on device, no tracking); Home card with progress ring and "ابدأ جلسة اليوم" (reviews first, then next lessons/unit test, sized to the remaining minutes, asks to continue between lessons); daily reminder (id 1, repeats) plus one-time evening nudge 2 h later (id 2) that is re-armed on every app open and moved to tomorrow once the goal is done; honest limits text (Android 13 permission, battery savers, nudge not guaranteed if the app is not opened for days). Pure logic tested in test/v053_test.dart. Needs a real-device test for notifications.
- [ ] v0.5.4: new dua wording in the welcome note and in the "شكر ومصادر" green box ("إن نفعك فادعُ لوالدته بالرحمة وادعُ له بالتوفيق وتيسير حاله"); welcome note 4.5 s so the longer text is readable; CI now runs v053_test and renders screenshots (artifact "shots") for the UI audit
- [ ] v0.5.5: onboarding now picks the minutes goal (10/20/30/60) and sets the XP goal from it (was XP values labelled as minutes); Home shows "نقاط اليوم" as secondary; intensive rounds to a multiple of 5 (15 -> 25) and Settings shows the effective minutes; picture-load failure no longer blocks startup; resume refresh wrapped in try/catch; dialog uses its own context + clearer text; home path uses EdgeInsetsDirectional + ellipsis; unitUnlocked bound fixed; reminders init logs errors; startup error text; About wording; chip Wrap runSpacing. Rejected: "وويكاموس" is correct Arabic (kept); dictionary stays in the tab and the AppBar icon (quick access from any tab); repo.levels[unit.level]! in UnitPage (levels come from the bundled content, never null).
- [ ] v0.5.6: startup no longer stuck on the spinner if the first refresh fails (defaults, then reminders re-armed in try/catch); nudge minute clamped to 0..1439; shots test HOME fallback. Gemini 6:40 review: points 1-3 real, point 4 (wording) rejected, point 5 checked: nudge text and session card use the effective (intensive) goal, and a failed reminders init stays retryable (_init only set on success).
- [ ] v0.5.6 (Gemini 6:41 review): XP goal is now always minutes x 3 (no separate dropdown, fixes the dropdown showing 50 while another value was stored); rearmReminders cancels both notifications when reminders are off. Rejected: study-seconds race (writes are 15 s apart and each is a single quick SQLite write), _finish await/mounted (button handler, nothing after it uses context), session context after awaits (mounted is checked before every push/dialog).
- [ ] v0.5.7 (Gemini 6:56 review): onboarding placement checks mounted before setState; onboarding finish wraps permission/reminder scheduling in try/catch so it cannot block; Arabic fix 'لأيام' in the reminder note. Rejected: cancel() calling init() (harmless), 'مراجعة ومصححة' kept, dictionary in both places kept, reminder-time row already shows the time in the switch above it, level change from later onboarding steps not added (can be redone from Settings is NOT available; placement is optional and Home start index is reachable by all unlocked units).
