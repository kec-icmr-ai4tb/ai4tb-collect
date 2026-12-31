# Progress

Updated at the end of every stage and before every git commit. Requirements: [APP_BRIEF.md](APP_BRIEF.md).

Last updated: 2026-12-31 (medical terms added to two symptom questions, dataset in four category folders: both installed on the phone, waiting for the phone check, and in release 1.2.0, built and pushed, not published yet). Finished stages in full: [HISTORY.md](HISTORY.md).

## Status

| Stage | What | Status |
|---|---|---|
| 1 | Project setup + cough recorder prototype | **Done**, tested on the phone 2026-11-14 |
| 2 | Database, form engine, EN/TA switch, visit steps 1–7, auto-save, resume | **Done**, checked on the phone by Thiyagu 2026-11-16 |
| 3 | Full cough step with quality check and retries, X-ray, review/finish (+ test-data delete) | **Done**, phone check by Thiyagu 2026-11-18 ("all is working") |
| 4 | Records list, lab results, final classification, export ZIP | **Done**: 4a records, amend, exclude, audit log, add recording; 4b lab results + final classification; 4c export ZIP + PC check tool. Installed 2026-11-18 (database upgraded v2 → v4), phone check by Thiyagu: all working |
| 5 | Workers + PIN (Worker/Admin roles), setup wizard, settings, device registration, test mode, auto-lock, encryption, screenshot block, **design upgrade** (audit log moved to 4a) | **Done** (plan: [STAGE5_PLAN.md](plans/STAGE5_PLAN.md), parts 5a–5e). Installed 2026-11-20 (database moved to the encrypted file, row counts checked against the PC backup), phone check by Thiyagu: all good, pictures approved |
| 6 | Dataset view, cloud upload, natural-cough mode | **In progress** (plan: [STAGE6_PLAN.md](plans/STAGE6_PLAN.md)): 6a Dataset view and 6b Google Drive upload built 2026-11-21, both waiting for the phone check; 6c natural cough not started |
| 7 | Field-ready changes: hospital patient ID, test selection, simple lab-report entry, lighter visit, one phone for all hospitals | **Built** 2026-12-22 ([STAGE7_PLAN.md](plans/STAGE7_PLAN.md), Parts A–E; Part F not touched). Installed 2026-12-23 over the Stage 6 app (database upgraded 6 → 7 on the phone; a copy of the database was saved on the PC first). Waiting for Thiyagu's phone check |
| 8 | Scan a lab report: read the paper report and fill in the result (the PI asked for NLP) | **In progress** ([STAGE8_PLAN.md](plans/STAGE8_PLAN.md)): 8a, the hidden test screen, installed 2026-12-28. 8b, the scan on the real test cards, built 2026-12-29 (Thiyagu chose to go ahead before the test on real reports), installed the same day, waiting for the phone check. 8c (traceability) not started |

## In progress

### Medical terms in two symptom questions (Thiyagu, 2026-12-31), installed 2026-12-31 16:16 (data checked: unchanged), waiting for the phone check
Visit form `1.7.0-draft`, wording only: no change to answers, database or dataset columns. 411 tests passing. Profile build installed over the one of 13:55; it starts without errors. Copy of the app data (test participants TEST-HUB-0001 and -0002) in `C:/dev/ai4tb_backups/2026-12-31/`.
- "Does the cough bring up phlegm (expectoration)?" / "இருமலுடன் சளி வருகிறதா (expectoration)?"
- "Coughing up blood (blood-stained sputum)" / "இருமலில் இரத்தம் (இரத்தம் கலந்த சளி)". The new Tamil is an unreviewed draft.
- To confirm with a doctor: "blood-stained sputum" can be read as phlegm with some blood only, so somebody who coughs up pure blood could be marked No. "Coughing up blood (or blood-stained sputum)" would cover both.

