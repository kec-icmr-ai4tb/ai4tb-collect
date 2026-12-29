# Stage 7 plan: field-ready changes

Written 2026-12-22 from `Stage7_prompt_for_Claude_Code.md` (removed 2026-12-28, still in the git history), after reading [PROGRESS.md](../PROGRESS.md), [APP_BRIEF.md](../APP_BRIEF.md) and the current code.
**Status: approved by Thiyagu on 2026-12-22, with the decisions below. Parts A–E built on 2026-12-22 and checked on the PC (`flutter analyze`: no issues; `flutter test`: 231 passing). Not installed on the phone and not committed yet, waiting for Thiyagu.**

## Decisions (Thiyagu, 2026-12-22)

These override the sections below where they differ.

1. **One phone for all three hospitals.** A single Android device runs the app at HUB, OTY and CHN.
   - **Choosing the hospital:**
     - Home shows "Working at: GEMC Perundurai (HUB)" with **Change**. Any staff member can change it, and each change is logged.
     - Every new visit starts with "This patient is at GEMC Perundurai (HUB). Right?" → **Yes** / **Change hospital**.
     - The visit keeps that site, and the study ID starts with it.
   - **Tests done:** set **per hospital** (Settings → "Tests done at each hospital", one row per site; the setup wizard asks for the starting hospital). Defaults come from the form file.
   - **The hospital-ID label** is per hospital (`labelBySite` in the form file). All three start as "Hospital patient ID (given by the doctor)" until the real names (OP number, UHID…) are known.
   - **The duplicate check on this phone** therefore covers all patients.
2. **A6 (two phones) is not needed.** Nothing is built for it.
3. **A repeat hospital ID at the same hospital is always blocked.**
4. **The follow-ups (rifampicin, smear grade, culture type) are required**, each with a "Not written" button.
5. **Answers are picked, not typed.** The culture result is one code, picked from buttons.
   - **Every "Other – please describe" box stops being asked:** lung disease, recruitment place, occupation, recording place, and "Not TB – name of the condition". "Other" stays as a button.
   - **Removed:** lab notes, final-diagnosis notes and "Other symptoms".
   - **Still typed:** the hospital patient ID and the consent form serial number.
   - Old typed answers stay stored and exported.
6. **The hospital ID search matches the whole ID only.**
7. **Warnings:** each test's own "Positive" result counts as positive. Culture NTM does not count as TB.
8. **"Add a test that wasn't planned"** offers every test, for every participant.
9. **Part D: Claude's suggestions in §6 are accepted** (keep / More / Stop, plus the two new questions). This replaces "wait before changing visit questions".

Scope: Parts A to E. Part F (cloud storage, Google Drive) is not touched. All the "Never break these" rules in CLAUDE.md still apply.

## Build notes: what differs from the plan below

- **Lab notes are removed entirely** (decision 5), not kept under "More" as §5.5 says. Old notes stay stored and exported.
- **Four more form markers on choices**, so no lab code is hard-coded in Dart:
  - `sameAs` on a retired code names the offered code it now counts as: `zn_smear` and `fluorescent_smear` → `afb_smear`; `culture_lj` and `culture_mgit` → `culture`. Old entries show on the new card.
  - `waiting` on the old `pending` results: an old "result not ready yet" entry keeps its card in **Waiting for report**.
  - `notTb` on `not_tb` and `confirmedTb` on `confirmed_ptb`: used by warnings 1 and 2.
- **An old "not ready yet" entry** is completed by updating that same entry, logged with the reason "new information" (no extra question).
- **A test added later** is logged without a reason (it adds, it changes nothing). Removing one added by mistake asks for a reason and keeps the row.
- **The hospital ID is saved when Next is pressed** on Registration, together with the duplicate check and the new study ID. If the app is closed before Next, the typed ID is not kept and must be typed again.
- **Tests per hospital** are in Settings as "Tests done at each hospital", one row per site (decision 1), instead of one "Tests done here" row.
- **Export:** two new columns, `tests_added_later` and `tests_waiting` (also in `labs.json`). `verify_export` now also checks every coded answer against both form files.

---

## 1. In short

| Part | What changes | Where the questions live |
|---|---|---|
| A | Registration asks only "Hospital patient ID (given by the doctor)", typed twice. Nikshay ID and phone are no longer asked or shown. The same hospital ID at the same site can't be registered twice on this phone. Lab results can be found by hospital ID. | visit form `1.3.0-draft` |
| B | New visit step "Which tests is this patient having?" (picture cards, tick all that apply) just before Review. Each site sees only its own tests. Tests can be added later from the lab screen. | visit form `1.3.0-draft` |
| C | The lab screen becomes one card per chosen test (Waiting for report / Entered / Not done). Results are entered with big buttons that match the report, then checked on a full-screen read-back. Warnings, which never block saving, when the tests and the final diagnosis disagree. | lab form `1.2.0-draft` |
| D | **Proposal only:** a table of every visit question with a suggestion (keep required / optional under "More details" / stop asking), plus two new questions. Nothing changes until you answer. | — |
| E | Tests for every part, one end-to-end screen test, updated paperwork. `flutter analyze` and `flutter test` at the end. No phone install and no commit until you say so. | — |

