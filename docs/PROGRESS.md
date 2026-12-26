# Progress

Updated at the end of every stage and before every git commit. Requirements: [APP_BRIEF.md](APP_BRIEF.md).

Last updated: 2026-12-26 (occupation and residence no longer asked, visit form `1.4.0-draft`, now `1.5.0-draft`; installed on the phone 2026-12-24 10:29, phone check pending. The phone had last been updated 2026-12-23 11:46, just after commit 888bb0f, so delete a participant, the simpler PIN screen, the 4-digit PIN and dataset IDs (schema 8) were probably already on it. Simpler PIN screen and language only in Settings: installed 2026-12-26 09:28 (profile build), phone check pending; full app-data backup in `C:/dev/ai4tb_backups/2026-12-26/`. `flutter analyze` no issues, `flutter test` 247 passing; speed changes installed 2026-12-26 11:07, phone check pending; new welcome animation and `AppMark` logo installed 2026-12-26 10:56, phone check pending)

## Status

| Stage | What | Status |
|---|---|---|
| 1 | Project setup + cough recorder prototype | **Done**, tested on the phone 2026-11-14 |
| 2 | Database, form engine, EN/TA switch, visit steps 1–7, auto-save, resume | **Done**, checked on the phone by Thiyagu 2026-11-16 |
| 3 | Full cough step with quality check and retries, X-ray, review/finish (+ test-data delete) | **Done**, phone check by Thiyagu 2026-11-18 ("all is working") |
| 4 | Records list, lab results, final classification, export ZIP | **Done**: 4a records, amend, exclude, audit log, add recording; 4b lab results + final classification; 4c export ZIP + PC check tool. Installed 2026-11-18 (database upgraded v2 → v4), phone check by Thiyagu: all working |
| 5 | Workers + PIN (Worker/Admin roles), setup wizard, settings, device registration, test mode, auto-lock, encryption, screenshot block, **design upgrade** (audit log moved to 4a) | **Done** (plan: [STAGE5_PLAN.md](STAGE5_PLAN.md), parts 5a–5e). Installed 2026-11-20 (database moved to the encrypted file, row counts checked against the PC backup), phone check by Thiyagu: all good, pictures approved |
| 6 | Dataset view, cloud upload, natural-cough mode | **In progress** (plan: [STAGE6_PLAN.md](STAGE6_PLAN.md)): 6a Dataset view and 6b Google Drive upload built 2026-11-21, both waiting for the phone check; 6c natural cough not started |
| 7 | Field-ready changes: hospital patient ID, test selection, simple lab-report entry, lighter visit, one phone for all hospitals | **Built** 2026-12-22 ([STAGE7_PLAN.md](STAGE7_PLAN.md), Parts A–E; Part F not touched). Installed 2026-12-23 over the Stage 6 app (database upgraded 6 → 7 on the phone; a copy of the database was saved on the PC first). Waiting for Thiyagu's phone check |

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

### Stage 7 (field-ready changes), built 2026-12-22
Plan and Thiyagu's decisions: [STAGE7_PLAN.md](STAGE7_PLAN.md) (its "Build notes" list what differs from the plan).
- **Forms:** visit form `1.3.0-draft` (12 steps), lab form `1.2.0-draft`. New form features:
  - question markers `retired`, `addedIn`, `confirmTwice`, `normalize: upper`, `default`, `more`, `siteDefaults`, `labelBySite`, `groups`
  - choice markers `exclusive`, `retired`, `showIf`, `labelIf`, `group`, `tbPositive`, `notDone`, `waiting`, `sameAs`, `notTb`, `confirmedTb`
  - question type `multi_choice` (codes joined by `;`) and show-if rule `includes`
  - export code `not_asked` for a question the visit's form version did not ask
- **Database schema 7:** new table `lab_tests_added`. Nothing else changed; the upgrade from a Stage 6 database is tested with every row and value kept.
- **Part A, hospital patient ID:** typed twice, trimmed, capitals, letters/digits/`/`/`-` only, protected table only, never in the log or exports. Nikshay ID and phone are no longer asked. The study ID is made on Next from Registration, in one transaction with the duplicate check (same site + same ID, test and real kept apart). A repeat shows "This patient is already in the study as HUB-0007. Open that record?"; opening ends the new visit (kept, reason `already_registered=<id>`). Amending to an ID already used is refused. The lab list finds a patient by the whole hospital ID, with a confirmation card. Finish shows the hospital ID.
- **One phone for all hospitals:** Home "Working at" with Change (logged); each new visit confirms the hospital; tests per hospital in Settings and in the setup wizard.
- **Part B, tests step:** "Which tests is this patient having?" (step 10), picture cards, only the hospital's tests, "None of these yet" clears the others. "Add a test that wasn't planned" on the lab screen (logged; one added by mistake can be removed with a reason, kept).
- **Part C, lab entry:** one card per test (Waiting for report / Entered / Not done), big buttons, Sputum pre-selected, report date today by default, "Test not done" button, full-screen read-back (Correct, save / Go back), warnings that never block saving, "Reports waiting" on Home, the lab list (filters Reports waiting / No final diagnosis / All), Records and the participant's lab screen. The X-ray reading has its own card and is saved separately from the final diagnosis.
- **Part D, lighter visit:** optional questions folded under "More details (optional)"; typed "Other" boxes, education, socioeconomic status, "other symptoms" and lab notes no longer asked (old answers kept and exported); two new required questions (smoked in the last 7 days; where the earlier TB was).
- **Export and Dataset view:** columns `tests_added_later` and `tests_waiting`; `not_asked`; retired choices marked "(earlier form versions only)" in the data dictionary; `verify_export` checks every coded answer against both forms.
- **Tests:** 231 in total. New: form engine and both forms, database upgrade 6 → 7, hospital ID (registration, duplicates, amend), hospitals and tests per site, lab cards and warnings, tests added later, separate X-ray reading and final diagnosis, export (`not_asked`, new columns, a wrong code caught, no hospital ID in any file), setup Tests page, and one end-to-end screen test (hospital ID mismatch then match → tests → finish → repeat blocked → hospital-ID search → CBNAAT, smear, culture NTM, X-ray reading, an added test marked Not done, all through the read-back → "Not TB" warning still saves → export passes the check with both forms).
Stage 6 ([STAGE6_PLAN.md](STAGE6_PLAN.md)).

