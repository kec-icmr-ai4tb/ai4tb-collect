# AI4TB Collect — App Brief (v0.1, draft)

Data-collection smartphone app for the ICMR AI4TB-Mobile project (Kongu Engineering College; PI Dr. C. S. Kanimozhi Selvi).
Prepared 14 Nov 2026. Draft for PI and clinician review. Items marked **[CONFIRM]** need a decision before field use.

---

## 1. Purpose

The app has one job: **collect a clean, consistent, well-labelled multimodal TB dataset** (cough audio, symptoms, risk factors, vitals, chest X-ray, lab results) from participants at the study sites.

The app does **not**:
- make TB predictions, show risk scores or give any diagnosis
- give referral advice
- run AI models

AI work happens later, outside this app, using the dataset it produces.

## 2. Who uses it, and where

- **Users:** healthcare workers (nurses, lab technicians, ASHA workers, project staff). Assume basic smartphone skills only, often busy, sometimes standing, sometimes in noisy outpatient areas.
- **Places:** Hub (RTS Sanatorium / GEMC / DTC, Perundurai–Erode), Validation Site B (GMCH Ooty), Validation Site C (RGGGH Chennai).
- **Device:** one project-owned Android phone per site (to be bought). Development and testing on the developer's personal Android 16 phone.
- **Connectivity:** often poor or none. The app must work fully offline.
- **Language:** Tamil and English, changed in Settings.

## 3. Non-negotiable rules (dataset quality)

1. **No audio compression or processing.** Cough audio is saved as uncompressed PCM WAV, 44.1 kHz, 16-bit, mono, exactly as captured. No noise suppression, echo cancellation or automatic gain on the phone. No MP3/AAC/M4A, ever.
2. **Never delete or overwrite raw data.** Rejected or re-recorded cough attempts are kept and marked as rejected, not deleted. Edits to answers are logged (old value, new value, who, when). The one exception is deleting a whole participant on purpose (for example, consent withdrawn), from Settings → Delete a participant (Thiyagu, 2026-12-23): a reason is chosen and the study ID typed again to confirm; the visits, answers, consent, hospital ID, recordings, X-rays and lab results go for good; one log line keeps who, when, which study ID and why (no patient data); the study ID goes to the next new participant so the IDs have no gaps (test IDs always; a real ID only if that participant was never exported or uploaded, otherwise it stays unused); files already exported or uploaded are not touched.
3. **Every record carries its context automatically:** study ID, site, operator ID, device ID and model, Android version, app version, form version, timestamps.
4. **One participant = one study ID.** All files and answers for a person link to that ID. Each participant also has one dataset ID (see §9).
5. **"No", "Don't know" and "Not answered" are always different values.** Never collapse them.
6. **Fixed answer choices instead of free text** wherever possible. Fixed units (e.g. weight in kg only).
7. **Names, phone numbers and hospital numbers are kept apart** from research data and never included in the research export.
8. **Test data never mixes with real data.** Test mode records are stored separately and excluded from exports by default.
9. **Questions live in a versioned form-definition file**, not hard-coded in screens, so clinicians can change questions without rewriting the app. Every saved record stores the form version used.
10. **The app is standalone** (Thiyagu, 2026-12-26). Everything works offline. The Google Drive upload is the only part that may use the internet: no other online service, and no library that sends data out or downloads parts after installation.

## 4. App structure (screens)

```
PIN screen (one user, 4-digit PIN, 0000 to start)
  └─ Home
       ├─ Start new participant  → Visit flow (section 5)
       ├─ Continue incomplete     → list of unfinished visits → resumes where left
       ├─ Add lab results         → search study ID or hospital ID → one card per test (section 8)
       ├─ Records                 → list, status badges, view (read-only after lock)
       ├─ Dataset                 → summary (counts, bars) and table of the finished visits, as exported (Stage 6a)
       ├─ Export / Upload         → section 10
       └─ Settings                → site, device registration, tests per hospital, language, test mode, change PIN, delete a participant (last)
```