Visit: 11 steps become 12. Database: version 6 becomes 7 (one new table; nothing is changed or removed in the existing tables).

---

## 2. How old data keeps working (applies to A–C)

The app loads only the newest version of each form file. Visits and lab entries saved under older versions are shown and exported through it. To keep this safe, the form files gain a few markers. Old codes are never deleted from the files:

1. **Retired questions and choices.** A question or choice we stop asking stays in the form file with `"retired": "1.3.0-draft"` (the version it stopped in).
   - It is never offered for new entries.
   - Its label is still used to show old answers, and it stays in the export and the data dictionary, marked "earlier form versions only".
   - Examples: Nikshay ID, contact phone, `zn_smear`, `culture_lj`, the result choice "Result not ready yet", the sample date.
2. **Added questions.** A new question carries `"addedIn": "1.3.0-draft"`. When an older visit or lab entry has no answer for it, the export writes a new code **`not_asked`** ("this question was not in the form version used"). Without this, the export would wrongly say `not_answered`.
3. **Lab entries export what was saved.** A lab entry only ever stores answers to questions that were on screen when it was saved. So when a lab entry has a stored answer, the export and the screen show it, even if the new form would no longer ask that question.
   - Example: an old CBNAAT entry with "MTB not detected" and rifampicin "Not applicable" keeps `no_mtb`.
   - Without this rule, the new show-if would turn it into `not_applicable`.
4. **A rule for later form changes:** never change an existing question's show-if or the meaning of a code. Add a new key or code instead. Visit answers keep today's rule (an answer hidden by an earlier answer is exported as `not_applicable`). That stays correct because Stage 7 changes no show-if on existing visit questions.

The export's special codes become: `not_answered` (optional, left empty), `not_applicable` (hidden by an earlier answer), `not_asked` (not in that form version). `no` and `dont_know` stay separate from all three.

---

## 3. Part A: hospital patient ID

### 3.1 The question
- **Same storage key as today, new wording.** The key stays `hospital_reg_no`, with the new label "Hospital patient ID (given by the doctor)" (EN + TA).
  - It already lives only in the protected identifiers table.
  - It is already covered by the export check and the "no identifiers" tests.
  - Existing (test) participants keep their numbers and can be searched.
- **Form markers:**
  - `"confirmTwice": true`: two boxes, "Hospital patient ID" and "Type it again". The value is used only when both match. The second entry is never stored.
  - `"normalize": "upper"`: spaces at the ends are trimmed and letters become capitals before checking and storing.
  - `"pattern": "^[A-Z0-9/-]+$"`: letters, digits, `/` and `-` only. A space in the middle shows "Only letters, numbers, / and -".
  - Maximum 40 characters, as today. It stays required.
- **Old values are not rewritten** (e.g. `opd-123` stays as typed). Comparisons trim and capitalise both sides, so old values still match.
- Nikshay ID and contact phone get `"retired"`. They are no longer asked or shown on Review, Records or Amend. Their stored values stay in the identifiers table, untouched.

### 3.2 When the study ID is made (change)
Today the study ID is made as soon as the visit **reaches** the Registration step, before the hospital ID is typed. To meet "do not register the person again", it moves:
1. Staff type the hospital ID twice and press **Next**.
2. In one database transaction, the app:
   - checks for the same site + hospital ID (real and test data separately)
   - if there is no match, makes the study ID
   - saves the hospital ID to the identifiers table
3. The study ID is then shown large at the top of the next step, as today.

Until Next, the typed ID is held only on screen. If the app is closed before Next, it must be typed again.

Visits already in progress that have a study ID keep it. The duplicate check still runs when their hospital ID is saved.

### 3.3 Duplicate found
- A dialog says: "This patient is already in the study as HUB-0007. Open that record?"
  - **Open HUB-0007**: this new visit is ended, like a visit ended for no consent. It is kept, gets no study ID, and its reason is `already_registered=HUB-0007`. The existing record then opens.
  - **Check the number**: stay on the step to correct a typing mistake.
- "Already in the study" includes excluded participants and participants whose visit is still in progress.
- **The same check runs in Amend.** Changing a finished visit's hospital ID to one that is already used at that site is refused with the same message.
- **Uniqueness is per site.** The site is the participant's own site code (the code inside the study ID), so HUB and OTY can share an ID. Test data is checked only against test data, and real data only against real data.
- No database rule enforces this. The check and the save run in one transaction on the phone's single database connection, so two saves can't slip past each other. A test covers it.

### 3.4 Never in exports or logs
- The audit log already records only "added / changed / removed" for identifiers. The duplicate check and the lab search are not logged with the value.
- The existing test that searches every byte of every export file for identifier values gets the new flow added:
  - the value typed twice, and its capitalised form
  - every file: `manifest.csv`, `lab_results.csv`, `visit.json`, `labs.json`, `data_dictionary.csv`, `export_info.json`, `README.txt`
  - the Dataset view table
- The read-back screen (Part C) shows the hospital ID, but it is never saved into the lab answers. A test checks this.