### Stage 6a (Dataset view), built 2026-11-21
- **Home → Dataset** (everyone; no identifiers, read-only). Two tabs, with the Study data / Test data chips of the Export screen.
- **Summary:**
  - tiles (participants, with cough recording, with X-ray, final classification done)
  - "What is complete" bars
  - bars for study group, sex, age bands and final classification
  - finished visits per week (8 weeks)
  - space used on the phone (recordings, X-rays, exports, average per participant)
  - excluded participants are left out of the numbers, with a note
- **Table:**
  - the Study ID column and the header row stay put while scrolling
  - one column group at a time (Main, each visit step, Lab results, Visit details)
  - answers in words (EN/TA); "—" = not asked, *Not answered* in grey italics, Yes/No/Don't know with icons
  - tap a column name to sort; tap a row to open the record
  - excluded rows are red
- The rows come from the exporter (`DatasetExporter.table()`, the same code that writes `manifest.csv`, without writing files), so the view always matches an export.
- New package: `two_dimensional_scrollables` 0.5.6 (flutter.dev) for the table.
- The visit form got the roles `age` and `sex` (labels only, form version unchanged, no stored data changed).
- 6 new tests:
  - the table has exactly manifest.csv's columns and no identifiers
  - the summary numbers, excluded participants left out
  - No / Don't know / Not answered / not asked cells stay distinct, Tamil labels
  - sorting with empty cells last
  - column groups never include identifier questions
  - an end-to-end screen test (finish a visit → Dataset → Summary → Table → Symptoms → open the record)
- 175 tests pass, `flutter analyze` is clean, and the debug APK builds.
- `dart format` was run on the new files and also reflowed `dataset_exporter.dart`, `home_screen.dart` and one line in `app.dart`. That changed layout only.

### Stage 6b (Google Drive upload), built 2026-11-21
- **Home → Upload to Google Drive** (admin only; also a button on the Export screen). One screen:
  - connect / disconnect the project Google account
  - Study data / Test data chips
  - what is waiting (files, size, new or changed participants), last upload, the folder on Drive
  - X-rays on/off (on by default; Thiyagu: yes)
  - Upload now, with progress and Stop
  - a result card