### Dataset in four category folders (PI and Thiyagu, 2026-12-31), installed 2026-12-31 13:55, waiting for the phone check
Suggested by the PI: split the dataset by category, not by hospital. 411 tests passing.
- **Layout, on Drive and in the export ZIP:** `confirmed_tb/`, `presumptive_tb/`, `other_respiratory/`, `healthy_control/`, each with `<StudyID>/` inside; one `manifest.csv` for everyone. It replaces `participants/<StudyID>/`. A category folder appears with its first participant. Test data has the same layout inside its own `TEST` folder.
- **Rule (Thiyagu):** the folder is the study group chosen at the visit and does not follow the final diagnosis; otherwise `presumptive_tb` would empty as results come in.
- **For training:** `presumptive_tb` holds people with and without TB. Their label is `final_classification` in the manifest, so the final diagnosis must be entered for every presumptive participant.
- **Correcting a wrong group** moves the participant's folder on Drive at the next upload (`CloudStore.moveFolder`); no recording is sent again. The upload result says how many moved.
- Folder names are in the visit form file (`folder` on the study group choices). No question changed, so the form version stays `1.6.0-draft`. No database change.
- New manifest column `folder` (`<category>/<StudyID>`); `participants_by_category` in `export_info.json`. `tool/verify_export.dart` checks that everybody is in exactly one folder, the right one. ZIPs made before today fail that check.
- **Not proven:** a move on the real Google Drive (only against a stand-in). New Tamil text `uploadMoved` is an unreviewed draft.
- **Old data:** the phone was wiped 2026-12-31 with Thiyagu's OK: the old app was uninstalled (TEST-HUB-0001 and -0003: 4 recordings, 1 X-ray; no real participants' files, no backup made) and this profile build installed fresh. It still says version 1.1.1. On Drive nothing is deleted yet: Thiyagu deletes the old `AI4TB` folder there by hand.

### Check before data collection starts (Thiyagu, 2026-12-30), installed 2026-12-31 13:55
Asked for by Thiyagu: is there any problem in recording, saving or the dataset? **Real participants must not be entered on 1.1.1 or older.** 406 tests passing.
- **Fixed:**
  - **The database key could be erased.** The key-storage plugin deletes everything it holds after any read error (`resetOnError`, on by default), which would have made all answers unreadable for good. Now off. Checked on the emulator: a damaged key gives an error, nothing is erased, and it works again once the key is right. A key made before still reads.
  - **Sound missing without a clear message.** Android hands out silence, without an error, when the app is left or a call takes the microphone. Leaving the app now ends the recording; a stretch of exact zeros (0.25 s or more, after the start) or a broken-off recording is marked `interrupted` (red). The screen stays on while recording.
  - **Headset microphone.** Recording is refused, or ended, when a headset or other outside microphone is used.
  - Recording thread at audio priority, buffer 2 s instead of 0.5 s, and recordings and X-ray copies are forced to storage before they count as saved.
  - **Drive folder followed "Working at".** Changing hospital would have started a second, full copy. The folder is now named once at the first upload (`<device ID>_<6 random characters>`, setting `cloud_folder`) and kept. An app installed again gets its own folder, so its new HUB-0001 can never replace the old one's files.
  - **Finish** saves any answer again whose save had failed, before the visit is locked.
  - **Export over 4 GB** could not be opened by Windows ("split or spanned archive"). Fixed (`large_zip.dart`) and checked with a 4.5 GB file in Windows, Explorer and unzip.
  - `participants_by_site` in `export_info.json`; the README of the dataset says that all hospitals are together and that the first 0.1 s of a recording can be zeros.
- **New test `test/features/whole_dataset_test.dart`:** 24 made-up participants at the three hospitals go through the real saving code (answers changed, recordings repeated, X-rays, lab results, set-aside, excluded, deleted, unfinished and test visits). Every cell and file of the export and of the upload is compared with what was entered, with the show-if rules worked out separately from the app's code.
- **Checked and found right:** the three real recordings of 2026-11-14 (44,100 Hz, 16-bit, mono, no gaps, sound over the whole range). They start with about 0.1 s of zeros.
- **Not proven:** the new recording code on the project phone (only on the emulator), a real headset, a real call.