### 3.5 Finding a patient when the report arrives (A7)
- The search box on the Lab results list matches study ID, study number (`12`) **or** hospital patient ID. The search runs on the phone only.
- A hospital ID matches only when the **whole ID** is typed (spaces and capitals ignored). This stops partial typing from listing other patients' hospital numbers.
- Tapping a hospital-ID match first shows a confirmation card:
  - "Hospital ID 12345 = Study ID HUB-0007. Is this the right patient?"
  - **Yes, open** / **No**
- The list itself never shows hospital IDs.

### 3.6 Finish screen (A8)
Under the large study ID: "Hospital ID: 12345" (smaller), above the existing "write the study ID on the hospital paper" picture. It is shown on the phone only.

### 3.7 Same patient on two phones of one hub (A6): **proposal only, not built**
The problem: phone HUB-01 can't see HUB-02's data, so the same patient could be registered on both.

**Proposal: a site key and a one-way code.**
1. **Site key.** The admin makes it once, on the first phone of the site (Settings → This phone → "Duplicate check across phones").
   - 32 random bytes, shown as a 24-character code in groups (`ABCD-EFGH-…`), like the recovery code.
   - Typed into every other phone of that site.
   - Kept in the phone's secure key store. Never exported, logged or shown again.
   - Each phone shows a 4-character **fingerprint** of the key, so the admin can see at a glance that all phones of the site use the same key.
2. **Code per participant.** `HMAC-SHA256(site key, site + hospital ID)`: a code that can't be turned back into the hospital ID without the key.
3. **How phones compare codes.** Two options:
   - **(a) No internet needed (my suggestion for now).** Each export gets a separate file `linkage/hospital_id_codes.csv` (study ID + code). A new PC tool, `dart run tool/check_duplicates.dart <zip> <zip> …`, lists study IDs from different phones that share a code. Because it is a separate file, it can be left out before the dataset goes to anyone outside the study team.
   - **(b) Later, with the Drive stage.** Each phone uploads its code list to the site's Drive folder. At upload, it reads the other phones' lists and shows "HUB-0007 here may be the same patient as HUB-0512 on HUB-02".
4. **Risk to discuss with the PI/IEC.** Hospital IDs are short. Anyone who has the site key **and** a code file could try every number and find the hospital ID. The key must therefore stay on the phones, and the code file counts as pseudonymised linkage data (APP_BRIEF §3.7).
5. **Simpler option.** APP_BRIEF §2 plans one phone per site. If each hub really has one phone, or only one phone per hub registers new participants while the others enter labs, this isn't needed yet.

---

## 4. Part B: "Which tests is this patient having?"

### 4.1 The step
- A new visit step, `tests`, comes after the Chest X-ray step and just before Review. The visit becomes 12 steps.
- It has one question, `tests_planned`:
  - type `multi_choice`, role `tests_planned`, required, `addedIn 1.3.0-draft`
  - shown as picture cards, tick every test that applies:

| Code | Label (EN) | Icon |
|---|---|---|
| `cbnaat` | Sputum CBNAAT (GeneXpert) | `lab_naat` |
| `truenat` | TrueNat | `lab_naat` |
| `afb_smear` | Sputum AFB smear | `lab_smear` |
| `culture` | Sputum culture | `lab_culture` |
| `chest_xray` | Chest X-ray | `step_xray` |
| `none` | None of these yet | new icon `tests_none` |

- "None of these yet" is `"exclusive": true`: ticking it clears the others, and ticking a test clears it.
- **Bronchoscopy** is not a test. It is a sample type on each result (Part C).

### 4.2 Each hub sees only its tests
- **The list lives only in the form file.** `tests_planned` carries the site defaults:

  ```json
  "siteDefaults": {"HUB": ["cbnaat", "afb_smear", "culture", "chest_xray"], "OTY": "all", "CHN": "all"}
  ```

  Nothing is hard-coded in Dart.
- **The site's own choice** is a new phone setting, `site_tests`, the list of codes done at this site.
  - If it isn't set (e.g. phones set up before Stage 7), the site defaults from the form are used.
  - The setting only **filters** what the card step offers. "None of these yet" is always offered.
- **Setup wizard:** a new page after "Site": "Which tests are done at this hospital?". The cards are pre-ticked with the site defaults and saved in the setup transaction.
- **Settings → This phone:** a new row "Tests done here: CBNAAT, AFB smear, Culture, Chest X-ray" with **Change**. It is admin only and logged old → new.
- Earlier answers always show with their full names, even if the site later stops offering that test.

### 4.3 How it is stored (form engine)
- **New question type `multi_choice`.** The value is the chosen codes in form order, joined by `;`, e.g. `cbnaat;afb_smear;chest_xray`. Codes never contain `;`.
- **"Answered"** means at least one code.
- **New show-if rule `includes`:** `{"field": "tests_planned", "includes": "chest_xray"}`. It is allowed only on `multi_choice` questions.
- **Checks when the form loads:**
  - codes are unique and are not the reserved codes
  - at most one exclusive choice
  - `siteDefaults` names only real codes and real sites
  - `includes` refers to a `multi_choice` question