- **Works on Wi-Fi and mobile data** (Thiyagu: both); the screen says a large upload can use a lot of mobile data.
- **Nothing is ever deleted**, from the phone or from Drive. Thiyagu asked on 2026-11-21. The app never deleted anything on upload (it had no upload before); this is now also a test.
- **Changes after an upload are sent automatically** (Thiyagu's example: an X-ray added later). Each upload compares the dataset on the phone with what is on Drive:
  - new files are sent
  - changed CSV/JSON files replace their copy on Drive (same file, so Drive keeps the earlier version for a while)
  - unchanged files are skipped
  - so an X-ray added to a finished visit later sends only that X-ray plus the updated `visit.json`, `manifest.csv` and `checksums.sha256`
- **Same layout as an export ZIP.** Downloading the Drive folder gives a folder that passes the PC check tool (`tool/verify_export.dart`); tested.
  - Folders: `AI4TB/study/<site>_<phone>` and `AI4TB/TEST/TEST_<site>_<phone>`, so test data stays apart and two phones never overwrite each other.
  - Each upload also leaves a dated copy of `export_info.json` in `uploads/`.
- **Checked:** Google's own SHA-256 (or MD5) of every stored copy must match the phone's. A mismatch is sent again (3 tries), then listed. A recording or X-ray that no longer matches its saved checksum on the phone is not sent and is listed.
- **Interrupted uploads carry on.** No internet, a full Drive, or Stop ends the run cleanly; the next Upload now sends only what is missing.
  - Retries wait 3 s, then 15 s.
  - What is on Drive is asked each time, so a file deleted on Drive by mistake is sent again.
- Logged in the Activity log: account connected/disconnected, X-ray setting changed, each upload (folder, files sent, why it stopped).
- Code:
  - `lib/core/cloud/`:
    - `cloud_store.dart`: the swappable destination
    - `drive_store.dart`: Google Drive through its web API, `drive.file` permission only
    - `google_account.dart`: sign-in through `google_sign_in` 7.2, with the Web client ID
    - `cloud_settings.dart`
    - `dataset_uploader.dart`: compares, sends, checks
  - `lib/features/upload/`
  - The exporter got `files()`: the same files as an export, without the ZIP.
- Database v6: new table `cloud_files`, a note of what is on Drive so the screen can show what is waiting without internet. Upgrade test from v5 added (`test/core/db/schema_v5.sql`).
- New packages: `google_sign_in` 7.2.0 and `http` 1.6.0 (both by the Dart/Flutter team).
- The app now asks for the INTERNET permission (needed for release builds).
- 15 new tests:
  - upload logic against a pretend Drive (first upload; nothing changed; X-ray added later; connection lost halfway; damaged copy; MD5 only; file changed on the phone; admin only; study/test folders; X-rays off)
  - Drive requests against pretend Google replies (paths, folders, replace, expired sign-in, full Drive, no network, file types)
  - account settings
  - the v5 → v6 upgrade
  - a whole-app test (connect → upload → everything uploaded → second upload sends nothing new → Activity log)
- 190 tests pass, `flutter analyze` is clean, and the debug APK builds.
- **Not yet tried against the real Google Drive.** That needs the phone check.

## Stage 5 details

Thiyagu asked (2026-11-19) to build all of Stage 5 before installing, instead of one part at a time. Installed 2026-11-20: the phone's database was backed up first (`C:/dev/ai4tb_backups/2026-11-20/`, 3 visits, 1 participant, 48 answers, 2 recordings, schema v4); on first start the app moved it into `ai4tb_secure.sqlite` and removed the plain file; a copy of the new file pulled to the PC has no readable text. Phone check by Thiyagu: "ALL GOOD", including the 19 pictures.

### Stage 5e (remaining screens), built 2026-11-19
- **Home** (preview `Home.dc.html`): blue header with the person's avatar (tap to lock / switch person), "Good morning," and the name, chips for site, date and worker ID; four count tiles with icons that count up; the "Start new participant" card with the nurse-and-participant picture and the only soft shadow; rows for Continue unfinished, Add lab results and Records with count badges; "Admin only" rows (Export, Settings, Activity log, with the not-exported count).
- **Test banner** has slowly moving diagonal stripes (still when animations are off), on every screen.
- **Empty states** with a picture, one sentence and a button: no unfinished visits, no records, no finished visits for labs, no lab results pending, nothing to export.
- **Permissions:** microphone off (cough step) and camera off (X-ray photo) show a picture with "Turn on" / "Open settings".
- **X-ray:** the picture for the chosen way (pick the file / photograph the film) above the tips and buttons; each copied file shows a green shield "Copied exactly (checksum matches)".
- **Review:** each step card has its step icon; cards rise in. **Finish:** a drawn tick with a short burst, the study ID large, the "write the ID on the paper form" picture and sentence.
- **Records and labs** lists rise in; lab tests show their type icon (cartridge test, microscope, culture tube); results (lab result, culture, rifampicin, smear grade, X-ray reading) are coloured chips with an icon and the words.
- **Export:** while working, the three phases are listed (checking every file's checksum, packing, checking the ZIP) with a spinner; the result has a drawn tick and a shield. The exporter does not report which phase it is in, so no step-by-step ticks are faked.
- Error banners have the new look and slide in.
- 6 more pictures (19 in total, 35 files): empty states (clipboard all ticked, empty folder, test-tube rack, empty box), microphone off, camera off. All in the Style gallery.
- **Stage 5 tests: 169 in total, all passing; `flutter analyze` clean (2026-11-19).** The screens were also checked as phone-size screenshots with the real fonts on the PC (setup, login, Home, every visit step, the cough guide, record button, result, saved, X-ray, review, finish, Settings).

### Stage 5d (visit flow and cough redesign), built 2026-11-19
- **Form icons:** steps, questions and choices may name an `icon` from the app's catalogue (`AppIcons`). Visit form now `1.2.0-draft` (102 icons), lab form `1.1.0-draft` (28 icons); only icons were added. A test checks every name exists and every step has one.
- **Visit steps** (preview `Question.dc.html`): step icons joined by a line at the top (done = green tick, current = breathing, skipped = faded), "Step N of 11", the study ID chip; each question is a card with its icon; Yes / No / Don't know are three big buttons with ✓ ✕ ? (the chosen one fills blue and pops; the same colour for every answer); choices with icons are picture cards with a tick badge; follow-up questions slide open under their parent; number boxes are big with a unit badge; range warnings slide in with an icon; pages slide in the direction of travel. Tapping the greyed-out Next scrolls to the first missing answer and makes it glow amber. The same cards are used in Amend and lab entry.
- **Cough step** (previews `CoughGuide` / `CoughRecord`):
  1. Picture guide before the first attempt: 4 animated pictures with story bars (5 s each, only by arrow when animations are off), title and line, "Skip guide", "Show to participant" (dark full-screen view, large text, Tamil or English chosen there), "I've explained it · Next"; "See the guide again" later.
  2. "Before you start": the checklist questions as cards (a tick is drawn on Yes; No stays a separate answer) and "Where are you?" as picture cards.
  3. **One "Tap to start" button** (big, red, breathing) records the 3 s quiet-room sample and then, straight away, the 10 s cough. Every cough attempt therefore gets its own fresh quiet-room sample. "Stop early" during the sample cancels the cough.
  4. Quiet-room sample: blue ring, muted-speaker icon, "Please stay quiet". Cough: red 10 s ring, "Recording", "Ask for 5 strong coughs", live sound bars from the real microphone level, "Stop early". No vibration or sound.
  5. Result card: GOOD / CHECK / RETRY with icon and colour, a plain title and message (too loud, too quiet, not enough coughs, noisy, format problem, good), the matching small animation, "N coughs detected" with dots, play, details; failed: "This attempt is kept and marked rejected" + Record again; passed: Keep this recording + Record again; after 3 attempts the flagged-recording path as before.
  6. Saved: drawn tick, "Cough recording saved", attempts kept / marked rejected, play, Record again.
  7. "All recordings (n)" folds open.
- The live "coughs heard" dots from the preview are **left out**: live cough detection has not been shown to be reliable on the phone (STAGE5_PLAN §4.5).

### Stage 5c (security), built 2026-11-19
- **Encrypted database:** SQLite3MultipleCiphers through the `sqlite3` package's build hook (`hooks: user_defines: sqlite3: source: sqlite3mc` in pubspec, as drift's documentation now recommends; no extra package). The key is 256 random bits made on first run and kept with `flutter_secure_storage` 11.2.0 (Android Keystore); never shown or exported. A key missing while the encrypted file exists is an error, never "make a new key".
- **Moving the existing data** ([secure_database.dart](../lib/core/db/secure_database.dart)), once, on the first start of this version: the plain `ai4tb.sqlite` is copied with `VACUUM INTO`, the copy is encrypted (`PRAGMA rekey`), every table's row count and the schema version are compared, and only then is the copy renamed to `ai4tb_secure.sqlite` and the plain file removed. If anything fails, the plain file stays and the app shows "could not open its data … nothing has been deleted" with the error.
- **Auto-lock** ([auto_lock.dart](../lib/core/auth/auto_lock.dart)): after 5 minutes without a touch, and on return after 1 minute or more in another app; never while a recording runs (from "Tap to start" until the recording is checked) or while the X-ray file picker / camera is open. Logged as `auto_locked`. The screen underneath stays as it was.
- **Screenshots blocked, in release builds only since 2026-12-24** (`FLAG_SECURE` in `MainActivity.kt`): no screenshots, screen recording or recent-apps preview. Debug builds allow them.
- **Android backup and device-to-device transfer turned off** (`allowBackup=false`, data-extraction rules excluding everything), so participant data and the key never leave the phone that way.
- Settings → Security and the login tick explain the auto-lock.
- Tests: the move on the PC with the real cipher (row counts, schema version, no readable text in the file, wrong or no key fails, runs once, leftover plain file removed), key handling, and a screen test for auto-lock (idle 5 min, recording hold, 30 s vs 2 min away, back on the same screen).

### Stage 5b (workers, roles, setup, login, Settings), built 2026-11-19
- **Database schema v5** (upgrade from v4 tested; [schema_v4.sql](../test/core/db/schema_v4.sql) is the Stage 4 layout): new `workers` table (ID `W-01`, `W-02`…, name, role, PIN hash + salt + rounds, active, created by/at, deactivated by/at, wrong-PIN count, locked-until) and `answers.saved_by`. Workers are never deleted, only deactivated.
- **PINs** ([pin_hasher.dart](../lib/core/auth/pin_hasher.dart)): PBKDF2-HMAC-SHA256, 120,000 rounds, random 16-byte salt per person, run in a background isolate (about 0.25 s on the PC). Checked against the RFC 7914 test vectors. Admin PIN 6 digits, worker PIN 4.
- **Lockout:** 4 wrong PINs are free; the 5th blocks sign-in for 30 s, each further wrong one doubles the wait, up to 15 min. Stored in the database, so restarting the app doesn't reset it. A correct PIN or an admin PIN reset clears it. Every wrong PIN and every block is logged.
- **Recovery code** ([recovery_code.dart](../lib/core/auth/recovery_code.dart)): 12 characters in groups of 4 (`ABCD-EFGH-JKMN`, no 0/O/1/I/L), hashed like a PIN, shown once at setup with a required "I have written it down" tick. On the login screen the admin card offers "Use recovery code" → new admin PIN twice → a new code is shown (the used one stops working). Wrong codes lock out like PINs. Settings → Security can also make a new code.
- **Setup wizard** ([setup_wizard.dart](../lib/features/setup/setup_wizard.dart)), runs when there are no workers (fresh install, or the Stage 4 app being upgraded): welcome picture → language → site (HUB / OTY / CHN) → admin name and 6-digit PIN twice → device ID (suggested `<SITE>-01`) and study-ID range (default 1–999, shows the first real ID) → recovery code → "Test mode is ON". One transaction writes the settings, the admin and the recovery hash, and logs `device_registered`, `worker_added`, `test_mode_on`.
- **Login** ([login_screen.dart](../lib/features/login/login_screen.dart)), following the preview `Main.dc.html`: app mark and site, language switch, "Who is collecting today?" name cards (initials circle, role badge), PIN dots that pop, 3×4 keypad, shake + "Wrong PIN · N tries left", countdown while blocked, drawn tick + "Welcome, name", then the app.
- **Lock / switch person:** the avatar in Home's top bar locks the app. The login screen is drawn **over** the app, which stays underneath unchanged ([auth_gate.dart](../lib/features/login/auth_gate.dart)), so the 5c auto-lock will return to exactly where the work was. The last person is preselected; anyone else can sign in, logged as `switched_person`. Android's back button does nothing while locked.
- **Roles:** the signed-in worker's ID is now the operator ID on everything saved (visits, answers via `saved_by`, consent, recordings, X-rays, lab entries, exports). Workers don't see Home's "Admin only" section (Export dataset, Settings, Activity log) or the Exclude / Include button; the routes `/export`, `/settings`, `/activity`, `/dev` send a worker back to Home. Repositories refuse too (`NotAllowed`): exclude/include, export, delete all test data, test mode, phone settings, adding people, PIN resets, deactivating, new recovery code.
- **Settings** (admin; [settings_screen.dart](../lib/features/settings/settings_screen.dart)): People (list; add a person with name, role and PIN twice; reset someone's PIN; change my PIN; deactivate, but never yourself or the last admin), This phone (site, device ID, study-ID range, next real study ID), Test mode (switch with a confirmation each way; "Delete all test data" moved here from Home), Language, Security (new recovery code), About (version; tap 7 times for Developer tools, which moved here from Home). Every change is logged as old → new.
- **Test mode:** a separate setting now (`test_mode`), on after setup. Entries are test data while the phone is unregistered **or** test mode is on. The banner reads "TEST MODE · entries are practice data" once registered.
- **Real study IDs** come from the phone's range: `<SITE>-<NNNN>` starting at the range's first number, never reusing a number; when the range is used up, a new ID is refused (`StudyIdRangeFull`). Test IDs keep their own `TEST-<SITE>-NNNN` numbering.
- **Activity log** (admin; [activity_screen.dart](../lib/features/settings/activity_screen.dart)): everything in the audit log, newest first, with filters All / People / Settings / Participants, in plain words (e.g. "Added Ravi K (W-03, Worker)", "Test mode turned off: entries are now real data"). Exports are now also logged (`export_created`).
- 163 tests in total (18 new): PBKDF2 test vectors, salted hashes, lockout timing, recovery codes; setup, logins, switching, lockout and its reset, admin-only actions, last-admin and self-deactivation rules, changing your own PIN, recovery; real study IDs from the range, settings changes logged old → new, a worker refused for exclude/export/delete-all, `saved_by`; the v4 → v5 upgrade; and 3 screen tests (fresh install → setup → Home as admin in test mode; worker sees no admin actions → admin takes over → 5 wrong PINs block; admin adds a person and turns test mode off → both in the Activity log). Existing screen tests now start signed in as an admin.

### Stage 5a (design foundation and Style gallery), installed 2026-11-18, waiting for Thiyagu's verdict on the pictures
- **Theme** ([app_theme.dart](../lib/core/theme/app_theme.dart)): all colour tokens from STAGE5_PLAN §4.2 in `AppColors` (old names kept, so every screen picks up the new look), `AppRadii` (cards 20, buttons 18, chips 18, fields 14, dialogs 24), buttons 60 dp tall, screen background `ground`, cards with a 1 px `line` border and no shadow, headings weight 800. Existing screens already use it; their layouts change in 5d/5e.
- **Fonts:** Noto Sans (400/600/700/800) and Noto Sans Tamil (400/600/700) bundled in `assets/fonts/` with their OFL licence files. Tamil text falls back to Noto Sans Tamil automatically. Nothing is downloaded at runtime.
- **Icons** ([app_icons.dart](../lib/core/ui/app_icons.dart)): one catalogue of rounded Material Symbols (`material_symbols_icons` 4.2960.0) under fixed names (visit steps, answers, vitals, risk factors, cough, places, X-ray/labs, app). Form files will refer to these names in 5d.
- **Movements** ([motion.dart](../lib/core/ui/motion.dart)): `Rise`, `Pop`, `Reveal` (open), `Shake`, `Glow` (also scrolls to the item), `DrawTick`, `CountUp`, `PageSlide`, `Breathe`, made with Flutter's own animation widgets. Every one jumps to its end state when Android's "Remove animations" is on, and looping ones never start then.
- **Pictures:** 13 pictures (29 layer files, 128 KB) in `assets/illustrations/`, drawn for the project in one flat style with two-tone shading, Indian people in side view with full faces (eye, brow, nose, mouth, ear), hands and footwear:
  - a man in a kurta with a moustache (cough guide and results), an older woman in a saree with grey hair, jasmine, earrings and nose stud ("stay quiet", Home), a young nurse in a white coat over salwar with a plait and ID badge, and a doctor in a white coat with glasses and stethoscope (welcome);
  - cough guide 1–4 (sit upright with mask off; phone one hand-span away; quiet room with fan, talking and TV crossed out; cough 5 times), results too loud / too quiet / noisy, quiet-room sample, X-ray pick file and photograph the film, finish (write the study ID), Home start scene, setup welcome.
  - Moving parts are separate layers (mask, phone and hand, fan blades, slashes, cough lines, dots, ticks, pen hand…). [illustrations.dart](../lib/core/ui/illustrations.dart) stacks them and moves each layer (slide, fade, pop, wipe, spin, pulse, wobble, nudge, press).
  - Made by a Dart drawing script ([tool/illustrations/](../tool/illustrations/)); sources and the search for free packs are in [design/ILLUSTRATION_SOURCES.md](design/ILLUSTRATION_SOURCES.md).
- **Style gallery** (from 5b: Settings → About → tap the version 7 times → Developer tools → Style gallery), four tabs: Pictures (each plays by itself; tap to replay), Movements (each with "Try it"), Colours & text, Buttons & icons. All text in EN and TA.
- **Tests:** widget tests now run with "Remove animations" on (`test/helpers/motion_off.dart`). 145 tests in total (11 new): every picture file is used and exists, is bundled, has no text or outside links, and matches the drawing script; every picture draws with animations off and on; movements end correctly with animations off and on; the gallery opens every tab in English and Tamil at double font size.

## Known issues
- **Stage 7:** the hospital ID typed on Registration is saved only when Next is pressed. If the app is closed before that, it must be typed again (on purpose: the duplicate check and the study ID happen at that moment).
- The duplicate hospital-ID check covers this phone only. That is enough while one phone serves all three hospitals (decision 1); with more phones it would need the A6 idea (STAGE7_PLAN §3.7).
- The hospital-ID label is the same at all three hospitals ("Hospital patient ID (given by the doctor)") until the real names (OP number, UHID…) are known; `labelBySite` in the form file is ready for them.
- A test added later on the lab screen does not change the visit's `tests_planned` answer; it is exported in its own column `tests_added_later`.
- **Recording levels are low** with the raw microphone (cough peaks around −30 to −38 dBFS; quiet room around −65 to −71 dBFS by the frame measure). The quality-check limits in `QualityLimits` are a draft from three test files and must be tuned on real participant coughs. Soft coughs currently fail as "fewer than 3 coughs"; after 3 attempts the worker can use a flagged recording.
- If audio consent is changed to No after recordings were made, the recordings stay on the phone (never deleted) but the cough step is skipped. The Stage 4 export must leave out audio unless `consent_audio_storage = yes`.
- If the app is closed during a recording, the WAV file may be left without a database row. It is kept on disk, never deleted.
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
- **Everything entered now is test data.** Test mode starts on after setup and stays on until the admin turns it off. Entries made before 5b keep operator `DEV` and their old random device ID.
- When a phone's study-ID range is used up, the visit can't get its study ID and the worker only sees the general "could not be saved" message; the admin must give the phone a new range in Settings.
- **Before installing Stage 5 on a phone with data, back it up** (`adb exec-out run-as icmr.ai4tb.app cat app_flutter/ai4tb.sqlite > backup.sqlite`, as in earlier stages). After 5c the database file on the phone is encrypted and the PC can no longer read a copy of it; `tool/pull_recordings.dart` and `pull_exports.dart` only copy WAV and ZIP files and are not affected.
- Each cough attempt now records its own 3 s quiet-room sample (more ambient files than before; nothing is deleted).
- Unused translation keys from the old cough screen (e.g. "Record quiet sample") are still in the ARB files; they are used by the hidden recorder test or can be removed later.
- Worker names are staff names and may appear on screens and in the Activity log; exports use only worker IDs (`operator_id`, `exported_by`), as before.
- The phone's 120,000 hashing rounds take about 1 s per PIN check on the phone in a debug build (estimated); a release build is faster. Check this on the phone.
- Answers are updated in place while a visit is open (not logged, see above).
- If the form version changes in a later app update, an unfinished visit continues with the new form. Each answer still stores the version it was saved with. Keeping old form files to reopen old visits may be needed later.
- The hidden cough recorder test still saves its WAVs as `PROTO_…` with JSON sidecars. These are practice files and are removed by "Delete all test data".
- Sharing a WAV through some apps (e.g. WhatsApp) may recompress it. For checking recordings, use `tool/pull_recordings.dart`.
- Open questions for the PI and clinicians are still pending (APP_BRIEF §16).
- The Dataset view rebuilds the whole table each time it opens (one set of queries per participant). That is fine for hundreds of participants; check the speed when there are thousands.
- Dataset "Space used" counts every recording and X-ray row of the chosen data kind, including unfinished visits and set-aside attempts; the "per participant" figure divides by finished participants, so it is an estimate.
- **Upload runs only while the app is open** and only when the admin taps Upload now. There is no automatic upload in the background yet. If Android stops the app mid-way, tapping Upload now again carries on.
- Files that leave the dataset after an upload stay on Drive (never deleted). Examples: an X-ray set aside later, test data deleted on the phone, X-rays switched off after they were uploaded. `visit.json` on Drive shows their status. If a participant withdraws consent, removing their files from Drive is a manual step for the study team.
- Google Drive keeps the earlier versions of a replaced CSV/JSON only for a limited time (about 30 days). The full change history stays on the phone and in `visit.json`.
- Sign-in works only with this PC's debug signing key (SHA-1 in STAGE6_PLAN §2.6). Before a release build, add the release key's SHA-1 as another Android client in Google Cloud.
- Each upload rebuilds every text file and asks Drive for its whole file list. Fine for hundreds of participants; check the speed when there are thousands.

## Decisions
- **X-rays are digital files only (Thiyagu, 2026-12-26: "we are gonna be uploading the x ray digitally"):** the photo path is gone: Take photo / Choose photo, the photo tips, the pictures "photograph the film" and "camera is off", and the `image_picker` package. Visit form `1.5.0-draft` retires `xray_source` ("What will you attach?"), which had one answer left; every new file is stored with `source_type` = `digital_file`. Files stored earlier as `film_photo` or `screen_photo` are kept, still show their label and are still exported.
- **People that move, a woman and a man, how-to pages (Thiyagu, 2026-12-26):**
  - The people in the pictures are drawn in parts (`assets/illustrations/people/`, sources in `tool/illustrations/people.dart` and `woman.dart`) and moved by keyframes in [people_motion.dart](../lib/core/ui/people_motion.dart): breathing, blinking, nodding, talking, writing. The cough is a 6 s round: a deep breath, then five coughs (head and body jerk, jaw opens, eyes shut, ponytail follows, one dot lights per cough).
  - `IllustrationView` draws each part once into an image and then only repaints those images in new places: no rebuild or layout per frame. Every part has a small `box`, checked by a test, to keep memory low.
  - Hands (holding the phone, pointing, writing) are redrawn in the poses of the reference pictures Thiyagu sent. Those carry stock-site watermarks, so they served only as pose guides; the drawings are our own.
  - The grandmother is gone (Home, "stay quiet"); a young woman replaces her. "Stay quiet" is shown by a loudspeaker that is switched off, not a finger on the lips.
  - The cough guide, "Show to participant" and the "record again" pictures show a woman when the participant's sex is Female, and the man for Male, Other or not answered (`Illustrations.forSex`).
  - **How to use this app** (Home, above Settings; `lib/features/how_to/`): five topics (a visit from start to finish, recording the cough, when a recording is not good, chest X-ray, after the visit), played with the same player as the cough guide (`PictureStory`). Nothing is recorded or changed there. New Tamil texts need a check by a native speaker.
- **Faster, smoother app (Thiyagu, 2026-12-26: "it feels laggy"):** page changes take 0.22 s (`QuickPageTransitionsBuilder`; the toolkit default is 0.45 s); all movements in motion.dart are shorter; the welcome plays in 0.7 s and shows for 0.8 s, then fades into Home (locking still covers the app at once). The PIN hash gives the same result about twice as fast (own SHA-256 inner loop, same 120,000 rounds, checked against package:crypto), so stored PINs keep working. Pictures stop moving behind the welcome (how they are drawn: see "People that move"). `MainActivity` asks for the screen's fastest refresh rate (120 Hz on the test phone). Frame times not yet measured on the phone.
- **One logo everywhere (Thiyagu, 2026-12-26):** the PIN and welcome screens now draw the launcher icon's solid white lungs (`AppMark`) instead of the outline lungs icon, which stays as the cough step's icon. When the final app icon arrives, change `ic_launcher_foreground.xml` and `app_mark.dart` together.
- **Welcome animation (Thiyagu, 2026-12-26):** after the right PIN, the welcome is centred on the whole screen and plays a fuller animation (`Celebrate` in motion.dart, 1.3 s): the green disc pops in, the tick draws, rings ripple out, eight dots and plus signs burst around it, "Welcome" rises in (no auto-lock note), and the whole welcome fades in over the PIN screen. It shows for 1.5 s (was 0.9 s) before Home opens; with "Remove animations" on it is skipped.
- **Simpler PIN screen, language only in Settings (Thiyagu, 2026-12-24):** the EN | தமிழ் switch is removed from every screen, including the Tamil/English choice in the cough guide's "show to participant" view, which now follows the app language. The language is changed in Settings (and picked once in the setup wizard). The PIN screen no longer shows the hospital; the logo and "AI4TB Collect" are centred. "Use recovery code" is gone: tapping "Forgot your PIN?" opens the recovery-code screen.
- **Fast start (Thiyagu, 2026-12-24):** the debug build took 3.3–3.7 s to open on the phone (3 cold starts), with a black screen because the start-up background followed dark mode. The background is now always the app colour. For testing on the phone use the **profile** build (`flutter build apk --profile`, compiled like a release); it is marked debuggable, so screenshots, `run-as` backups and the pull tools still work. Never use it for real participants: only release builds block screenshots. Pictures now start moving only once their files are loaded.
- **PIN screen picture, no lock button (Thiyagu, 2026-12-24):** the lock button on Home is removed (auto-lock after 5 idle minutes or a minute away stays). The PIN pad sits at the bottom, with a new animated picture `login_collect` in the space above; it is left out when there is too little space (small phone, large font). The app title no longer overlaps "Welcome" on small phones.
- **Screenshots allowed while testing (Thiyagu, 2026-12-24):** debug builds no longer block screenshots, screen recording or the recent-apps preview. Release builds still block them, so real participants must only be entered on a release build.
- **Occupation and residence no longer asked (Thiyagu, 2026-12-24):** "we only ask what we actually need". Visit form `1.4.0-draft`: both questions are `retired`, so old answers are kept, shown and exported, and new visits export `not_asked`. The Demographics step now asks only age and sex. Not yet confirmed: whether the ICMR proposal or ethics approval lists either one as data to collect.
- **Dataset ID (Thiyagu, 2026-12-23):** every participant gets a dataset ID `AI4TB-0001…` (one series across HUB, OTY and CHN, in registration order; test data `TEST-AI4TB-…`) next to the hub study ID. Both take the lowest free number ("fill the gap" chosen over renumbering, which would break file names, exports, Drive and paper). Database schema 8: `participants.dataset_id` (unique index) and `dataset_serial`; the upgrade gives existing participants dataset IDs in `created_at` order. Kept-unused numbers: settings `kept_unused_serials_<site>` and `kept_unused_serials_AI4TB`. Shown on the study-ID card (registration, review, finish, record, labs), the Records list (and search), the Dataset view (Main group), Settings ("Next real dataset ID"); first column of `manifest.csv` and `lab_results.csv`, and in `visit.json`/`labs.json`; the export check rejects an empty or repeated study or dataset ID. The deletion log line has the dataset ID in `old_value`. One phone only: a second phone would need a dataset-ID range.
- **Delete a participant (Thiyagu, 2026-12-23):** real data can now be deleted, one whole participant at a time, from the last section of Settings. Steps: type the study ID, pick a reason (consent withdrawn, entered by mistake, duplicate, other), read what will go, type the study ID again. Deleted for good: visits, answers, consent, hospital ID, cough recordings and X-ray files (files named `<studyId>_…`, with their `.json` notes), lab results, tests added later, final diagnosis, and that participant's history. Kept: one `participant_deleted` log line (who, when, study ID, reason, number of visits and files; no patient data). Exports, the export list and Google Drive are not touched. The freed study ID goes to the next new participant (Thiyagu, 2026-12-23: no gaps while testing): new IDs take the lowest free number. Test IDs are always freed. A real ID is freed only if that participant was never exported (`exportedAt`) or uploaded (`cloud_files` under `participants/<id>/`); otherwise its number is kept unused (setting `kept_unused_serials_<site>`). The log line has the study ID in `target` (not `study_id`, so a new participant with the same ID does not show it) and the dataset ID in `old_value`. The old `next_serial_*` counter is no longer used. Code: `ParticipantDeleter` in `lib/core/db/participant_deleter.dart`. CLAUDE.md and APP_BRIEF rule 2 updated.
- **PIN screen and 4-digit PIN (Thiyagu, 2026-12-23):** the PIN screen says "Welcome" (no name) and its content sits in the middle of the screen; Home's top bar shows only the greeting, and the lock button is a lock icon. The PIN is 4 digits. The setup wizard no longer asks for one: a new phone starts with 0000. A phone set up earlier gets 0000 once, the first time the new app opens (any lockout lifted, logged as a PIN change with note `default_pin`, setting `default_pin_set`). The PIN can still be changed in Settings, and the recovery code still works.
- **One user (Thiyagu, 2026-12-23):** the app is used by one person. The people list, the Worker/Admin roles, adding/deactivating people and admin PIN resets are removed. One PIN (the user made in setup, `W-01`; 4 digits since the change below) opens the app; auto-lock, lockout after wrong PINs, the recovery code, database encryption, the screenshot block, the change log and test mode stay. The `workers` table and its role column are kept as they are (no database change), so old log entries still show who did what; people added before this change can no longer sign in. Note: the single-user work in progress was included in Thiyagu's commit `e4067b7` ("stage 7") before its tests were finished; the follow-up commit completes it.
- **Stage 7 (Thiyagu, 2026-12-22):** decisions 1–9 in [STAGE7_PLAN.md](STAGE7_PLAN.md): one phone for all three hospitals, no A6, a repeat hospital ID always blocked, follow-ups required with "Not written", answers picked not typed, whole-ID search, each test's own Positive counts (NTM is not TB), "Add a test" offers every test, Part D suggestions accepted.
- Only the newest form file is loaded. Old visits and lab entries keep working through `retired` / `addedIn` / `sameAs` markers and "historical" show-if (a retired choice still counts when deciding what was shown).
- Brand-new Dart files are formatted with `dart format --page-width=120`. Existing files are not reformatted as a whole (the committed code is not formatter-clean at any single width), to keep diffs small.
- **Stage 6 (Thiyagu, 2026-11-21):** the dataset goes to the Google Drive of a new project Google account, approved by the hospital for the data-collection phase. Only de-identified export content is uploaded, through a swappable uploader, with the `drive.file` permission only. Details and safeguards: [STAGE6_PLAN.md](STAGE6_PLAN.md) §2. A dataset view (summary + table) was added to the app first (6a).
- **Upload (Thiyagu, 2026-11-21):**
  - X-rays are uploaded (switch, on by default)
  - Wi-Fi and mobile data are both used
  - the planned participant count is not needed yet (development stage)
  - nothing is ever deleted from the phone because of an upload, and changes made later are uploaded again
- **No upload queue table** (unlike the first plan). Each upload compares the phone's dataset with Drive's own file list and checksums. That is simpler and recovers from anything: an interrupted upload, a file deleted on Drive, a reinstalled app.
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
- **5c–5e choices (made by Claude, Thiyagu can change them):**
  - Encryption with SQLite3MultipleCiphers (default cipher) through the `sqlite3` build hook, as drift now recommends; `sqlcipher_flutter_libs` is end-of-life and not used.
  - Android backup and device transfer are off for the whole app (the Keystore key cannot be restored, and patient data must not go to Google Drive).
  - One "Tap to start" records the quiet-room sample and the cough together, so every cough is compared with a fresh sample of the same room.
  - The checklist stays Yes / No buttons (with a drawn tick on Yes) rather than tick-only chips, so "No" (e.g. the fan could not be turned off) is still stored as No, not as "not answered".
  - The step pictures for the visit headers are the step icons in the progress row.
  - Lab result chips: red ＋ for found / positive, green − for not found / negative, amber hourglass for not ready / invalid / error. They describe the lab result only; the app still makes no diagnosis.
- **5b choices (made by Claude, Thiyagu can change them):**
  - The login screen covers the app instead of replacing it, so the screen underneath (e.g. an open visit) is never lost on lock.
  - After a correct PIN the app goes straight on after the tick (the preview's extra "Open Home" button is left out to save a tap).
  - Worker IDs are `W-01`, `W-02`… in the order people are added (the setup admin is `W-01`).
  - The admin can add other admins (6-digit PIN). Nobody can deactivate themselves, and the last active admin can't be deactivated.
  - People and settings log entries are never test data (`is_test = 0`), so "Delete all test data" keeps them.
  - "Delete all test data" is allowed whenever test data exists (it only ever touches `TEST-`/`PROTO_` data); it is admin-only and logged. Deleting a single test visit or recording is still open to everyone.
  - Device ID is now a short name chosen at setup (e.g. `HUB-01`), replacing the random ID; the change is logged.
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
- Windows on this PC (Smart App Control) blocks a newly downloaded native file the first time it loads (seen with `sqlite3mc.dll`: "An Application Control policy has blocked this file"); running the tests again works. Compiled `.exe` files in the project or scratch folders are also blocked, so PC tools run with `dart run`.
- Gradle needs IPv4 on this PC: `-Djava.net.preferIPv4Stack=true` is set in `android/gradle.properties`. Without it, downloads time out.
- Android NDK 28.2.13676358 was installed by hand into `Sdk/ndk/` from the official r28c zip, because the new Android CLI (`android sdk install`) stalled.
- Java for command-line Gradle: `C:\Program Files\Android\Android Studio\jbr`.

## Next step
**README for everyone, with a download button (Thiyagu, 2026-12-26):** [README.md](../README.md) is rewritten in plain language: only the basics, in English (Thiyagu): banner, download button, 3 install steps, the Home, recording and finish pages, and the moving man and woman; the developer notes are folded at the end. The pictures in `docs/readme/` come from the real screens, drawn on the PC with invented participants: `flutter test tool/readme/make_readme_pictures.dart` makes them again (run it after changing how the app looks). Android only: an iPhone version needs a Mac, a paid Apple account and a new cough recorder.

**Install from GitHub (Thiyagu, 2026-12-26):** the README button downloads `AI4TB-Collect.apk` from the newest GitHub release (the file must always have exactly this name).
- Release builds are signed with the project's permanent key, kept outside the project in `C:/dev/ai4tb_keys/` with its password; a copy of `key.properties` sits in `android/` (ignored by git). Without it a release build is not signed. **Thiyagu must keep a copy of that folder elsewhere:** if the key is lost, installed apps can never be updated.
- Build: `flutter build apk --release --target-platform android-arm,android-arm64`, rename to `AI4TB-Collect.apk`, attach to a new release `vX.Y.Z`. Raise `version:` in pubspec.yaml each time (also the number after `+`).
- The phone has a build signed with the old debug key, so it needs one uninstall first (erases its data; export first). Later versions install over it.
- Google Drive upload does not work in the release build until an Android client with package `icmr.ai4tb.app` and SHA-1 `F7:4D:D5:97:5C:01:A1:3B:12:E8:ED:01:D6:2B:A9:2E:71:A5:01:62` is added in Google Cloud.
- From 2027 Google will require app makers outside the Play Store to verify who they are (no date for India yet): register before then.
- `flutter run --release` and the pull tools: use profile builds for testing on the phone as before, but they cannot be installed over the GitHub version (different key).

**Moving people, woman/man in the recording pictures, how-to pages, new hands, X-ray as a digital file only (Thiyagu, 2026-12-26):** built, `flutter analyze` no issues, `flutter test` 255 passing; profile build installed 2026-12-26 12:00 over the old app (backup in `C:/dev/ai4tb_backups/2026-12-26/`, checksums matched, data unchanged). Waiting for the phone check: the X-ray step goes straight from "available: Yes" to Choose file, with no photo option; the pointing and writing hands; the cough guide shows a woman after choosing Female and the man after Male; the people blink and move; Home → How to use this app; the app still feels fast.

**Fast start and PIN picture animation (Thiyagu, 2026-12-24):** profile build installed 11:00; the opening time is not measured yet (the phone was locked). Check: no black screen on opening, the opening time (`am start -W`, was 3.3–3.7 s), and the phone and X-ray sliding out from behind the clipboard.

**PIN screen picture, no lock button (Thiyagu, 2026-12-24):** installed 10:50, waiting for the phone check: Home has no lock circle; the PIN screen shows the picture above "Welcome" with the PIN pad lower down; the app still locks after a minute away.

**Screenshots allowed in debug builds (Thiyagu, 2026-12-24):** installed 10:38; the app window no longer carries the secure flag. Waiting for Thiyagu to take a screenshot on the phone. If the PC stops seeing the phone while Windows still shows it, the adb process on the PC may be stuck: `adb -P 5038 devices` (a second copy) worked on 2026-12-24.

**Occupation and residence removed (Thiyagu, 2026-12-24):** installed 10:29, waiting for the phone check: Demographics asks only age and sex (EN and TA), Review shows neither question, older answers still show as no longer asked. Before the install the encrypted database was copied to `C:/dev/ai4tb_backups/2026-12-24/` (checksum matched; it can only be opened with the key on this phone). Recordings and the X-ray were unchanged after the install.

**Stage 7:** phone check by Thiyagu (installed 2026-12-23).

**One-user change (Thiyagu, 2026-12-23):** installed 10:16. Home lists Export, Upload, Settings and Activity log with no "Admin only" heading; Settings has no People section and has "Change my PIN".

**Delete a participant, PIN screen, 4-digit PIN (Thiyagu, 2026-12-23), on the phone (in the 2026-12-24 install at the latest):** check: the PIN screen says "Welcome" with the pad in the middle; 0000 opens it; Home shows no name; Settings → Delete a participant (last section) asks for the study ID, a reason and the ID again, then the participant is gone from Records and the Activity log shows one line; the next new participant gets the freed study ID and dataset ID; Records, the study-ID card, Settings and the Dataset view show the dataset ID (AI4TB-0001…); existing participants got dataset IDs in registration order.

1. Google setup is done. It stays in "Testing" with the project account as a test user (STAGE6_PLAN §2.6). A home page and privacy policy are needed before "In production".
2. Phone check of 6a (Dataset) and 6b (Upload), installed 2026-11-21: connect the project account, upload test data, look at the folder on Drive, add an X-ray to a finished test visit, upload again.
   Also new, not yet on the phone: a temporary stand-in app icon (plain white lungs on the app blue) replacing the Flutter one. Files: `res/drawable/ic_launcher_foreground.xml`, `res/mipmap-anydpi-v26/ic_launcher.xml`, PNGs in `res/mipmap-*`.
3. Then 6c (natural-cough mode): plan first.

Upload destination (decided 2026-11-21, hospital approval for the data-collection phase): the project's own Google account and Drive (STAGE6_PLAN §2). Before real participants: clinician review of both forms (then freeze them as v1), native-speaker review of the Tamil, the other PI questions in APP_BRIEF §16 (identifiers allowed, X-ray de-identification, classification rules, export ZIP password), tuning `QualityLimits` on real coughs, buying and checking the project phones (UNPROCESSED audio), a signed release build, then turning test mode off and deleting the test data. Optional check: pull a Stage 5 cough recording (`dart run tool/pull_recordings.dart`) and confirm the WAV header again.