**Before the first real participant:**
1. PI and doctors confirm both forms (then freeze them as v1), Tamil review, consent rules.
2. New release with these fixes, tried on the phone: cough recording, X-ray, lab result, export, Drive upload.
3. Export or upload anything to keep, remove the test build (erases its data), install the release, set up, change PIN 0000, keep the recovery code.
4. Turn test mode off: anything entered in test mode is left out of the dataset and cannot be moved into it.
5. One full trial from visit to `tool/verify_export.dart` on the PC.
6. Daily: finish the visits, then upload. The hospital ID ↔ study ID link is never exported, so keep a protected register on paper.

### Simpler question pages (Thiyagu, 2026-12-29), waiting for the phone check
Visit form `1.6.0-draft`. Thiyagu went through the numbered question list. 356 tests passing. Profile build installed on the phone 2026-12-29 14:54 over the old one (database and recordings unchanged by checksum; copy of the encrypted database in `C:/dev/ai4tb_backups/2026-12-29/`; starts without errors). Not in a GitHub release yet (1.1.1 has the old questions).
- **No "More details" button:** every question is shown in its place; optional ones say "(optional)" after the question.
- **Now required:** where recruited, chest pain, breathlessness, tiredness, loss of appetite, smoking (never / stopped / smokes now), alcohol.
- **No longer asked:** what they smoke(d) (`smoking_type`, retired; old answers kept and exported).
- **Still optional:** breathing rate, SpO₂, days of fever, year and completion of the earlier TB treatment, TB contact, X-ray date and place.
- `requiredFrom` in the form file: a visit finished with an older version may keep these empty, so it can still be amended.
- **"Smoked in the last 7 days?"** comes after Smoking and is asked only for "stopped" and "smokes now". For "Never smoked" it is hidden and saved as `no` (`implied` in the form file). If that answer is changed later, the automatic No is cleared and the question is asked. Visits made with an older form keep and export their own answer (`showIfFrom`).
- **"Please check"** under a question, on Review and on the record, when two answers contradict each other (`checks` in the form file). It never blocks:
  - cough No, coughing up blood Yes
  - fever No, measured temperature 100.4 °F or more
  - group C or D, taking TB medicines now
  - group D, known COPD or known asthma
  - under 18, consent given by the participant alone
  - earlier TB treatment before the birth year that follows from the age
- **No change to the database or the dataset columns** (schema 8 stays). `smoking` now stands before `smoked_7d`, so the two columns swap places. Contradictions are not stored: they follow from the exported answers.
- To confirm with the PI or a doctor: the rules on group C/D and TB medicines, healthy with COPD or asthma, and consent under 18. The new Tamil texts are an unreviewed draft.
- Suggested and turned down by Thiyagu for now: known COPD/asthma filled in from the group C disease, chest X-ray ticked from the X-ray step, "TB medicines now" before "treated before".

### Stage 8b (scan on the lab cards), built 2026-12-29, installed 2026-12-29 15:19 (data checked: unchanged)
- **Scan report** on the cards of CBNAAT, TrueNat, AFB smear and culture, and Take photo / Choose file at the top of a new result. Entering by hand stays as it was. Not for the radiologist's X-ray reading (free sentences), nor for changing a saved result.
- **Flow:** photo → four corners → "Does this match?" → read-back → save. If the scan could not read something, the entry page opens with that field empty and marked; the defaults (sputum, today) never fill it in.
- **Right patient?** The hospital ID on the report is compared with the participant's: same, looks different, or not found (`lib/core/scan/patient_id_check.dart`; the words before an ID are `patientIdLabels` in the terms file, `1.1.0-draft`). A warning only. The ID that was read is not kept.
- **Photo:** deleted after every scan, before the next one and at every app start.
- On phones that cannot scan (before Android 8, or 32-bit) the buttons are not shown.
- Also fixed: with very large text, "Waiting for report" ran off the edge of the lab card.
- **Messy handwriting (2026-12-29, installed 16:22):** Thiyagu reported that scanning did not work. The reader came close ("Detetecl", "Not detecteal", "Sputrem"), but words more than one letter off were dropped and the fields stayed empty. Result and sample words are now mended to the nearest known word (`_mend` in `report_parser.dart`: two letters off, three in long words, never when the start differs or another known word is as near).
  - Safety: none of 57,976 garbled forms of "not detected" (two misread letters) gives Positive. The rules before gave 539, such as "no: detected".
  - A lone "1" as day or month leaves the date empty ("11/12" had been read as "1/12"). "Report date22/12/26" is now read.
  - Checked on an emulator with Thiyagu's mock-ups (`AI4TB_mock_lab_reports_8_pages.pdf` in Downloads, outside git), clean and as photo-like copies, 16 pictures: result 14 right, 2 empty; sample 12 right, 4 empty; date 15 right, 1 empty; grade and rifampicin all right; none wrong. These are drawn on the PC, not real handwriting.
  - Known gap: culture "Positive" on one line and the organism on the next stays empty. Thiyagu was asked whether to fix it.