- **Export:** one column `tests_planned` with the same `cbnaat;afb_smear` text. The data dictionary says "codes separated by ;".

### 4.4 Adding a test later (B4)
- On the participant's lab screen: **Add a test that wasn't planned** → choose the test (picture cards, from the form).
  - Tests already on the screen are not offered again.
  - A test the site doesn't do can still be added, because a test may be done elsewhere.
- The visit is **not** amended.
- It is saved in a new table, `lab_tests_added` (§7), and logged as `lab_test_added_later`, with who, when and which test.
- A test added by mistake can be **set aside** with a reason (never deleted), like a lab entry.

---

## 5. Part C: lab results copied from the written report

### 5.1 Participant lab screen
- **One card per test.** The tests are: chosen in the visit, plus added later, plus any test type that already has an entry (e.g. old entries).
- **Card status:**
  - **Waiting for report**: no entry yet. Old entries saved as "Result not ready yet" also count as waiting.
  - **Entered**: shows the result chip, report date and sample.
  - **Not done**: "Test not done / sample rejected" was chosen.
- **Card actions:**
  - Waiting → **Enter report**
  - Entered / Not done → **Change** (a reason is needed, as today) and **Set aside** (entered by mistake). After a set-aside, the card goes back to Waiting.
  - Entered → **Add another result for this test** (e.g. a repeat CBNAAT after an invalid result).
- **Chest X-ray card** = the existing radiologist's reading (`xray_read` + date). It is stored in the participant's follow-up row as today. "Not done" for an X-ray is stored as the existing `not_read` code, relabelled "Not done / not read".
- Under the cards: **Add a test that wasn't planned**, then the **Final diagnosis** card, then the change history (as today).
- **Warnings** (§5.6) show as amber boxes above the Final diagnosis card.

### 5.2 Entering a result
- The test type comes from the card. It is saved as `lab_test_type` but is not asked again.
- One screen: the test name and icon at the top, then big buttons matching the report words:

| Test | Result buttons → stored code | Follow-up (only if Positive) |
|---|---|---|
| CBNAAT / TrueNat | Positive (MTB detected) → `mtb_detected` · Negative (MTB not detected) → `mtb_not_detected` · Invalid / error / no result → **`no_valid_result`** (new) | "Rifampicin resistance on the report": Detected `detected` · Not detected `not_detected` · Not written **`not_written`** (new) |
| AFB smear | Positive → `mtb_detected` · Negative → `mtb_not_detected` | Grade: Scanty `scanty` · 1+ `1plus` · 2+ `2plus` · 3+ `3plus` · Not written **`not_written`** (new) |
| Culture | Positive · Negative → `negative` · Contaminated → `contaminated` | "Type written on the report": TB (MTB) → `positive_mtb` · NTM → `positive_ntm` · Not written → **`positive_type_not_written`** (new) |
| Chest X-ray | the existing reading: Normal · Abnormal – suggests TB · Abnormal – other · Not done / not read | — |

- **Every test also has:**
  - **Sample** (not for the X-ray): Sputum **`sputum`** (new, pre-selected) · Bronchoscopy wash (BAL) `bal` (kept).
  - **Report date:** today by default, calendar, no future dates. It reuses the existing key `lab_result_date`, relabelled "Date on the report", because the meaning is the same.
  - **Test not done / sample rejected:** a separate button at the bottom that stores **`not_done`** as the result.
  - **More** (folded): Notes, optional, with the existing "no names or phone numbers" warning.
- **Codes kept** where the meaning is unchanged: `mtb_detected`, `mtb_not_detected`, `positive_mtb`, `positive_ntm`, `negative`, `contaminated`, `detected`, `not_detected`, the smear grades, `bal`, `cbnaat`, `truenat`.
- **Codes added** (meaning changed or new): `afb_smear`, `culture`, `sputum`, `no_valid_result`, `not_written`, `positive_type_not_written`, `not_done`.

**How the culture follow-up is stored.** The culture result is one stored value, so it lines up with old entries in the same export column, as you asked. "Positive" opens the type row, and the type picked decides the code (`positive_mtb` / `positive_ntm` / `positive_type_not_written`). This needs a small form-engine feature, **grouped choices**: several codes shown under one button that opens a second row.

**Same code, different words.** A smear "Positive" and a CBNAAT "Positive (MTB detected)" share the code `mtb_detected`, as old smear entries did. The buttons read differently through **choice labels that depend on an earlier answer** (`"labelIf"`). The "Invalid / error / no result" button is offered only for CBNAAT/TrueNat (**a show-if on a choice**).

### 5.3 Stored codes and the new lab form
- **Lab form `1.2.0-draft`.** The same keys are kept, so old and new entries share export columns.
- **Retired** (shown and exported for old entries only):
  - test types `zn_smear`, `fluorescent_smear`, `culture_lj`, `culture_mgit`, `other`
  - the question `lab_test_other`
  - samples `sputum_spot`, `sputum_morning`, `induced_sputum`, `other`, and `lab_sample_other`
  - the question `lab_sample_date`
  - results `invalid`, `error`, `pending`
  - rifampicin `indeterminate`, `no_mtb`
  - smear grade `negative` (the grade is now asked only when Positive)
