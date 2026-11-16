# Progress

Updated at the end of every stage and before every git commit. Requirements: [APP_BRIEF.md](APP_BRIEF.md).

Last updated: 2026-11-16 (Stage 2 built and tested on the PC; phone check pending)

## Status

| Stage | What | Status |
|---|---|---|
| 1 | Project setup + cough recorder prototype | **Done**, tested on the phone 2026-11-14 |
| 2 | Database, form engine, EN/TA switch, visit steps 1–7, auto-save, resume | **Built**, all PC tests pass 2026-11-16. Waiting for the phone check |
| 3 | Full cough step with quality check and retries, X-ray, review/finish | Not started |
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

## In progress
Stage 2 phone check (install on the phone and Thiyagu's checklist).

## Known issues
- **Recording levels are low** with the raw microphone (cough peaks around −30 to −38 dBFS; room ambient around −57 dBFS). This is expected with no gain applied, but Stage 3's "too quiet" threshold must be set from real cough recordings, not guessed.
- **Tamil text is an unreviewed draft.** It needs a native Tamil-speaking clinician or staff member (APP_BRIEF §12).
- **The visit form is a draft.** Questions, choices and limits came from APP_BRIEF §5 and need clinician review. Temperature is in °F and socioeconomic status is one placeholder question (lower / middle / upper / don't know), both chosen by Thiyagu for now.
- **Everything entered now is test data.** Until Settings/device registration (Stage 5) exists, the site is `HUB`, the operator is `DEV`, and all participants are flagged test with IDs `TEST-HUB-0001`, …
- Answer edits are not yet written to an audit log (Stage 5). Answers are updated in place while a visit is open.
- If the form version changes in a later app update, an unfinished visit continues with the new form. Each answer still stores the version it was saved with. Keeping old form files to reopen old visits may be needed later.
- The Stage 1 cough recorder test still saves its WAVs with the placeholder study ID `PROTO`. The real cough step comes in Stage 3.
- The JSON sidecars are temporary. Stage 3 moves recording metadata into the database (`audio_attempts`).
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
- Visits stay `in_progress` after step 7 (current step = 7), so Stage 3 can carry them on to the cough step.
- The generated database code `lib/core/db/app_database.g.dart` is committed. After changing `tables.dart`, run `dart run build_runner build`.
- Riverpod's automatic retry is turned off (`ProviderScope(retry: …)`), so errors show at once.
- Widget tests must call `_close(t)` at the end, so drift's live queries can finish closing (otherwise "pending timers").

## Dev environment notes
- Gradle needs IPv4 on this PC: `-Djava.net.preferIPv4Stack=true` is set in `android/gradle.properties`. Without it, downloads time out.
- Android NDK 28.2.13676358 was installed by hand into `Sdk/ndk/` from the official r28c zip, because the new Android CLI (`android sdk install`) stalled.
- Java for command-line Gradle: `C:\Program Files\Android\Android Studio\jbr`.

## Next step
Connect the phone, install Stage 2 with `flutter run` (after Thiyagu's OK), and go through the Stage 2 checklist. Then, after the go-ahead, Stage 3: full cough step with quality check and retries, X-ray, review and finish.