- **Not proven:** reading real reports, above all handwriting. Nothing marks a result as scanned yet (that is 8c). PI decisions 3–5 in STAGE8_PLAN §7 are still open; the suggestions there are followed (photo not kept, no new fields).

### X-ray file types and preview (Thiyagu, 2026-12-29), installed 2026-12-29 16:22 (data checked: unchanged), waiting for the phone check
- **Taken:** DICOM (any extension or none, also old files without the "DICM" mark), JPEG and PNG. The kind is read from the file's contents, never its name, and the saved copy is named after it (`.dcm`, `.jpg`, `.png`). The copy is still byte for byte with SHA-256.
- **Refused before copying, with the reason:** anything else (PDF, ZIP, Word), the CD's index file (`DICOMDIR`), a DICOM file without a picture, an empty file.
- **Preview:** picture on the X-ray card; "View X-ray" opens it large with zoom, also from Review and Records. Only reads the file. Uses the brightness settings in the file; at most 2,400 points on the longest side, so it is for checking the file, not for reading the X-ray.
- **Code:** `lib/core/xray/` (own DICOM reader; it keeps only picture tags, no patient details) and `lib/features/xray/xray_preview.dart`. New package `j2k` (JPEG 2000, plain Dart, works offline, MIT).
- **Storage kinds shown:** uncompressed, deflated, RLE, JPEG, JPEG lossless, JPEG-LS, JPEG 2000. The same picture stored in six ways gives identical values. Sample files: `test/fixtures/dicom/` (from pydicom).
- **Not shown, but still saved:** 12-bit lossy JPEG, High-Throughput JPEG 2000, video and other rare kinds; the card says the X-ray is saved but cannot be shown.
- **Not proven:** a file from one of the three hospitals; speed on the phone.
- **Tests:** 397 in total, all passing.

### Keyboard closes by itself (Thiyagu, 2026-12-29), installed with 8b
On the question pages the keyboard closes on a touch outside the text box (such as an answer) and on scrolling; going from one box to the next keeps it open. Wheels and a number pad of our own were discussed and not chosen.

### Stage 8a (report scan test), built 2026-12-28
Hidden screen: Developer tools → Report scan test. Nothing is saved to any participant. Full notes: [STAGE8_PLAN.md](plans/STAGE8_PLAN.md) §8.
- **Scan:** own camera screen (`camera`) or a file, four corners to drag, page straightened, text read on the phone by PaddleOCR (`paddle_ocr_native`, packed inside the app), understood by our own rule-based NLP (`lib/core/scan/`, word lists in `assets/forms/lab_report_terms_v1.json`).
- **"Does this match?"** (Thiyagu, 2026-12-26): the photo stays on top, the answers below can be corrected there. Doubtful answers are left empty, never guessed.
- **Count:** right / left empty / wrong per field, printed and handwritten apart, in `scan_test_log.json` (counts only, no report text).
- **Android:** new CAMERA permission. Scanning needs Android 8 and a 64-bit phone; the rest of the app still runs on Android 7. Release and profile builds leave out the emulator libraries (`x86_64`).
- **Tests:** 342 in total (87 new). Found and fixed on the emulator: a picked report photo was not deleted, because Android has two names for the app's temporary folder; the camera question came back right after "Don't allow".

