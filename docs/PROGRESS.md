# Progress

Updated at the end of every stage and before every git commit. Requirements: [APP_BRIEF.md](APP_BRIEF.md).

Last updated: 2026-11-18 (Stage 5 part 5a built: new theme, fonts, icons, movements, 13 people/scene pictures in a hidden Style gallery. Waiting for Thiyagu's go-ahead to install, then his approval of the pictures on the phone)

## Status

| Stage | What | Status |
|---|---|---|
| 1 | Project setup + cough recorder prototype | **Done**, tested on the phone 2026-11-14 |
| 2 | Database, form engine, EN/TA switch, visit steps 1–7, auto-save, resume | **Done**, checked on the phone by Thiyagu 2026-11-16 |
| 3 | Full cough step with quality check and retries, X-ray, review/finish (+ test-data delete) | **Done**, phone check by Thiyagu 2026-11-18 ("all is working") |
| 4 | Records list, lab results, final classification, export ZIP | **Done**: 4a records, amend, exclude, audit log, add recording; 4b lab results + final classification; 4c export ZIP + PC check tool. Installed 2026-11-18 (database upgraded v2 → v4), phone check by Thiyagu: all working |
| 5 | Workers + PIN (Worker/Admin roles), setup wizard, settings, device registration, test mode, auto-lock, encryption, screenshot block, **design upgrade** (audit log moved to 4a) | **In progress** (plan: [STAGE5_PLAN.md](STAGE5_PLAN.md), parts 5a–5e). 5a built and tested on the PC 2026-11-18; not yet on the phone |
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

### Stage 4a (records, amend, exclude, audit log)
Plan agreed with Thiyagu (2026-11-17): Stage 4 in three parts (4a records/amend/exclude/audit, 4b labs + final classification, 4c export ZIP), each checked on the phone. Thiyagu left the open choices to Claude; see Decisions.
- **Database schema v3** (migrations from v1 and v2 tested; [schema_v2.sql](../test/core/db/schema_v2.sql) is the Stage 3 layout): new `audit_log` table; participants get `excluded`, `excluded_reason`, `excluded_at`, `excluded_by`.
- **Audit log** ([audit_repository.dart](../lib/core/db/audit_repository.dart)): who, when, phone, app version, form version, action, what (question key or file name), old → new, note and reason code. Written in the same transaction as the change. **Identifier values are never written to it**, only "added / changed / removed". Logged actions: answer amended, identifier amended, participant excluded / included again, recording added, recording status changed, X-ray added, X-ray set aside. While a visit is still open, edits are not logged (as before); everything after Finish is.
- **Records** (Home → Records): every visit, newest first, with study ID, status badge (Finished / In progress / Ended), Excluded and TEST badges, study group, start date, cough recording (✓ / ⚠ flagged / none), X-ray file count and number of changes after finishing. Search by study ID (or just its number, e.g. `12`), filters All / In progress / Finished / Ended / Excluded.
- **Record screen:** status, start and finish times, who entered it on which phone, form version; every answer by section (read-only); "Continue this visit" for unfinished ones; the change history; Exclude / Include again.
- **Amend** (finished visits only): tap Amend on a section, pick a reason (wrong answer entered / new information / corrected from records or by the doctor / new recording or X-ray needed / other), change the answers, Save changes → a confirmation lists every old → new, warns about unusual values and about other sections that would then need answers. The same rules as the visit apply (limits, required answers, consent must stay Yes). Optional answers left empty are stored as `not_answered`; BMI is recalculated; changing the study group also updates the participant.
- **Add a cough recording / X-ray to a finished visit:** Amend on the cough or X-ray section shows the same recorder or X-ray attach as in the visit. Recordings and files are saved at once (raw data is never held back) and every step is logged with the amend reason. Accepting a new cough recording sets the old one aside as `replaced` (kept).
- **Exclude participant:** reason (withdrew consent / not eligible or wrong group / entered twice / serious data problem / other) + confirmation. Nothing is deleted; it can be undone with "Include again" (+ reason), also logged.
- **Free-text warning:** every free-text answer box now shows "⚠ Do not write names, phone numbers or addresses here."
- "Delete all test data" also removes test audit-log entries (real ones are never touched).
- 114 tests in total (13 new): amend/identifier/cohort/exclude logging, no identifier values in the log, recording and X-ray logging, test-data delete keeps real log entries, records list summary, both database upgrades, and 2 end-to-end screen tests (finish → Records → amend age and phone → exclude → filters/search; add a new cough recording to a finished visit).

### Stage 4b (lab results, X-ray reading, final classification)
- **Lab form file** [lab_form_v1.json](../assets/forms/lab_form_v1.json) (form `labs`, version `1.0.0-draft`), same format and checks as the visit form. Step 1 "Lab test" is filled once per test: test (CBNAAT/GeneXpert, TrueNat, ZN smear, fluorescent smear, culture LJ, culture MGIT, other), sample (sputum spot / early morning, induced sputum, BAL, other), sample date, result (MTB detected / not detected / invalid / error / not ready yet), culture result (positive MTB / positive NTM / negative / contaminated / not ready yet), rifampicin resistance (NAAT only, once there is a result), smear grade (smears only), result date (only once there is a result), notes. Steps 2–3 are filled once per participant: radiologist's X-ray reading (normal / abnormal suggests TB / abnormal other / not read, + date), final classification (confirmed pulmonary TB / clinically diagnosed TB / not TB + what instead / indeterminate), date, notes.
- The visit form is now `1.1.1-draft`: the only change is a `role` on the audio consent question, so the export finds it from the form file.
- **Database schema v4** (upgrade from v1, v2 and v3 tested; [schema_v3.sql](../test/core/db/schema_v3.sql) is the 4a layout): `lab_results` (one row per test, answers as JSON with the form version, status kept / set aside + reason), `final_classification` (one row per participant), `exports`, and `participants.exported_at`.
- **Home:** new count tiles "Lab results pending" and "Not yet exported", new buttons "Add lab results" and "Export dataset".
- **Lab results list** (Home → Add lab results): everyone with a finished visit, "Lab results pending" first (filter Pending / All), search by study ID or number, badge with the final classification once entered.
- **Participant lab screen:** final classification card (or "Enter X-ray reading and final classification"), lab test cards (Amend, Set aside), "Add a lab test", link to the visit record, change history of lab entries only.
- **Entering:** the first entry is saved after a short confirmation and logged as "First entry". Any later change needs a reason (wrong answer / new information / corrected from records / other); the confirmation lists every old → new, and each change goes in the audit log. A wrong lab test is **set aside** with a reason (entered for the wrong participant / entered twice / other), never deleted. Optional answers left empty are stored as `not_answered`; answers to questions that are not shown are not stored.
- **Pending:** a participant shows "Lab results pending" (records list, record screen, Home count) until the final classification is entered. Excluded participants are not counted as pending.
- Records list: "Lab results pending" badge and filter, number of lab tests. Record screen: lab box with the classification and a "Lab results" button. The filter chips now wrap onto two lines (6 filters did not fit in one row).
- Lab entries can only be added once the visit is finished. "Delete all test data" also removes test lab entries.

### Stage 4c (export ZIP)
- **Export screen** (Home → Export dataset): choose Study data or Test data (with counts; test data is chosen automatically while there is no study data), "Include X-ray files" switch (on by default, with the warning that X-rays may show the name), what will be included (finished visits; excluded ones marked; unfinished visits not included), "Create export file", then **Save to Downloads (for USB)** and **Share**. Earlier exports are listed with date, size, count and the same buttons.
- **Export ZIP** ([dataset_exporter.dart](../lib/core/export/dataset_exporter.dart)), structure as in APP_BRIEF §10: folder `export_<site>_<date>` (`TEST_export_…` for test data, in its own file), zip file `<folder>_<HHmmss>.zip`:
  - `manifest.csv`: one row per participant with a finished visit: study ID, site, test flag, excluded + reason, visit context (operator, phone, Android, app and form versions, start and finish times), every visit question by its form key (no identifiers), cough summary (file, status, quality, coughs, levels, audio source), X-ray files, lab test count, lab status (pending / classified), X-ray reading and final classification, number of changes after finishing.
  - `lab_results.csv`: one row per lab test, set-aside ones included and marked.
  - `data_dictionary.csv`: every column of both CSVs: label EN + TA, type, allowed values with their meaning, unit, form and version.
  - `participants/<StudyID>/visit.json` (participant, visit context, consent record, every answer with its form version and times, recordings with all their details, X-ray files, change history), `labs.json`, `cough/*.wav`, `xray/*`.
  - `checksums.sha256` (works with `sha256sum -c`), `export_info.json` (who, when, which phone, app and form versions, counts, problems), `README.txt`.
  - Codes are kept apart: `no`, `dont_know`, `not_answered` (optional question left empty) and `not_applicable` (question not shown). Lab follow-up columns are empty while lab status is pending.
- **Never in an export:** the identifiers table is never read. Tests put names/numbers in it and search every byte of every exported file for them.
- **Audio** only when the participant agreed to storing audio; then every recording of the visit (set-aside ones too, marked in visit.json). Without consent: no WAV files and no recording details.
- **X-rays:** kept files only (set-aside ones may belong to someone else), copied byte for byte, marked `may_contain_identifiers`.
- **Checks while exporting:** every recording and X-ray is re-hashed and compared with the SHA-256 stored when it was saved. A changed or missing file is listed as a problem on screen, in `export_info.json` and in the export history.
- Files are stored in the ZIP as they are (not compressed), so WAVs and X-rays come out byte for byte. The heavy work (checksums, ZIP) runs in the background, so the screen does not freeze. A half-made ZIP never gets its final name.
- Exported participants get the export date ("Not yet exported" on Home counts the others). Nothing is deleted from the phone.
- **Save to Downloads** copies the ZIP to the phone's `Download/AI4TB/` folder (Android 10 and newer, no permission needed), where a PC sees it over USB. Small native part: [FileSaver.kt](../android/app/src/main/kotlin/icmr/ai4tb/app/FileSaver.kt).
- "Delete all test data" also deletes test export files (`TEST_…zip`) and their history rows.
- **PC tools:** `dart run tool/verify_export.dart <export.zip>` checks the layout, every checksum, every WAV header (44,100 Hz / 16-bit / mono PCM, size matches header), every column against the data dictionary, no identifier columns, counts, and that test and study data are not mixed. `dart run tool/pull_exports.dart` copies the ZIPs from the phone by USB (debug builds) and checks each one. Checked on the PC: a sample export passes the tool, opens with Windows' own unzip, and passes `sha256sum -c`.
- 134 tests in total (20 new): lab form rules, lab entry/change/set-aside/classification logging, pending count, test-data delete (labs and exports), 4a → 4b database upgrade, the export (layout, byte-for-byte media, no identifiers, audio only with consent, set-aside X-rays left out, test vs study data, X-rays optional, changed/missing files reported, CSV quoting), the check tool catching a changed file, and 2 end-to-end screen tests (lab test → amend → final classification → history; export → save to Downloads → ZIP passes the check).

## In progress

### Stage 5a (design foundation and Style gallery), built 2026-11-18, waiting for the phone check
- **Theme** ([app_theme.dart](../lib/core/theme/app_theme.dart)): all colour tokens from STAGE5_PLAN §4.2 in `AppColors` (old names kept, so every screen picks up the new look), `AppRadii` (cards 20, buttons 18, chips 18, fields 14, dialogs 24), buttons 60 dp tall, screen background `ground`, cards with a 1 px `line` border and no shadow, headings weight 800. Existing screens already use it; their layouts change in 5d/5e.
- **Fonts:** Noto Sans (400/600/700/800) and Noto Sans Tamil (400/600/700) bundled in `assets/fonts/` with their OFL licence files. Tamil text falls back to Noto Sans Tamil automatically. Nothing is downloaded at runtime.
- **Icons** ([app_icons.dart](../lib/core/ui/app_icons.dart)): one catalogue of rounded Material Symbols (`material_symbols_icons` 4.2960.0) under fixed names (visit steps, answers, vitals, risk factors, cough, places, X-ray/labs, app). Form files will refer to these names in 5d.
- **Movements** ([motion.dart](../lib/core/ui/motion.dart)): `Rise`, `Pop`, `Reveal` (open), `Shake`, `Glow` (also scrolls to the item), `DrawTick`, `CountUp`, `PageSlide`, `Breathe`, made with Flutter's own animation widgets. Every one jumps to its end state when Android's "Remove animations" is on, and looping ones never start then.
- **Pictures:** 13 pictures (29 layer files, 128 KB) in `assets/illustrations/`, drawn for the project in one flat style with two-tone shading, Indian people in side view with full faces (eye, brow, nose, mouth, ear), hands and footwear:
  - a man in a kurta with a moustache (cough guide and results), an older woman in a saree with grey hair, jasmine, earrings and nose stud ("stay quiet", Home), a young nurse in a white coat over salwar with a plait and ID badge, and a doctor in a white coat with glasses and stethoscope (welcome);
  - cough guide 1–4 (sit upright with mask off; phone one hand-span away; quiet room with fan, talking and TV crossed out; cough 5 times), results too loud / too quiet / noisy, quiet-room sample, X-ray pick file and photograph the film, finish (write the study ID), Home start scene, setup welcome.
  - Moving parts are separate layers (mask, phone and hand, fan blades, slashes, cough lines, dots, ticks, pen hand…). [illustrations.dart](../lib/core/ui/illustrations.dart) stacks them and moves each layer (slide, fade, pop, wipe, spin, pulse, wobble, nudge, press).
  - Made by a Dart drawing script ([tool/illustrations/](../tool/illustrations/)); sources and the search for free packs are in [design/ILLUSTRATION_SOURCES.md](design/ILLUSTRATION_SOURCES.md).
- **Style gallery** (Home → tap the version 7 times → Developer tools → Style gallery), four tabs: Pictures (each plays by itself; tap to replay), Movements (each with "Try it"), Colours & text, Buttons & icons. All text in EN and TA.
- **Tests:** widget tests now run with "Remove animations" on (`test/helpers/motion_off.dart`). 145 tests in total (11 new): every picture file is used and exists, is bundled, has no text or outside links, and matches the drawing script; every picture draws with animations off and on; movements end correctly with animations off and on; the gallery opens every tab in English and Tamil at double font size.

## Known issues
- **Recording levels are low** with the raw microphone (cough peaks around −30 to −38 dBFS; quiet room around −65 to −71 dBFS by the frame measure). The quality-check limits in `QualityLimits` are a draft from three test files and must be tuned on real participant coughs. Soft coughs currently fail as "fewer than 3 coughs"; after 3 attempts the worker can use a flagged recording.
- If audio consent is changed to No after recordings were made, the recordings stay on the phone (never deleted) but the cough step is skipped. The Stage 4 export must leave out audio unless `consent_audio_storage = yes`.
- If the app is closed during a recording, the WAV file may be left without a database row. It is kept on disk, never deleted.
- The X-ray photo guidance is a tip card shown before the camera opens, not an overlay on the camera view (that would need a custom camera screen).
- Edits made while a visit is still open are not written to the audit log (every key press is saved, so logging them would flood it). Only changes after Finish are logged. Revisit if the PI wants every edit logged.
- An ended visit (e.g. consent = No) can't be reopened or amended from Records; it is only viewed.
- When the app is opened from the PC (`adb shell monkey`), Flutter logs "Intent verification failed … will be IGNORED in release builds". Harmless for debug builds; check the launch behaviour before making the first release build (see Flutter's "stricter Android entrypoint intent verification" note).
- Stage 3 was installed on the phone on 2026-11-16 over the Stage 2 app; the database upgraded to v2 with all data and the `PROTO_` recordings kept. A copy of the phone's database from before the update was saved on the PC (scratchpad, temporary).
- **The lab form is a draft** (tests, choices, the final classification categories; APP_BRIEF §16.6). The form engine cannot compare two dates, so "result date not before sample date" is not checked. One form version is stored per lab test (not per answer).
- **X-ray files in the export may show the patient's name** (DICOM tags or the image). They are marked, and the export can leave them out; de-identification is still to be agreed with the PI (APP_BRIEF §7, §16.5).
- A copy saved to Downloads is in shared phone storage, where other apps can read it. Delete it from Download/AI4TB after copying it to the PC. "Delete all test data" does not touch Downloads.
- Save to Downloads needs Android 10 or newer; older phones only get Share.
- Every export is a full snapshot of all finished visits. "Not yet exported" counts participants that are in no export; a change made after an export does not mark the participant as "changed since export".
- The data-dictionary descriptions of app-made columns (e.g. `cough_status`) are English only; question labels have EN and TA.
- **Tamil text is an unreviewed draft.** It needs a native Tamil-speaking clinician or staff member (APP_BRIEF §12).
- **The visit form is a draft.** Questions, choices and limits came from APP_BRIEF §5 and need clinician review. Temperature is in °F and socioeconomic status is one placeholder question (lower / middle / upper / don't know), both chosen by Thiyagu for now.
- **Everything entered now is test data.** Until Settings/device registration (Stage 5) exists, the site is `HUB`, the operator is `DEV`, and all participants are flagged test with IDs `TEST-HUB-0001`, …
- Answers are updated in place while a visit is open (not logged, see above).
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
- **Stage 4 choices (Thiyagu: "do whichever is best", 2026-11-17):** three parts with a phone check each; X-rays go into the export byte for byte, flagged `may_contain_identifiers`, with an export option to leave them out; "consent to future research use" is exported as a column (it does not block export); excluded participants are exported with an `excluded` flag and reason (not left out); free-text boxes get a "no names or phone numbers" warning.
- The records list is cards with badges, not a wide table, because the phone is used in portrait.
- An amendment's reason is chosen before the Amend screen opens and applies to everything done there (answers, recordings, X-rays).
- Placeholders in the translation files must not be Dart words (e.g. `new`); use `before` / `after`.
- **Stage 5 plan (Thiyagu, 2026-11-18):**
  - Two roles: Worker and Admin. Thiyagu is currently the only staff and is the admin.
  - Workers always see identifiers, can amend with a reason, and can't exclude or export.
  - All data stays on one device for now.
  - A recovery code covers a forgotten admin PIN; the export ZIP has no password until the PI/IEC decides.
  - A full design upgrade, approved from a clickable preview ([design/preview/](design/preview/)), except that the people illustrations must look finished, Indian, and at least as clear as [design/reference/seated_person_style_reference.png](design/reference/seated_person_style_reference.png).
  - Details and order of work are in [STAGE5_PLAN.md](STAGE5_PLAN.md).
- **5a choices:**
  - `flutter_animate` is not used: its last release was November 2024. The movements are built with Flutter's own animation widgets in `motion.dart`.
  - No free illustration pack fitted (style, Indian people, poses, clear licence), so all pictures are drawn for the project by a script. People are drawn in side view (like the reference), which keeps one consistent style and makes the cough poses clear.
  - Every picture file uses the same 360 × 260 canvas, so layers stack exactly. After changing a picture, run `dart run tool/illustrations/make_illustrations.dart` (a test checks the files are up to date).
  - Picture captions and the text under pictures (e.g. "15–20 cm") are in the ARB files, never inside the SVGs.
  - Icons are referenced by name in code only (never looked up from a string at runtime), so release builds keep only the icons used. Debug builds carry the full icon fonts (about 34 MB).
- Don't edit source files with PowerShell `Get-Content`/`Set-Content`: it misreads UTF-8 (e.g. `–` became `â€“`) and adds a BOM. Use the editor tools.
- Widget tests use stand-ins for the microphone, permission and file picker (`test/helpers/fake_devices.dart`). Real file reads/writes in widget tests need `_settleFiles` (they don't run on the test's fake clock). Live database queries (`watch…().first`) hang in widget tests; check the screen or use `get()` instead.
- The generated database code `lib/core/db/app_database.g.dart` is committed. After changing `tables.dart`, run `dart run build_runner build`.
- Riverpod's automatic retry is turned off (`ProviderScope(retry: …)`), so errors show at once.
- Widget tests close the app at the end (`_close(t)`, also registered with `addTearDown`), so drift's live queries can finish closing. Without it a test fails with "pending timers", and after a failed test the rest hang.
- **Labs (4b):** the lab questions live in their own versioned form file. The step with role `lab_test` is filled once per test, the other steps once per participant. Answers are stored as JSON per test / per participant. The first entry needs no reason (logged as `first_entry`); every later change needs one. Wrong tests are set aside, never deleted. "Pending" = finished visit, not excluded, no final classification.
- **Export (4c):** only participants with a finished visit (the latest finished one); unfinished visits are not exported (ended ones never get a study ID). Audio only with audio consent (found by the form role `consent_audio`), and then all recordings, including set-aside ones. Kept X-rays only. Files stored uncompressed in the ZIP. CSVs are UTF-8 with a byte-order mark (Excel shows Tamil correctly; Python: `utf-8-sig`). Test data always goes to a separate `TEST_` file.
- Background isolates are started from top-level functions (`_hashInBackground`, `_zipInBackground`). A closure inside the exporter would try to send the database connection to the isolate and fail.
- The export formats dates by hand, not with `intl`'s `DateFormat`, which needs locale data that plain Dart tests and the PC tool don't load.
- `lib/core/export/export_check.dart` and `export_files.dart` must stay pure Dart (no Flutter imports), because `tool/verify_export.dart` runs with plain `dart run`.

## Dev environment notes
- Gradle needs IPv4 on this PC: `-Djava.net.preferIPv4Stack=true` is set in `android/gradle.properties`. Without it, downloads time out.
- Android NDK 28.2.13676358 was installed by hand into `Sdk/ndk/` from the official r28c zip, because the new Android CLI (`android sdk install`) stalled.
- Java for command-line Gradle: `C:\Program Files\Android\Android Studio\jbr`.

## Next step
Install 5a on the phone after Thiyagu's go-ahead, get his verdict on the pictures in the Style gallery and change them until he approves, then update this file and commit 5a. Still to draw (in the same style, after the people are approved): empty-state pictures (no unfinished visits, no records, no lab results pending, nothing to export), microphone and camera permission pictures, and the small step pictures for the visit headers. Then 5b (workers, roles, setup, login, settings), 5c (encryption, auto-lock, screenshot block), 5d (visit and cough redesign), and 5e (remaining screens). Each part ends with checks, install after Thiyagu's go-ahead, a phone checklist and a commit. Still open outside the code: clinician review of both forms, Tamil review, the PI questions in APP_BRIEF §16, tuning `QualityLimits` on real coughs, and a release build.