Home shows simple counts: today's participants, incomplete visits, reports waiting, records not yet exported/uploaded.

**One phone for all three hospitals (Stage 7, 2026-12-22):** Home shows "Working at: <hospital>" with **Change** (any worker; logged). Every new visit first asks "This patient is at <hospital>. Right?". The visit keeps that site and its study ID starts with it. The tests done at each hospital are set in Settings (and for the first hospital in the setup wizard).

**One user (Thiyagu, 2026-12-23; replaces the Worker/Admin roles of Stage 5):** the app is used by one person, so there is no list of people and no roles.
- One 4-digit PIN opens the app. It starts as 0000 and can be changed in Settings. The app locks itself after 5 idle minutes. Five wrong PINs lock it for a while, and "Forgot your PIN?" asks for the recovery code.
- The PIN screen shows the app logo and name, centred (no hospital), and says "Welcome" (no name), with a picture (form with lungs, phone recording a cough, chest X-ray) above it and the PIN pad at the bottom of the screen. Home's top bar shows the greeting only; there is no lock button, the app locks itself.
- Everything is open once unlocked: data collection, labs, records, exclude, export, upload, Settings and the activity log.
- A first-time setup wizard asks for the user's name (kept as the phone's user, not shown on screen), registers the device, and shows the one-time recovery code.

## 5. Participant visit flow

One section per screen. A progress bar shows "Step 3 of 9". **Save & exit** is available on every screen, and every screen auto-saves.