### Check of the whole app, 2026-12-29
Asked for by Thiyagu: is all the code right, and is anything left over? Published in 1.1.1; 1.1.0 does not have these fixes. Profile build installed on the phone 2026-12-29 09:36 over the 2026-12-28 one (data kept, starts without errors); waiting for the phone check: record during a call then after it, attach an X-ray, enter one lab result by hand, the count on Home after unlocking.
- **Fixed, with a test that failed before:**
  - If the microphone could not start (e.g. in use by another app), the cough step stayed stuck on "recording" until the screen was left.
  - If Android closed the app during an upload, participants already on Drive still counted as "not uploaded", so deleting one would have given its ID out again. They are now noted in `cloud_files` before the first file is sent (empty checksum = started, not confirmed).
  - The file picker's temporary copy of an attached X-ray is now deleted after every pick, together with older leftovers (the file picker's own clean-up; the test uses a stand-in, so check it on the phone).
- **Fixed, no test of its own:**
  - A database that cannot be opened now shows the "could not start" page instead of a start-up screen that never ends.
  - Home's "participants today" is worked out again at every sign-in (it kept yesterday's date if the app stayed open overnight).
  - After the recovery code was used during a PIN lock, the next PIN screen no longer shows the old lock.
- **Removed:** 14 functions and fields nothing used, the camera-app permission entry left from the old X-ray photo feature, template comments.
- **Kept on purpose:** retired questions and choices, old log actions and database upgrade steps (old data needs them); a few unused parts of the report scan until 8b (now built).
- **Tests:** 345 in total (3 new).

## Known issues
- **Stage 8a:** reading real handwriting is unproven; the 36 practice pages were computer fonts. The Tamil scan texts are an unreviewed draft. The release app grew to 117 MB, about 68 MB of it for the report reader.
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
- Worker names are staff names and may appear on screens and in the Activity log; exports use only worker IDs (`operator_id`, `exported_by`), as before.
- The phone's 120,000 hashing rounds take about 1 s per PIN check on the phone in a debug build (estimated); a release build is faster. Check this on the phone.
- Answers are updated in place while a visit is open (not logged, see above).
- If the form version changes in a later app update, an unfinished visit continues with the new form. Each answer still stores the version it was saved with. Keeping old form files to reopen old visits may be needed later.
- The hidden cough recorder test still saves its WAVs as `PROTO_…` with JSON sidecars. These are practice files and are removed by "Delete all test data".
- Sharing a WAV through some apps (e.g. WhatsApp) may recompress it. For checking recordings, use `tool/pull_recordings.dart`.
- Open questions for the PI and clinicians are still pending (APP_BRIEF §16).
- The Dataset view rebuilds the whole table each time it opens (one set of queries per participant). That is fine for hundreds of participants; check the speed when there are thousands.
- Dataset "Space used" counts every recording and X-ray row of the chosen data kind, including unfinished visits and set-aside attempts; the "per participant" figure divides by finished participants, so it is an estimate.
- Every export is a full copy and stays on the phone (a copy saved to Downloads doubles it), and study exports cannot be deleted in the app. There is no warning when storage runs low; a full phone gives an error, not silent loss. Prefer the upload.
- An app installed again starts at study ID 0001. If real participants were already collected, set a higher first number in the setup.
- **Upload runs only while the app is open** and only when the admin taps Upload now. There is no automatic upload in the background yet. If Android stops the app mid-way, tapping Upload now again carries on.
- Files that leave the dataset after an upload stay on Drive (never deleted). Examples: an X-ray set aside later, test data deleted on the phone, X-rays switched off after they were uploaded. `visit.json` on Drive shows their status. If a participant withdraws consent, removing their files from Drive is a manual step for the study team.
- Google Drive keeps the earlier versions of a replaced CSV/JSON only for a limited time (about 30 days). The full change history stays on the phone and in `visit.json`.
- Each upload rebuilds every text file and asks Drive for its whole file list. Fine for hundreds of participants; check the speed when there are thousands.