- **Roles added** so no test logic is hard-coded:
  - `result` on `lab_result` and `lab_culture_result`: what the card status reads
  - `"tbPositive": true` on `mtb_detected` and `positive_mtb`: used by the warnings
  - `"testCode": "chest_xray"` on the X-ray reading step: links the card
- **The X-ray reading and the final diagnosis are saved separately** (they share one row per participant, as today).
  - A participant counts as "Lab results pending" (no final diagnosis) until the **final classification answer** is there. Today, "pending" ends as soon as that row exists.
  - All existing rows have the answer, so nothing changes for them.
- **One more export rule.** `xray_read` is exported as `not_applicable` when the chest X-ray was not among the participant's tests and nothing was entered.

### 5.4 Read-back before saving (C4)
- **Check and save** opens a full screen showing:
  - test name and sample
  - the result in big coloured words, with an icon too (colour is never the only signal):
    - red ＋: Positive / detected
    - green −: Negative
    - amber: invalid, contaminated, not done, not written
  - follow-up (rifampicin / grade / type)
  - report date
  - study ID and hospital ID
- Two big buttons: **Correct, save** and **Go back**.
- **First entry:** no reason needed, logged as "First entry". **Later changes:** reason first, then the old → new list, then the read-back, as today.

### 5.5 Removed from the lab entry screen (C5)
- **Removed:**
  - sample collection date
  - the separate result date (the report date replaces it)
  - "Other test" free text
  - the sample types we don't use
- **Kept:** notes, now optional and folded under **More**.
- Old answers to all of these stay stored, shown on old entries and exported.

### 5.6 Final classification and warnings (C6)
- **The Final diagnosis screen** asks only the final classification step (the X-ray reading moved to its own card).
- **Warnings** show on the lab screen and again in the save dialog. They **never block saving**:
  1. "A test is Positive, but the final diagnosis is Not TB." (any kept entry with a `tbPositive` code + `not_tb`)
  2. "The final diagnosis is Confirmed TB, but no test is Positive." (`confirmed_ptb` + no `tbPositive` entry)
  3. "Some tests are still waiting for their report: AFB smear, Culture."
- NTM-positive culture does not count as TB-positive. **Please confirm** (§10, Q8).

### 5.7 "Reports waiting" counts (C7)
- **Reports waiting** = participants with a finished visit, not excluded, with at least one card in Waiting.
- **Home:** the "Lab results pending" tile becomes **Reports waiting**.
- **Lab results list:** filter chips **Reports waiting** · **No final diagnosis** · **All**. Each card shows "2 reports waiting".
- **Records** keeps its "Lab results pending" badge (no final diagnosis) and gains a "Reports waiting" badge.

---

## 6. Part D: making the visit lighter (proposal, waiting for your answers)

Nothing below changes until you answer.
- **"Needed"** = the training model or the study's labels need it.
- **"Ethics"** = needed for the consent record, not for the model.
- **"More"** (dropped 2026-12-29: all questions are shown, and several of these are now required, see PROGRESS.md) = optional, folded under "More details (optional)" at the bottom of the step. This needs a small form marker (`"more": true`); empty answers are stored as `not_answered`, as today.
- **"Stop"** = retired: no longer asked, old answers kept (§2).