| Step | Screen | Contents |
|---|---|---|
| 1 | Eligibility & group | Cohort: A Confirmed TB / B Presumptive TB / C Non-TB respiratory disease / D Healthy control. For C: condition (COPD, asthma, pneumonia, bronchitis, NTM, other). Recruitment source (OPD, DTC referral, ward, community volunteer, patient attendant, other). |
| 2 | Consent | Written informed consent obtained (must be Yes to continue). Consent form serial number. Consent given by: self / legally authorised representative / thumb impression with witness. Separate yes/no: consent to store cough audio; consent to future research use. **[CONFIRM wording with IEC]** |
| 3 | Registration | **Hospital patient ID (given by the doctor)**, typed twice (the two must match). Trimmed and stored in capitals; letters, digits, `/` and `-` only. Stored in the protected identifiers table only. The same hospital ID can't be registered twice at the same hospital on this phone (test and real data are checked separately): the app offers to open the existing record instead. The study ID (section 9) is made when Next is pressed, and shown large from step 4 on. Nikshay ID and contact phone are no longer asked (Stage 7); old values stay in the table. **[CONFIRM which identifiers the IEC allows]** |
| 4 | Demographics | Age (years), sex (male/female/other). Occupation and residence are no longer asked (visit form `1.4.0-draft`, Thiyagu, 2026-12-24: ask only what is needed); education and socioeconomic status stopped in Stage 7. Old answers are kept and exported. |
| 5 | Vitals & body | Height (cm), weight (kg), BMI (auto-calculated, shown, not typed), temperature **[CONFIRM °C or °F, one only]**, heart rate (/min), respiratory rate (/min), SpO₂ % (optional). |
| 6 | Symptoms | Each Yes/No/Don't know: cough; cough duration (days); productive cough; haemoptysis; fever (+ days); night sweats; unintentional weight loss; chest pain; breathlessness; fatigue; loss of appetite. One optional free-text "other symptoms" field. |
| 7 | Risk factors & history | Smoking (never/former/current; the type is no longer asked from visit form `1.6.0-draft` on); smoked in the last 7 days (not asked for "never": saved as No); alcohol (never/former/current); diabetes; HIV status (positive/negative/unknown/declined); previous TB treatment (+ year, completed?); close TB contact (household/other/none/don't know); known COPD; known asthma. **Currently on anti-TB treatment? If yes, days since start** (essential for Cohort A, because treatment changes cough). |
| 8 | Cough recording | Guided recording (section 6). |
| 9 | Chest X-ray | Available? If yes, attach (section 7). |
| 10 | Tests | "Which tests is this patient having?": picture cards, tick all that apply (CBNAAT, TrueNat, AFB smear, culture, chest X-ray, or "None of these yet"). Only the tests done at this hospital are offered. Stored as codes separated by `;`. |
| 11 | Review | Summary of all answers grouped by section, each with an Edit link. Missing required items highlighted. |
| 12 | Finish | Confirmation with study ID and hospital ID shown large. Visit locked. Later changes go through an "amend" action that logs the reason. |

**Draft list:** the questions above come from the ICMR proposal's variable table (demographic, clinical, risk factors) and the CODA TB DREAM clinical variables. A clinician must review them before the form is frozen as v1.

**Lighter visit (Stage 7, visit form `1.3.0-draft`, details in [STAGE7_PLAN.md](plans/STAGE7_PLAN.md) §6):** answers are picked, not typed (only the hospital ID and the consent serial number are typed). "Other – describe" boxes, education, socioeconomic status and "other symptoms" are no longer asked. Optional questions are marked "(optional)" and shown in their place (Thiyagu, 2026-12-29; until visit form `1.5.0-draft` they were folded under "More details"). New required questions: "Smoked in the last 7 days?" and, after earlier TB treatment, "Where was the earlier TB?". Questions no longer asked keep their old answers, which are still exported.

**Show/skip logic:** follow-up questions appear only when relevant (e.g. "fever duration" only if fever = Yes). Number fields have allowed ranges. A value outside the typical range shows a soft warning ("Are you sure? 250 kg"); a value outside the possible range is blocked. Answers that contradict each other (e.g. fever = No with 101 °F) show "Please check" and never block; the rules are in the form file (`checks`).

## 6. Cough recording

**Protocol (from the proposal):** quiet room; participant seated; mask removed; phone held 15–20 cm from the mouth, microphone facing the participant; 5 solicited (voluntary) coughs within a maximum 10-second window; at least 3 valid coughs needed to proceed.

**Screen flow:**
1. **Prepare** — picture instructions (Tamil/English): distance, posture, phone orientation. Quick checklist the worker ticks: room quiet, fan/AC off if possible, mask removed, no one talking nearby. Environment: OPD room / ward / lab / home / outdoor / other.
2. **Ambient sample** — 3 seconds of silence recorded first ("Please stay quiet"). Stored as a separate WAV. Helps measure background noise later.
3. **Record** — big round button. A 10-second countdown ring and a live sound-level bar. The worker prompts the participant to cough 5 times. Recording auto-stops at 10 seconds; an early stop is allowed.
4. **Quality check** (on the phone, immediately) — traffic light with a plain-language message:
   - clipping (too loud / too close) → red, "Hold the phone a little further away"
   - level too low / mostly silence → red, "Move closer or ask for stronger coughs"
   - high background noise (compared with the ambient sample) → amber, "Background is noisy"
   - detected cough events (simple energy-peak detection, v1) → shows "4 coughs detected"
   - Pass = green with ≥3 cough events and no red flags.
5. **Accept or retry** — playback button. Retry keeps the failed attempt, marked `rejected` with its reason. Maximum attempts before the app allows "Proceed with flagged recording + reason" **[CONFIRM: suggest 3]**.

**Audio settings (must be verified on the device):**
- PCM WAV, 44,100 Hz, 16-bit, mono.
- Android audio source `UNPROCESSED` where the phone supports it; otherwise `VOICE_RECOGNITION`. Record which one was used.
- Auto gain, noise suppression and echo cancellation all **off**.
- Read the actual sample rate and format back from the saved file's header and store them. If they don't match 44.1 kHz/16-bit/mono, mark the recording invalid and alert the developer.

**Stored per attempt:** file name, attempt number, type (`solicited` / `ambient` / `natural`), accepted/rejected + reason, duration, peak level, clipping %, noise estimate, cough-event count, audio source used, actual sample rate/bit depth/channels, environment checklist, operator, timestamp, SHA-256 checksum.

**Natural cough mode (later stage):** optional passive recording during the interview, labelled `natural`, kept separate from solicited coughs. The proposal commits to this for a solicited-vs-natural comparison.

The on-device check is a simple v1 quality gate. The proposal's full Cough Activity Detection (CAD) layer can replace it later without changing the data format.

## 7. Chest X-ray

- **Available?** Yes / No / Pending (taken but not yet received).
- **Source:** the original digital file from the hospital system, copied to the phone and chosen with "Choose file" (DICOM preferred, or PNG/JPEG export). No photos of films or screens (Thiyagu, 2026-12-26: X-rays are uploaded digitally). Each file is stored with source `digital_file`; the question "What will you attach?" is no longer asked (visit form `1.5.0-draft`). Older entries may hold `film_photo` or `screen_photo`; those files are kept.
- **File types (Thiyagu, 2026-12-29):** DICOM with any extension or none, JPEG, PNG, told apart by the file's contents. Other files, a CD's index file (`DICOMDIR`) and DICOM files without a picture are refused with the reason.
- **Preview (Thiyagu, 2026-12-29):** each attached X-ray shows its picture and opens large with zoom, also from Review and Records. For checking that it is the right file, not for reading the X-ray.
- **Details:** X-ray date, view (PA / AP / lateral), place taken.
- The app copies the original file **byte for byte**, with no resizing or recompression, and stores a SHA-256 checksum.
- **Privacy warning:** X-ray files can contain the patient's name. The app marks every X-ray file as `may_contain_identifiers`. De-identification happens in the export/processing pipeline before data reaches the research dataset. **[CONFIRM approach with PI]**
- **Radiologist read** (entered later with lab results): normal / abnormal suggestive of TB / abnormal other / not read.

## 8. Lab results and final diagnosis (follow-up)

Results arrive days later. **Add lab results** → search by study ID, or by the **whole** hospital ID (a confirmation card "Hospital ID X = Study ID Y. Is this the right patient?" comes first) → one card per test chosen in the visit (Waiting for report / Entered / Not done). A test that wasn't planned can be added on this screen (every test is offered; logged).

Results are copied from the written report with big buttons (lab form `1.2.0-draft`), or filled in by **Scan report** and checked against the paper ([STAGE8_PLAN.md](plans/STAGE8_PLAN.md); it copies the report and does not interpret it):

| Field | Values |
|---|---|
| Test | CBNAAT/GeneXpert, TrueNat, AFB smear, culture (set by the card) |
| Sample | Sputum (pre-selected) / bronchoscopy wash (BAL) |
| Result (CBNAAT, TrueNat, smear) | Positive / Negative / Invalid-error-no result (NAAT only) |
| Rifampicin resistance (NAAT, when positive) | detected / not detected / not written |
| Smear grade (when positive) | scanty / 1+ / 2+ / 3+ / not written |
| Culture | Positive → TB (MTB) / NTM / type not written; negative; contaminated |
| Date on the report | today by default; no future dates |

Every test has a **Test not done** button. Before saving, a full-screen read-back shows the test, the result in big words, the date, the study ID and hospital ID: **Correct, save** / **Go back**. No free-text notes. Older entries (ZN/fluorescent smear, LJ/MGIT culture, "result not ready yet", sample and result dates) stay stored and exported with their old codes.

The **radiologist's X-ray reading** is its own card (when a chest X-ray is one of the tests) and is saved separately from the final diagnosis.

Plus the **final reference classification** by the study pulmonologist: confirmed pulmonary TB / clinically diagnosed TB / not TB (what instead: picked from a list) / indeterminate. **[CONFIRM classification rules with PI]**

**Warnings (never block saving):** a test is Positive but the final diagnosis is Not TB; the final diagnosis is Confirmed TB but no test is Positive; some tests are still waiting for their report. Culture NTM does not count as TB-positive.

A participant's record shows "Lab results pending" until a final classification is entered, and "Reports waiting: N" while chosen tests have no report yet. Home shows how many participants have reports waiting.

## 9. IDs and data structure

- **Three IDs per participant (Thiyagu, 2026-12-23):**
  - **Dataset ID** `AI4TB-<NNNN>`: one series across all hubs, in registration order (test data: `TEST-AI4TB-<NNNN>`). Made by the app with the study ID; first column of the export; never typed.
  - **Study ID (hub ID)** `<SITE>-<NNNN>`: one series per hub, made by the app (below).
  - **Hospital patient ID:** given by the hospital, typed twice at registration, protected (§5, never exported).
  - Both app-made IDs take the **lowest free number**, so a deleted participant's numbers go to the next new participant and the dataset has no gaps. Existing IDs never change (no renumbering: they are in file names, exports, Drive and on paper). The only lasting gaps: participants deleted after being exported or uploaded (their numbers stay unused). The dataset ID assumes one phone (true now); a second phone would need its own dataset-ID range.
- **Study ID:** `<SITE>-<NNNN>` (e.g. `HUB-0001`, `OTY-0001`, `CHN-0001`). The serial number runs per site, per device-registered range, so two phones can never produce the same ID. Since Stage 7 the study ID is made when Next is pressed on Registration, in one step with the duplicate hospital-ID check, so a blocked duplicate uses up no serial number. **[CONFIRM site codes]**
- **Internal IDs:** a UUID for every visit, attempt and file.
- **Device ID:** assigned at registration in Settings and stored with every record.
- **Operator ID:** the logged-in worker.
- **Tables (local database):**
  - `participants` (study ID, cohort, site, created by/at)
  - `identifiers` (study ID ↔ hospital patient ID; protected, never in research export or the audit log)
  - `consent`
  - `visits` (one per participant for now; allows repeat visits later)
  - `answers` (visit, question key, value, form version, timestamps)
  - `audio_attempts`
  - `xray_files`
  - `lab_results`
  - `final_classification` (the X-ray reading and the final diagnosis, saved separately into one row)
  - `lab_tests_added` (tests added on the lab screen after the visit; Stage 7)
  - `audit_log` (every change: who, when, old → new, reason)
  - `workers`, `settings`, `upload_queue`
- **Files:** app-private storage, named `<StudyID>_<type>_<attempt>.<ext>`, e.g. `HUB-0001_solicited_a2.wav`.

## 10. Saving, export and upload

**On the phone:** everything is saved locally first. The app works with no internet.

**Export (Stage 4):** an "Export dataset" action creates one ZIP that the worker shares by USB or the Android share sheet:
```
export_<site>_<date>/
  manifest.csv              one row per participant, all answers as columns (data-dictionary names)
  data_dictionary.csv       every column: name, label (EN/TA), type, allowed values, units, form version
  <category>/<StudyID>/     confirmed_tb, presumptive_tb, other_respiratory or healthy_control
     visit.json
     cough/<StudyID>_ambient_a1.wav, <StudyID>_solicited_a1.wav, ...
     xray/<StudyID>_xray_1.<ext>
     labs.json
  checksums.sha256
  export_info.json          app version, device, site, exported by, time, record count
```
- **Category folders (PI and Thiyagu, 2026-12-31):** the folder is the study group chosen at the visit (A–D), never the final diagnosis, so nobody moves when results arrive. Only correcting a wrongly chosen group moves a participant. Training labels for `presumptive_tb` come from `final_classification` in the manifest. The hospital is in the study ID and `site_code`.
- Identifiers are **never** included.
- Special codes: `not_answered` (left empty), `not_applicable` (hidden by the answers), `not_asked` (that form version did not ask the question). Several codes in one cell (tick-all questions) are separated by `;`. New columns `tests_added_later` and `tests_waiting`. `tool/verify_export.dart` also checks every coded answer against both form files.
- Test-mode data is excluded unless the developer explicitly includes it, and is then put in a separate `TEST_` export.
- Records are marked "exported" (date) and are not deleted.

**Cloud upload (Stage 6, destination to be decided):**
- The app uploads the same package structure to a destination through a single swappable "uploader" module.
- Uploads queue offline and retry automatically.
- Local data is deleted only after a confirmed upload **and** an admin action.
- Candidate destinations: institutional server (preferred), Kongu Google Workspace Drive, or an Indian-region cloud bucket.
- **Decided 2026-11-21:** for the data-collection phase, the Google Drive of a project-only Google account (approved by the hospital). Details in [STAGE6_PLAN.md](plans/STAGE6_PLAN.md) §2.
- **Built 2026-11-21 (6b):** upload from Home → Upload to Google Drive (admin), over Wi-Fi or mobile data, X-rays included by default. Only new or changed files are sent and each is checked against Google's checksum; nothing is deleted from the phone or from Drive, and changes made later (e.g. an X-ray added) go up at the next upload. STAGE6_PLAN §2.5.
- **[CONFIRM with PI/IEC]**: real patient data may only go to storage the ethics committee approves. Use test data only until then.

## 11. Design rules (usability for healthcare workers)

- Big touch targets (at least 56 dp high), big readable text (body ≥ 18 sp); the layout must still work with the phone's font size turned up.
- One topic per screen; short questions; no medical jargon in worker-facing text.
- Yes / No / Don't know as three big buttons side by side, not dropdowns.
- Numbers use a numeric keypad with the unit shown beside the box.
- Fixed bottom bar on every screen: **Back** (left), **Next** (right). Next stays disabled until required items are answered, and a line says what's missing.
- Progress bar and step name at the top. **Save & exit** in the top bar.
- Colour is never the only signal: icons and words too (✓ Good / ⚠ Check / ✕ Retry).
- High contrast that is readable outdoors. Light theme by default.
- Confirm before anything destructive ("Discard this attempt?").
- The language (English or தமிழ்) is chosen in the setup wizard and changed only in Settings; other screens have no language switch (Thiyagu, 2026-12-24).
- Works one-handed in portrait. Landscape is not needed.
- Auto-lock after 5 minutes idle (PIN to return). The visit stays saved.
- Clear empty states and plain error messages ("Microphone permission is off. Tap here to turn it on.").
- **Look and feel (agreed 2026-11-18; details in [STAGE5_PLAN.md](plans/STAGE5_PLAN.md) §4):**
  - A friendly, modern look with one rounded icon set and bundled Noto Sans / Noto Sans Tamil fonts.
  - Finished-looking flat-vector illustrations of Indian people, with no words inside pictures.
  - Short animations (150–400 ms) that never slow the worker down and switch off with Android's "Remove animations" setting.
  - An animated picture guide for the cough recording, with a "show to participant" view. It shows a woman if the participant's sex is Female, otherwise a man.
  - "How to use this app" on Home: the same moving pictures, by topic, to learn the app at any time.
  - No vibration or sounds while recording.

## 12. Languages

All worker-facing and participant-facing text comes from translation files (English + Tamil). No hard-coded strings. Tamil translations must be checked by a native-speaking clinician or staff member. **[CONFIRM reviewer]**

## 13. Test mode

- Turned on and off in Settings.
- A red **TEST MODE** banner shows on every screen.
- Study IDs get the prefix `TEST-`.
- Test data is stored separately and excluded from normal exports and uploads.
- One action deletes all test data (with confirmation).

## 14. Technical choices (for the developer / Claude Code)

- Flutter (stable 3.50+, Dart 3.14+). **Android only for now.** `minSdk 24` (Android 7.0). Keep the code iOS-compatible where cheap, but don't build iOS.
- Suggested packages (check pub.dev for current versions and maintenance before adding):
  - state: `flutter_riverpod`
  - navigation: `go_router`
  - local database: `drift` (SQLite), encrypted with SQLCipher when hardening (Stage 5)
  - audio: `record` (WAV encoder, 44100 Hz, 1 channel, 16-bit PCM; autoGain/echoCancel/noiseSuppress false; Android audio source unprocessed with fallback). If `record` can't guarantee unprocessed PCM WAV, write a small Android platform channel using `AudioRecord` instead.
  - playback: `just_audio` or `audioplayers`
  - files: `file_picker` (no compression), `path_provider`
  - other: `permission_handler`, `crypto` (SHA-256), `archive` (ZIP), `share_plus`, `device_info_plus`, `package_info_plus`, `uuid`
  - translations: `flutter_localizations` + `intl` (ARB files: `app_en.arb`, `app_ta.arb`)
- Form engine: questions defined in `assets/forms/visit_form_v1.json` (keys, labels EN/TA, type, choices, units, ranges, required, show-if rules). Screens are generated from it.
- Code layout: `lib/core/` (db, audio, storage, export, i18n, theme), `lib/features/<feature>/` (login, home, visit, cough, xray, labs, records, export, settings).
- Tests:
  - unit tests for the WAV header check (44100 / 16-bit / mono / PCM)
  - unit tests for the form logic (show-if, ranges)
  - unit tests for the export structure and that identifiers are excluded
- A hidden **Developer check** screen (Settings → tap version 7 times): shows the last recording's real file header values, audio source used and file size; plays the file back.
- Run `flutter analyze` and the tests before calling any stage done.

## 15. Build stages

Each stage ends with the app running on the test phone and a short checklist the developer (Thiyagu) can try himself.

| Stage | Build | Done when |
|---|---|---|
| 1 | Project setup + **cough recorder prototype**: record 10 s, play back, save WAV, show file header info and level meter; ambient sample. | WAV copied to the PC shows 44,100 Hz, 16-bit, mono, PCM (e.g. in Audacity or a script). Quiet and loud coughs keep their real loudness difference (no auto gain). |
| 2 | Local database, form engine from JSON, Tamil/English switch, steps 1–7 of the visit, auto-save, resume. | A full test participant can be entered, closed mid-way and resumed. Every screen works in both languages. |
| 3 | Full cough step with quality check and retries; X-ray step; review and finish screens. | A complete visit finishes; rejected attempts are kept; X-ray original bytes unchanged (checksum matches). |
| 4 | Records list, lab results entry, final classification, **export ZIP**. | The export opens on the PC with the structure in section 10; no identifiers inside; checksums verify. |
| 5 | Workers + PIN login (Worker/Admin roles), setup wizard, Settings, device registration, test mode, auto-lock, database encryption, screenshot block, and the **design upgrade** (new look, illustrations, animations, cough picture guide). Built in parts 5a–5e, see [STAGE5_PLAN.md](plans/STAGE5_PLAN.md). | Test-mode data is excluded from export; changes appear in the audit log; workers can't reach admin actions; the database file can't be read without the key; every screen uses the new look. |
| 6 | Cloud upload (after the destination is approved), natural-cough mode. | Upload queue survives no-internet and app restart; uploaded package matches the export. |
| 7 | Field-ready changes: hospital patient ID typed twice with a duplicate check, "Which tests?" step, one card per test with a read-back before saving, a lighter visit, one phone for all three hospitals. See [STAGE7_PLAN.md](plans/STAGE7_PLAN.md). | A repeat hospital ID is blocked; lab reports are entered from the cards; old data still opens and exports; the export passes `verify_export` with both forms. |

## 16. Open questions for the PI and clinicians

1. Final question list, wording and answer choices (clinician review of sections 5–8).
2. Which identifiers the IEC allows on the phone (hospital no., phone, Nikshay ID).
3. Temperature unit; socioeconomic scale; site codes.
4. Maximum cough retries; what to do when a participant can't produce 3 coughs.
5. X-ray de-identification approach.
6. Final reference classification rules.
7. Approved cloud/server destination for real data.
8. Tamil translation reviewer.
9. Should the export ZIP be password-protected? It would be safer if shared by WhatsApp or email, but the PC would need 7-Zip to open it. For now the ZIP has no password (decided 2026-11-18).
9. Model of the project phone(s) to buy. Preferably one model for all sites, and verify it supports `UNPROCESSED` audio before buying.