## Decisions
- **X-ray files are checked by their contents (2026-12-29):** Thiyagu asked for all X-ray file types to work and for a preview. A file that is not an X-ray is refused, so a report PDF can't be stored as an X-ray by mistake; a real DICOM file that cannot be shown is still taken.
- **Project folder tidied (Thiyagu, 2026-12-28):**
  - The Dataset screen's code (`lib/features/dataset/`) was missing from git and GitHub since Stage 6a: the ignore rule `dataset/` hid it. Added; the data rules in `.gitignore` now start with `/`.
  - Removed: the old design previews and style reference, the Stage 7 prompt, 22 unused texts, template comments. All still in the git history. Finished stages moved to [HISTORY.md](HISTORY.md), stage plans to [plans/](plans/).
  - The first three test recordings (2026-11-14) moved from `recordings_from_phone/` to `C:/dev/ai4tb_backups/2026-11-14_first_test_recordings/`, checksums equal.
  - `flutter clean` frees the space the build files take (6 GB on 2026-12-28); the next build is slower once.
- **Standalone app (Thiyagu, 2026-12-26):** everything works offline; Google Drive upload is the only thing that may use the internet. No other third-party online service, and no library that sends data out or downloads parts later. For Stage 8 this rules out online AI and Google ML Kit (it sends usage data to Google); the report reader is packed inside the app ([STAGE8_PLAN.md](plans/STAGE8_PLAN.md) §5).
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
- **Stage 7 (Thiyagu, 2026-12-22):** decisions 1–9 in [STAGE7_PLAN.md](plans/STAGE7_PLAN.md): one phone for all three hospitals, no A6, a repeat hospital ID always blocked, follow-ups required with "Not written", answers picked not typed, whole-ID search, each test's own Positive counts (NTM is not TB), "Add a test" offers every test, Part D suggestions accepted.
- Only the newest form file is loaded. Old visits and lab entries keep working through `retired` / `addedIn` / `sameAs` markers and "historical" show-if (a retired choice still counts when deciding what was shown).
- Brand-new Dart files are formatted with `dart format --page-width=120`. Existing files are not reformatted as a whole (the committed code is not formatter-clean at any single width), to keep diffs small.
- **Stage 6 (Thiyagu, 2026-11-21):** the dataset goes to the Google Drive of a new project Google account, approved by the hospital for the data-collection phase. Only de-identified export content is uploaded, through a swappable uploader, with the `drive.file` permission only. Details and safeguards: [STAGE6_PLAN.md](plans/STAGE6_PLAN.md) §2. A dataset view (summary + table) was added to the app first (6a).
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
  - A full design upgrade, approved from a clickable preview (`design/preview/`, removed 2026-12-28, still in the git history), except that the people illustrations must look finished, Indian, and at least as clear as `design/reference/seated_person_style_reference.png` (removed 2026-12-28, still in the git history).
  - Details and order of work are in [STAGE5_PLAN.md](plans/STAGE5_PLAN.md).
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
**Before data collection (2026-12-31):** the build with the fixes of 2026-12-30, the category folders and the new wording of two symptom questions (form `1.7.0-draft`) is on the phone. Next, Thiyagu: set up the app, delete the old folder on Drive, phone check (one test visit per group, upload, correct one group, upload again), then the list "Before the first real participant" above.

**Stage 8a, report scan test (2026-12-28):**
1. Installed on the phone 2026-12-28 09:47 (profile build, fresh start with an empty database: Thiyagu had removed the GitHub release build first, so there was no data to back up). Starts without errors. Waiting for the phone check. The phone needs the release build again before real participants, which means uninstalling this one (export first).
2. No real reports are available yet (Thiyagu, 2026-12-28): first test with printed mock-up reports, no trained model for now. Later, Thiyagu scans 20–30 real reports (all three hospitals, all four tests, printed and handwritten; name, hospital number and phone number covered). Pass mark: no wrong Positive or Negative, and at least 7 of 10 results right, printed and handwritten apart.
3. PI decisions 2–5 in STAGE8_PLAN §7. 8b was built before these (Thiyagu, 2026-12-29).

When running the tests in two halves (`--total-shards 2`), start the second about 12 s after the first: started at the same moment, one half once froze.