| Step | Question | Kind | Today | Proposal |
|---|---|---|---|---|
| 1 | Study group `cohort` | Needed | required | **keep required** (must) |
| 1 | Which lung disease `c_condition` (group C) | Needed (label of group C) | required | keep required |
| 1 | Name of the disease `c_condition_other` | Useful | required | keep required when "Other" (one line) |
| 1 | Where recruited `recruitment_source` (+ other) | Useful (selection bias) | required | More |
| 2 | Written consent `consent_written` | Ethics | required | **keep required** (must) |
| 2 | Consent form serial number | Ethics (links to the paper form) | required | keep required |
| 2 | Consent given by | Ethics | required | keep required |
| 2 | Audio consent `consent_audio_storage` | Needed | required | **keep required** (must) |
| 2 | Future research use | Ethics | required | keep required |
| 3 | Hospital patient ID | Needed (finding reports) | required | **Part A** |
| 3 | Nikshay ID, phone | — | optional | **Stop (Part A)** |
| 4 | Age, sex | Needed | required | **keep required** (must) |
| 4 | Occupation (+ other) | Useful (dust / mining exposure) | required | More |
| 4 | Residence | Useful | required | More |
| 4 | Education | Not needed | required | Stop |
| 4 | Family's economic status | Not needed (placeholder scale) | required | Stop |
| 5 | Height, weight (BMI calculated) | Needed | required | **keep required** (must) |
| 5 | Temperature, heart rate | Needed | required | **keep required** (must) |
| 5 | Breathing rate | Useful (takes a full minute to count) | required | More |
| 5 | SpO₂ | Useful | optional | More |
| 6 | Cough + days of cough | Needed | required | **keep required** (must) |
| 6 | Cough brings up phlegm `cough_productive` | Needed (wet vs dry cough sound) | required | keep required |
| 6 | Coughing up blood, fever | Needed | required | **keep required** (must) |
| 6 | Days of fever | Useful | required | More |
| 6 | Night sweats, weight loss | Needed | required | **keep required** (must) |
| 6 | Chest pain, tiredness, loss of appetite | Useful | required | More |
| 6 | Breathlessness | Useful (COPD/asthma vs TB) | required | More |
| 6 | Other symptoms (free text) | Not needed (free text can hold names) | optional | Stop |
| 7 | **New: Smoked in the last 7 days?** `smoked_7d` (Yes / No / Don't know) | Needed | — | **add, required** |
| 7 | Smoking (never / former / current) + type | Useful | required | More |
| 7 | Alcohol | Not needed | required | More |
| 7 | Diabetes, HIV status | Needed | required | **keep required** (must) |
| 7 | Earlier TB treatment | Needed | required | **keep required** (must) |
| 7 | **New: Where was the earlier TB?** `prev_tb_site` (Lungs / Outside the lungs / Both / Don't know), only if earlier treatment = Yes | Needed | — | **add, required** |
| 7 | Year of earlier treatment | Useful | optional | More |
| 7 | Earlier treatment completed | Useful | required | More |
| 7 | Close TB contact | Useful | required | More |
| 7 | Known COPD, known asthma | Needed (other causes of a cough sound) | required | keep required |
| 7 | On TB medicines now + days | Needed | required | **keep required** (must) |
| 8 | Cough step checklist (room quiet, fan off, mask off, no talking) | Needed (explains noisy recordings) | required | keep required |
| 8 | Where is the recording made (+ other) | Needed (background type) | required | keep required |
| 8 | The cough recording | Needed | required | **keep required** (must) |
| 9 | X-ray available, what you attach (source) | Needed | required | **keep required** (must) |
| 9 | X-ray view (PA / AP / lateral) | Needed (image model) | required | keep required |
| 9 | X-ray date | Useful (how recent) | required | More |
| 9 | Where the X-ray was taken | Not needed | required | More |
| 10 | Tests chosen (Part B) | Needed | — | required (Part B) |

Result if accepted: about 20 fewer required taps per visit. The two new questions would be added with `addedIn`, so older visits export them as `not_asked`.

---

## 7. Database migration (schema 6 → 7)

- **One new table, `lab_tests_added`.** These are the tests added after the visit (B4):
  - `id` (UUID), `study_id` → participants
  - `test_code` (a `tests_planned` code)
  - `status` (`kept` / `rejected`), `status_reason`, `status_changed_at`
  - `added_at`, `added_by`, `device_id`, `app_version`, `form_version`, `is_test`
- **No existing table or row is changed, renamed or removed.**
  - The hospital ID stays in `identifiers` under its existing key.
  - Old Nikshay / phone rows stay as they are.
- **The new phone setting** `site_tests` is a row in `settings` (no schema change).
- **"Delete all test data"** also removes test rows of `lab_tests_added`. Real rows are never touched.
- **Upgrade test.**
  - A new `test/core/db/schema_v6.sql` holds today's layout.
  - The test fills it like a Stage 6 phone: a participant with a hospital number, Nikshay and phone, a finished visit (form `1.2.0-draft`), old lab entries (ZN smear, culture LJ, "not ready yet"), a classification, an export and a `cloud_files` row.
  - It upgrades to 7 and checks that every row and value is unchanged and that the new table exists.
  - The earlier upgrade tests (from v1–v5) keep passing.
- **Before installing on the phone:** pull a backup of the database as in earlier stages. The file is encrypted now, so we keep an export ZIP plus the encrypted file.

---

## 8. Files

### Changed
| File | Change |
|---|---|
| `assets/forms/visit_form_v1.json` | version `1.3.0-draft`; hospital ID wording + `confirmTwice` / `normalize` / pattern; Nikshay + phone `retired`; new `tests` step with `tests_planned` |
| `assets/forms/lab_form_v1.json` | version `1.2.0-draft`; new choices and labels (§5.2–5.3), retired ones kept, roles `result` / `tbPositive` / `testCode`, `default`s, `more` on notes |
| `lib/core/forms/form_definition.dart` | `multi_choice`; choice `exclusive`, `retired`, `showIf`, `labelIf`, group; question `retired`, `addedIn`, `confirmTwice`, `normalize`, `default`, `more`, `siteDefaults`; `AnswerCodes.notAsked`, `notDone`; new roles; load-time checks for all of these |
| `lib/core/forms/show_if.dart` | `includes` rule |
| `lib/core/forms/form_logic.dart` | multi-choice values, defaults, capitalising, retired questions never asked, form-version comparison, "what to export / show for this entry" (§2) |
| `lib/core/db/tables.dart`, `app_database.dart`, `app_database.g.dart` (regenerated) | `lab_tests_added`, schema 7, migration |
| `lib/core/db/visit_repository.dart` | `registerHospitalId` (check + study ID + save in one transaction), `findByHospitalId`, duplicate error |
| `lib/core/db/amend_repository.dart` | duplicate check when the hospital ID is amended |
| `lib/core/db/lab_repository.dart` | add / set aside a test added later; save X-ray reading and final diagnosis separately; "classified" = final answer present; reports-waiting count |
| `lib/core/db/records_repository.dart` | same "classified" meaning; reports-waiting badge |
| `lib/core/db/audit_repository.dart` | actions `lab_test_added_later`, `lab_test_added_set_aside` |
| `lib/core/db/settings_store.dart`, `phone_settings_repository.dart` | `site_tests`: load (with form defaults), change (admin, logged) |
| `lib/core/db/test_data_cleaner.dart` | new table |
| `lib/core/export/dataset_exporter.dart` | `not_asked`; lab entries export stored answers (§2.3); `tests_planned`; new columns `tests_added_later`, `tests_waiting`; `xray_read` rule; dictionary: retired codes marked, `;` lists, new special code; `labs.json` lists added tests; `lab_status` from the final answer |
| `lib/core/export/export_check.dart`, `tool/verify_export.dart` | load the lab form too; **new check: every coded cell is one of its allowed codes** (or a special code; `;` lists split); retired identifier keys still count as identifiers |
| `lib/features/visit/visit_controller.dart` | study ID made after the hospital ID is confirmed; duplicate result; ends the visit with `already_registered=…` |
| `lib/features/visit/visit_screen.dart` | duplicate dialog; hospital ID on Finish |
| `lib/features/visit/widgets/question_tile.dart` | multi-choice picture cards with ticks; two-box entry; grouped choices; labels/choices that depend on earlier answers; site filter; retired hidden |
| `lib/features/visit/widgets/review_view.dart` | multi-choice shown in words; retired hidden; "not asked (older form)" |
| `lib/features/visit/widgets/visit_parts.dart` | `StudyIdCard` with optional hospital ID line |
| `lib/features/records/record_screen.dart`, `amend_screen.dart`, `history_tile.dart` | retired hidden; two-box hospital ID with duplicate check in Amend; new log lines |
| `lib/features/labs/labs_screen.dart` | hospital ID search + confirmation card; filters Reports waiting / No final diagnosis / All |
| `lib/features/labs/participant_labs_screen.dart` | test cards, add a test not planned, warnings, X-ray card, final diagnosis card |
| `lib/features/labs/lab_entry_screen.dart` | entry for one test from its card: big buttons, follow-ups, sample, report date, More, Not done |
| `lib/features/labs/labs_providers.dart` | cards, waiting counts, warnings |
| `lib/features/home/home_screen.dart` | Reports waiting tile |
| `lib/features/setup/setup_wizard.dart` | "Tests done at this hospital" page |
| `lib/features/settings/settings_screen.dart`, `activity_screen.dart` | "Tests done here" row; new log lines |
| `lib/features/dataset/dataset_columns.dart`, `dataset_screen.dart` | multi-choice cells in words, new columns in their groups (the Tests group comes from the form) |
| `lib/app.dart` | routes for the read-back and the confirmation card |
| `lib/core/ui/app_icons.dart` | `tests_none`, `report_waiting` |
| `lib/core/i18n/app_en.arb`, `app_ta.arb` (+ generated) | all new text, EN + TA |
| `docs/APP_BRIEF.md`, `docs/PROGRESS.md` | updated at the end |

### New
| File | What |
|---|---|
| `lib/core/labs/lab_cards.dart` | pure logic: cards from chosen + added + entered tests, status, warnings (tested without screens) |
| `lib/core/identity/hospital_id.dart` | trim, capitalise, check characters, compare |
| `lib/features/labs/lab_readback_screen.dart` | full-screen read-back |
| `test/core/db/schema_v6.sql` | today's layout for the upgrade test |
| `test/core/labs/lab_cards_test.dart`, `test/features/stage7_flow_test.dart` | see §9 |

Not touched: anything under `lib/core/cloud/` and `lib/features/upload/` (Part F). The upload sends whatever the exporter produces, so the new columns reach Drive without changes there.

---

## 9. Tests (Part E)

**Unit and database tests**
1. **Upgrade 6 → 7** with Stage 6 data (§7); the earlier upgrade tests still pass.
2. **Form files:**
   - both new versions load
   - every retired code still has EN + TA labels
   - `siteDefaults` and `includes` are valid
   - no identifier outside Registration
   - the loader rejects bad markers (two exclusive choices, `includes` on a single-choice question, unknown site)
3. **Hospital ID:**
   - trimmed and capitalised
   - bad characters refused
   - the two boxes must match
   - **same site + same ID blocked; different site allowed; test vs real kept apart**
   - excluded and in-progress participants still block
   - an ended duplicate visit gets no study ID and wastes no serial number
   - Amend to a used ID is refused
   - no value in the audit log
4. **Nikshay ID and phone no longer asked** (not in any step's questions, not on Review / Records / Amend); old values still in the table, untouched.
5. **No hospital ID anywhere in an export** (every file, byte search, including the capitalised form) or in the Dataset table.
6. **Multi-choice:** stored as `;` codes in form order, "None" clears the others, `includes` show-if, the site filter.
7. **Each result type stored with the right code:** one test per row of the §5.2 table, plus Not done, sample default `sputum`, report date default today and no future date.
8. **Old entries:** an old ZN-smear / LJ-culture / "not ready yet" entry shows on its card with its old words and exports its stored codes. New questions export `not_asked` for old visits and lab entries.
9. **Cards and counts:** Waiting / Entered / Not done; set aside → Waiting; a test added later appears and is logged; the reports-waiting count.
10. **Warnings C6:** each of the three appears exactly when it should, and saving still works.
11. **Export:** new columns are in the data dictionary; the coded-value check catches a wrong code; `verify_export` passes.

**Screen tests**
- **Read-back screen:** shows test, sample, result in big words, date, study ID and hospital ID. "Go back" saves nothing. "Correct, save" saves once.
- **Setup wizard:** the Tests page with the site defaults. **Settings:** "Tests done here" changed and logged.
- **The end-to-end test (E2):**
  1. register with a hospital ID typed twice (first a mismatch, then a match)
  2. choose tests
  3. finish the visit; Finish shows the hospital ID
  4. a second visit with the same ID is blocked
  5. Lab results → search by hospital ID → confirmation card
  6. enter each result from a "report" (CBNAAT Positive + rifampicin, smear Positive + grade, culture Positive → NTM, X-ray reading, one Not done) through the read-back
  7. final classification "Not TB" → warning 1 shows and saving still works
  8. export → the ZIP passes the same check as `tool/verify_export.dart`
- The existing screen tests are updated for the new Registration step (typed twice) and the 12-step visit.

At the end: `flutter analyze`, `flutter test`, and a short numbered phone checklist. **No phone install and no commit until you say so.**

---

## 10. Open questions

**From the brief:**
1. **Hospital ID format per site.** Does one ID work at all three hubs, or is it an OP number at one, an IP number or UHID at another? The plan has one question with one label. If the label should differ per site, I would add per-site labels in the form file (`labelBySite`), with no code per site.
2. **Taking part twice.** Can a person take part again, e.g. months later? **My suggestion:** block any repeat hospital ID for now, as planned above. If repeat visits are wanted, add "Start a follow-up visit" on the existing record later (the database already allows several visits per participant).
3. **Part A6:** which option in §3.7? (a) code file + PC tool, (b) later with Drive, or not needed while each hub has one registering phone? The hospital-ID code is pseudonymised data, so the PI/IEC may need to agree first.
4. **Conflicts with APP_BRIEF.md and the current code.** None blocks the work; I will update the brief.
   - **§5 step 3** lists hospital no., Nikshay ID and phone. It changes to the hospital patient ID only.
   - **§5 step 3 / §9:** the study ID was made on reaching Registration. It will be made after the hospital ID is confirmed (§3.2), still on the Registration step.
   - **§8** lists sample date, result date, "pending", "other test", ZN/fluorescent smear, LJ/MGIT, rifampicin "indeterminate / not applicable", and smear grade "negative". These are retired (kept for old entries).
     - **Waiting** now means "no entry yet", not a saved "pending" entry.
     - LJ vs MGIT and ZN vs fluorescent are no longer recorded. Say if the hubs' reports should keep this.
   - **§8 "Lab results pending" until the final classification:** kept, now next to the new "Reports waiting" count. Home shows Reports waiting.
   - **§3.7 "hospital numbers never in the export":** still true. A6 option (a) would add a derived code; see Q3.
   - **Current code:**
     - Only the newest form file is loaded. §2's retired / addedIn / `not_asked` rules handle old versions instead of keeping old form files.
     - The X-ray reading used to be saved together with the final diagnosis. Separating them changes what "pending" means (§5.3).
     - Smear "Positive" keeps the old code `mtb_detected` so old and new smear entries line up. Strictly, a smear shows AFB, not MTB; the data dictionary will say "for a smear: AFB seen".

**Mine:**

5. **Follow-ups required?** You asked for rifampicin, smear grade and culture type to be optional. Each already has a "Not written" button. **I suggest making them required:** one tap, and the dataset never has an unexplained gap (`not_answered` vs `not_written`). The culture type has to be required anyway if the culture result is stored as one code (§5.2). OK?
6. **Culture as one code** (`positive_mtb` / `positive_ntm` / `positive_type_not_written`), so it lines up with old entries in one column. The alternative is two columns (`positive` + a type column), which needs no grouped-choice feature but no longer lines up. I suggest one code.
7. **Searching by hospital ID: whole ID only** (my suggestion, so partial typing never lists other patients' numbers), or also partial matches?
8. **Warnings:** is "positive" = CBNAAT/TrueNat MTB detected, smear positive, or culture TB (MTB)? Culture NTM is **not** counted as TB-positive.
9. **"Add a test that wasn't planned"** offers every test in the form (a test may be done at another hospital), not only the site's tests. OK?
10. **Part D:** please mark each row of §6 as you want it (keep / More / Stop), and confirm the two new questions and their wording.

**After your go-ahead I will build in this order, each with its tests:**
1. form engine + both form files
2. database 7
3. Part A
4. Part B
5. Part C
6. export, Dataset view, check tool and paperwork
7. the end-to-end test

Part D waits for your answers to Q10.
