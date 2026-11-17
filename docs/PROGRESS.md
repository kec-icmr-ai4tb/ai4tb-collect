# Progress

Updated at the end of every stage and before every git commit. Requirements: [APP_BRIEF.md](APP_BRIEF.md).

Last updated: 2026-11-17 (Stage 3 built, tested on the PC and installed on the phone; waiting for Thiyagu's phone checklist results)

## Status

| Stage | What | Status |
|---|---|---|
| 1 | Project setup + cough recorder prototype | **Done**, tested on the phone 2026-11-14 |
| 2 | Database, form engine, EN/TA switch, visit steps 1–7, auto-save, resume | **Done**, checked on the phone by Thiyagu 2026-11-16 |
| 3 | Full cough step with quality check and retries, X-ray, review/finish (+ test-data delete) | **Built**, all PC tests pass, installed on the phone 2026-11-16. Waiting for Thiyagu's phone check |
| 4 | Records list, lab results, final classification, export ZIP | Not started |
| 5 | Workers + PIN, settings, device registration, test mode, auto-lock, encryption, audit log | Not started |
| 6 | Cloud upload, natural-cough mode | Not started |

## Done

### Stage 1
- Flutter project for Android, app ID `icmr.ai4tb.app`, `minSdk 24`, portrait only.
- Native recorder [CoughRecorder.kt](../android/app/src/main/kotlin/icmr/ai4tb/app/CoughRecorder.kt), which:
  - uses Android `AudioRecord`, with source `UNPROCESSED` when the phone supports it and `VOICE_RECOGNITION` otherwise
  - turns off auto gain, noise suppression and echo cancellation on the session and reports what it found
  - writes PCM WAV with the header taken from what `AudioRecord` actually reports
  - stops at an exact sample count (3 s ambient, 10 s cough); an early stop is allowed
  - refuses to overwrite an existing file
- Dart: WAV header parser and level measurement (pure Dart, `lib/core/audio/`), file naming that never reuses a name (`lib/core/storage/`), prototype screen with countdown ring, level meter, per-file info card, play and share (`lib/features/cough/`).
- Each WAV gets a JSON sidecar (same name, `.json`) recording audio source, effects, device, header, levels and SHA-256.
- EN/TA translation files (`lib/core/i18n/*.arb`) and a language switch in the top bar.
- Theme: light, high contrast, body text ≥ 18 sp, buttons ≥ 56 dp.
- PC tools: `dart run tool/check_wav.dart <file>` and `dart run tool/pull_recordings.dart`.
- 20 unit tests (WAV header, levels, file naming).

**Phone verification (vivo I2217, Android 16):**
- UNPROCESSED is supported and was used.
- Effects: auto gain not present on this phone; noise suppression and echo cancellation off.
- Three WAVs pulled to the PC all PASS: 44,100 Hz / 16-bit / mono / PCM, and the data sizes match the headers.
- The quiet and loud coughs kept their difference (peaks of −37.8 vs −29.6 dBFS).

### Stage 2
- Local database (drift on SQLite), [lib/core/db/](../lib/core/db/): tables `settings`, `participants`, `identifiers` (protected), `visits`, `consent`, `answers`. Timestamps stored as UTC ISO text. Schema version 1; later tables come by migration.
- Form engine, [lib/core/forms/](../lib/core/forms/): reads [visit_form_v1.json](../assets/forms/visit_form_v1.json) (version `1.0.0-draft`) and checks it on load (unique keys, EN+TA text, limits in order, show-if only refers to earlier questions, identifiers only from the registration step on). Question types: `single_choice`, `yes_no`, `yes_no_dk`, `number`, `year`, `text`, `computed` (BMI). Hard limits block; soft limits ask "Are you sure?".
- Screens: Home (today's count, unfinished count, Start, Continue, Cough recorder test), Unfinished visits list, one generic visit step screen built from the form, with progress header, Save & exit, Back/Next bar and "still to answer" line.
- Every answer is saved the moment it is given (saves run in order through a queue). The current step is saved on Back/Next, so a visit resumes where it was left.
- Study ID is made when the visit first reaches the Registration step, in one transaction, and never reused.
- Consent = No blocks Next and offers **End visit**: the visit is kept with status `ended` and reason `consent_written=no`.
- Language choice is saved in `settings` and used at the next start. Red "TEST DATA" banner on every new screen.
- 67 tests in total (47 new): form file checks, show-if/ranges/decimals/BMI/step status, database (IDs, answers, identifiers, resume, end visit), and 6 end-to-end screen tests.
- Phone check by Thiyagu (2026-11-16): all good. The BMI unit shows `kg/m²` (squared); the small ² can look like a 3.

### Stage 3
Agreed with Thiyagu before building (2026-11-16): every recording must be linked to a participant; the free recorder is hidden; no audio consent skips the cough step; test data can be deleted, real data is only set aside; max 3 cough attempts before a flagged recording is allowed; every recording detail shown on the Stage 1 card is stored in the database.
- **Visit is now 11 steps** (form `1.1.0-draft`): 8 Cough recording, 9 Chest X-ray, 10 Review, 11 Finish. Steps have a `kind` in the form file (`questions`, `cough`, `xray`, `review`, `finish`) and can be skipped with a step `showIf` (+ `skipMessage`). New question type `date` (calendar, no future dates, `minDate`, "Are you sure?" after `softMaxDaysAgo`).
- **Database schema v2** (migration from v1 tested): `audio_attempts`, `xray_files`, `visits.completed_at`. Visit status `completed` = finished and locked.
- **Cough step (8):** "Before you record" instructions, checklist questions from the form (room quiet, fan/AC off, mask removed, no talking, place), then 1) 3 s quiet-room sample, 2) 10 s cough recording. Only possible inside a visit, after the study ID exists; files are `<StudyID>_ambient_aN.wav` / `<StudyID>_solicited_aN.wav`. Back/Next/Save & exit are locked while recording.
- **Quality check** ([cough_quality.dart](../lib/core/audio/cough_quality.dart)), traffic light ✓ Good / ⚠ Check / ✕ Retry: wrong format, clipping, too quiet (peak < −45 dBFS), fewer than 3 coughs (red); noisy background (amber). Coughs are counted from 20 ms loudness frames ≥ 10 dB above the quiet-room level, bursts < 0.15 s apart merged. On the Stage 1 files: the loud-cough file finds 5 coughs (Good); the deliberately soft-cough file finds 0 (Retry). PC tool: `dart run tool/check_quality.dart <cough.wav> --ambient <quiet.wav>`.
- **Accept / Record again / flagged:** "Record again" keeps the attempt as `rejected` with the problems as the reason. After 3 attempts, a failed one can be used with a reason (`accepted_flagged`). Only one cough recording is in use; a replaced one is kept as `rejected` (`replaced`). Every attempt row stores all 15 details from the Stage 1 card plus file name, attempt, status + reason, time, operator, device, app/form version, checklist copy, background level, cough count, quality and flags, and which quiet sample it was compared with. The JSON sidecar files are no longer written for visit recordings.
- **X-ray step (9):** available Yes / No / Taken-not-received; source, date, view, place from the form. Attach by file picker (`file_picker`, no compression) or camera (`image_picker`, no size/quality options = the camera's original file). Copied byte for byte into `xray/<StudyID>_xray_N.<ext>`; SHA-256 of the original and the copy must match, else the copy is removed and an error shown. Every file is flagged `may_contain_identifiers`. The original file name is not stored (it may contain the patient's name). Files can be "set aside" with a reason (kept).
- **Review (10):** every answer by step with Edit; missing items in red; skipped steps show why; cough and X-ray summaries. "Finish visit" only when everything is complete, with a confirmation. After Edit, the Next button reads "Back to review".
- **Finish (11):** study ID large, "Visit finished", the visit is locked (answers can't change; it leaves the unfinished list).
- **Test-data delete:** Home → "Delete all test data" (only while the phone is unregistered) deletes all test visits, participants, identifiers, answers, recordings, X-rays and `PROTO_` files. Each test visit in the unfinished list, and each test recording/X-ray, also has a delete button. Real data can never be deleted: every row is checked for the test flag, and only files named `TEST-…` or `PROTO_…` are removed.
- **Cough recorder test** moved off Home into hidden Developer tools (tap the version line on Home 7 times). It now only lists its own `PROTO_` files, and no longer reacts to recordings made inside a visit.
- 101 tests in total: quality check on synthetic coughs, recording statuses, X-ray copy/checksum/numbering, test-data delete (real data untouched), database upgrade, form kinds/skip/date, and 9 end-to-end screen tests (full visit to Finish with a stand-in microphone, 3 failed attempts → flagged, no audio consent + X-ray copy, delete test data).

## In progress
Stage 3 phone check: installed on the phone; Thiyagu is going through the checklist.

## Known issues
- **Recording levels are low** with the raw microphone (cough peaks around −30 to −38 dBFS; quiet room around −65 to −71 dBFS by the frame measure). The quality-check limits in `QualityLimits` are a draft from three test files and must be tuned on real participant coughs. Soft coughs currently fail as "fewer than 3 coughs"; after 3 attempts the worker can use a flagged recording.
- If audio consent is changed to No after recordings were made, the recordings stay on the phone (never deleted) but the cough step is skipped. The Stage 4 export must leave out audio unless `consent_audio_storage = yes`.
- If the app is closed during a recording, the WAV file may be left without a database row. It is kept on disk, never deleted.
- The X-ray photo guidance is a tip card shown before the camera opens, not an overlay on the camera view (that would need a custom camera screen).
- Amending a finished (locked) visit is not possible yet; it comes with the audit log.
- When the app is opened from the PC (`adb shell monkey`), Flutter logs "Intent verification failed … will be IGNORED in release builds". Harmless for debug builds; check the launch behaviour before making the first release build (see Flutter's "stricter Android entrypoint intent verification" note).
- Stage 3 was installed on the phone on 2026-11-16 over the Stage 2 app; the database upgraded to v2 with all data and the `PROTO_` recordings kept. A copy of the phone's database from before the update was saved on the PC (scratchpad, temporary).
- **Tamil text is an unreviewed draft.** It needs a native Tamil-speaking clinician or staff member (APP_BRIEF §12).
- **The visit form is a draft.** Questions, choices and limits came from APP_BRIEF §5 and need clinician review. Temperature is in °F and socioeconomic status is one placeholder question (lower / middle / upper / don't know), both chosen by Thiyagu for now.
- **Everything entered now is test data.** Until Settings/device registration (Stage 5) exists, the site is `HUB`, the operator is `DEV`, and all participants are flagged test with IDs `TEST-HUB-0001`, …
- Answer edits are not yet written to an audit log (Stage 5). Answers are updated in place while a visit is open.
- If the form version changes in a later app update, an unfinished visit continues with the new form. Each answer still stores the version it was saved with. Keeping old form files to reopen old visits may be needed later.
- The hidden cough recorder test still saves its WAVs as `PROTO_…` with JSON sidecars. These are practice files and are removed by "Delete all test data".
- Sharing a WAV through some apps (e.g. WhatsApp) may recompress it. For checking recordings, use `tool/pull_recordings.dart`.
- Open questions for the PI and clinicians are still pending (APP_BRIEF §16).

## Decisions
- **App ID `icmr.ai4tb.app`** (chosen by Thiyagu). Permanent: changing it would orphan data on the phones.
- **Native `AudioRecord` instead of the `record` package**, so the app can confirm UNPROCESSED support, record which source was used, and confirm the effects are off.
- **Flutter 3.50 moved Material into the `material_ui` package.** Import `package:material_ui/material_ui.dart`, not `package:flutter/material.dart` (deprecated).
- The generated `app_localizations*.dart` files are excluded from the analyzer, because they use the deprecated delegates. `app.dart` uses `GlobalMaterialLocalizations.delegates` from `material_ui`.
- `compileSdk = 37`, because `permission_handler_android` requires it. `targetSdk` follows Flutter's default.
- File names are `<StudyID>_<type>_a<N>.wav`; N is always one higher than any attempt on disk, and gaps are never filled.
- `.gitignore` (Thiyagu's additions) ignores participant data, `*.wav`, medical images and secrets. Because it ignores any folder named `data/`, `dataset/` etc. **at any depth**, never give source-code folders those names (e.g. use `lib/core/db/`, not `lib/core/data/`). Test WAVs are built in code, not stored as files.

- **Answer codes:** choices are stored as fixed codes (`yes`, `no`, `dont_know`, …). An optional question left empty when the worker presses Next is stored as `not_answered`. A question hidden by show-if keeps any earlier value in the database but is ignored (to be exported as `not_applicable`). An entry that breaks a hard limit is not stored (the value is cleared) and Next stays blocked.
- **Identifiers** are marked `"store": "identifiers"` in the form file and go only to the `identifiers` table. Clearing the box removes the row.
- Visits stay `in_progress` until Finish; Stage 2 visits left at step 7 continue at the cough step.
- **Deleting:** only test data can be deleted (the user needs a clean practice dataset). Real recordings and X-rays are only ever set aside (`rejected` + reason), never deleted.
- **One cough recording in use per visit;** the quiet-room sample in use is the latest one, and each cough attempt records which quiet sample it was compared with.
- **Plan agreed for Stage 4:** Records table on the phone (key columns), logged "Amend" for finished visits with the audit log moved into Stage 4, "Exclude participant" + reason instead of deleting rows, and "Add cough recording" for an already-finished participant.
- Widget tests use stand-ins for the microphone, permission and file picker (`test/helpers/fake_devices.dart`). Real file reads/writes in widget tests need `_settleFiles` (they don't run on the test's fake clock). Live database queries (`watch…().first`) hang in widget tests; check the screen or use `get()` instead.
- The generated database code `lib/core/db/app_database.g.dart` is committed. After changing `tables.dart`, run `dart run build_runner build`.
- Riverpod's automatic retry is turned off (`ProviderScope(retry: …)`), so errors show at once.
- Widget tests close the app at the end (`_close(t)`, also registered with `addTearDown`), so drift's live queries can finish closing. Without it a test fails with "pending timers", and after a failed test the rest hang.

## Dev environment notes
- Gradle needs IPv4 on this PC: `-Djava.net.preferIPv4Stack=true` is set in `android/gradle.properties`. Without it, downloads time out.
- Android NDK 28.2.13676358 was installed by hand into `Sdk/ndk/` from the official r28c zip, because the new Android CLI (`android sdk install`) stalled.
- Java for command-line Gradle: `C:\Program Files\Android\Android Studio\jbr`.

## Next step
Thiyagu goes through the Stage 3 checklist on the phone (already installed) and reports what passes. Fix anything that fails. Pull a few real cough recordings to the PC and tune `QualityLimits` with `tool/check_quality.dart`. Then, after the go-ahead, Stage 4: records table, lab results, final classification, export ZIP (plus the agreed amend/exclude/add-recording items).