**README for everyone, with a download button (Thiyagu, 2026-12-26):** [README.md](../README.md) is rewritten in plain language: only the basics, in English (Thiyagu): banner, download button, 3 install steps, the Home, recording and finish pages, and the moving man and woman; the developer notes are folded at the end. The pictures in `docs/readme/` come from the real screens, drawn on the PC with invented participants: `flutter test tool/readme/make_readme_pictures.dart` makes them again (run it after changing how the app looks). Android only: an iPhone version needs a Mac, a paid Apple account and a new cough recorder.

**Release 1.2.0 (Thiyagu, 2026-12-31):** version `1.2.0+4`: everything since 1.1.1 (simpler question pages, scan on the lab cards, X-ray preview, the fixes of 2026-12-30, category folders, form `1.7.0-draft`). File: `C:/dev/ai4tb_release/1.2.0/AI4TB-Collect.apk`, SHA-256 `64891107be8c47ff96ee4e154cc08f1ff26335413aa02f1292f8c757d8132df6`; the text for the release page is `release_notes.md` beside it. Checked on the PC: same signing key as 1.1.1, 411 tests passing. The release file itself has not been run on a phone; the same code runs there as a profile build. Code and tag `v1.2.0` pushed 2026-12-31. **Still to do: publish it on GitHub** (the PC has no GitHub command-line tool, so Thiyagu attaches the file on the website), then check that the README button downloads this file.

**Release 1.1.1 (Thiyagu, 2026-12-29):** version `1.1.1+3`: the fixes of the whole-app check. File: `C:/dev/ai4tb_release/1.1.1/AI4TB-Collect.apk`, SHA-256 `48f62f726a9dc4a79a9dc0a93e5ebbff60c87964bb9eb4e70ac84a3f321e9a6e`. Checked on the PC: signed with the release key, 345 tests passing. Not run on a phone or emulator (the emulator's system image is no longer on the PC); the same code runs on the phone as a profile build. Published by Thiyagu 2026-12-29 (tag `v1.1.1`). The 1.1.0 file was attached by mistake at first and swapped the same day; the README button was then checked: it downloads 1.1.1, identical to the PC file. It installs over 1.1.0 and keeps the data.

**Release 1.1.0 (Thiyagu, 2026-12-28):** version `1.1.0+2`, first release with the report scan test (hidden in Developer tools). The release version was run on an emulator in flight mode before publishing: setup, PIN, Settings, reading a report file, camera; no errors. The phone file itself (arm64) has not been run on a phone yet. File: `C:/dev/ai4tb_release/1.1.0/AI4TB-Collect.apk`. Published by Thiyagu 2026-12-28 (tag `v1.1.0`); the README button was checked the same day: it downloads 1.1.0, checksum equal to the PC file. The testing build on the phone has a different key, so it must be uninstalled before 1.1.0 goes on (erases its data; export first).

**Install from GitHub (Thiyagu, 2026-12-26):** the README button downloads `AI4TB-Collect.apk` from the newest GitHub release (the file must always have exactly this name).
- Release builds are signed with the project's permanent key, kept outside the project in `C:/dev/ai4tb_keys/` with its password; a copy of `key.properties` sits in `android/` (ignored by git). Without it a release build is not signed. **Thiyagu must keep a copy of that folder elsewhere:** if the key is lost, installed apps can never be updated.
- Build: `flutter build apk --release --target-platform android-arm,android-arm64`, rename to `AI4TB-Collect.apk`, attach to a new release `vX.Y.Z`. Raise `version:` in pubspec.yaml each time (also the number after `+`).
- The phone has a build signed with the old debug key, so it needs one uninstall first (erases its data; export first). Later versions install over it.
- Google Drive sign-in in the release build needs an Android client in Google Cloud with package `icmr.ai4tb.app` and SHA-1 `F7:4D:D5:97:5C:01:A1:3B:12:E8:ED:01:D6:2B:A9:2E:71:A5:01:62`. Thiyagu created it 2026-12-29; an upload from a release build has not been tried yet.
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
