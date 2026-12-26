# Stage 7: field-ready changes (hospital patient ID, test selection, simple lab-report entry)

We start field testing soon at three hubs: HUB (GEMC Perundurai), OTY (Ooty) and CHN (Chennai). The doctors at GEMC have told us how they work, and the app must now fit that. The goal is that any staff member, whatever their technical skill, can use it without mistakes.

## How to work
- Follow CLAUDE.md as usual: read `docs/PROGRESS.md` and `docs/APP_BRIEF.md` first.
- **Plan first.** Write `docs/STAGE7_PLAN.md` covering Parts A to E below. Include every file you will change, the database migration, the new form versions and the open questions at the end. Then stop and wait for my go-ahead. Do not change code before that.
- Stay inside this scope. Do not touch Google Drive upload or storage (Part F).
- All the "Never break these" rules in CLAUDE.md still apply.
- Existing data must survive the upgrade:
  - Add a migration from the current schema, with an upgrade test.
  - Visits and lab entries saved under older form versions must still open, display and export.
  - Never delete stored values. Questions we stop asking keep their old answers in the database.
   
## Part A: Hospital patient ID (replaces Nikshay ID and phone number)
The hospital will give us a patient ID for every participant.
1. **What to ask.** The Registration step asks only "Hospital patient ID (given by the doctor)". It is required.
   - Staff type it **twice**, and the two entries must match.
   - Trim spaces and store it in capitals. Allow letters, digits, `/` and `-`.
2. **What to remove.** Take the Nikshay ID and contact phone questions out of the visit form (new visit form version). Stop showing them anywhere: Review, Records, Amend. Old values stay in the database.
3. **Where it is stored.** Only in the protected identifiers table: never exported, and never written as a value in the audit log (same as today). Extend the existing "no identifiers in any export file" test to cover it.
4. **The same ID can exist at two hubs.**
   - A hospital ID belongs to a site, so uniqueness is **site code + hospital patient ID**.
   - Study IDs already include the site code, so those never clash.
5. **Duplicate check on this phone.** If the same site + hospital ID already exists (real and test data checked separately):
   - Do not register the person again.
   - Show: "This patient is already in the study as HUB-0007. Open that record?"
6. **Two phones at the same hub** can't see each other's data, so the same patient could be registered twice. **Propose** a way to catch this without the hospital ID ever leaving the phone in readable form, for example a keyed one-way code built from a secret that every phone of the site shares. **Ask me before building it.**
7. **Finding a patient when the report arrives.** Reports carry the hospital ID, not our study ID.
   - On the Lab results list, let staff search by hospital patient ID as well as study ID. This search runs on the phone only.
   - Before opening a record, show a confirmation card: "Hospital ID 12345 = Study ID HUB-0007. Is this the right patient?"
8. **Finish screen.** Show the hospital ID under the study ID (on the phone only), with the existing "write the study ID on the hospital paper" picture.

## Part B: New visit step "Which tests is this patient having?"
1. **The step.** Add it just before Review: picture cards where staff tick every test that applies.
   - Sputum CBNAAT (GeneXpert)
   - TrueNat
   - Sputum AFB smear
   - Sputum culture
   - Chest X-ray
   - "None of these yet"

   Bronchoscopy is **not** a separate test: it is a different way of taking the sample (see Part C).
2. **Each hub sees only its own tests.**
   - The admin chooses the tests done at the site in the setup wizard and in Settings → This phone.
   - Defaults: HUB = CBNAAT, AFB smear, culture, chest X-ray. OTY and CHN = all, until we hear from those hospitals.
   - The full list lives in the form JSON (EN + TA, icons), never hard-coded. The site setting only filters it.
3. **How to store it.** Add a `multi_choice` question type to the form engine, stored as a list of codes, with a show-if that supports "includes".
4. **Adding a test later.** Staff can add a test that wasn't planned from the participant's lab screen, without amending the visit. Log it in the audit log.

## Part C: Lab results copied from the written report
1. **Participant lab screen.**
   - One card per chosen test, with a clear status: **Waiting for report**, **Entered** or **Not done**.
   - Plus "Add a test that wasn't planned".
2. **Entering a result.** Staff tap big buttons that match the words on the report.
   - **CBNAAT / TrueNat:** Positive (MTB detected) · Negative (MTB not detected) · Invalid / error / no result.
     - If Positive, an optional question "Rifampicin resistance on the report": Detected · Not detected · Not written.
   - **AFB smear:** Positive · Negative.
     - If Positive, an optional grade: Scanty · 1+ · 2+ · 3+ · Not written.
   - **Culture:** Positive · Negative · Contaminated.
     - If Positive, an optional question "Type written on the report": TB (MTB) · NTM · Not written.
     - Do not collect the drug-sensitivity part of the report.
   - **Chest X-ray:** keep the existing radiologist's reading.
   - **Every test also has:**
     - Sample: Sputum (pre-selected) · Bronchoscopy wash (BAL)
     - Report date: today by default, calendar, no future dates
     - "Test not done / sample rejected", which closes the card
3. **Stored codes.** Keep the codes that already exist where the meaning is unchanged (`mtb_detected`, `mtb_not_detected`, `positive_mtb`, `positive_ntm`, `negative`, `contaminated`, smear grades). Change only the words shown, so old and new entries line up in exports. Make this a new lab form version.
4. **Read-back before saving.** Show a full-screen read-back:
   - test name and sample
   - the result in big coloured words
   - report date
   - study ID and hospital ID

   Two buttons: "Correct, save" and "Go back". Later changes need a reason, as today.
5. **Remove from this screen:** sample collection date, the separate result date (the report date replaces it), the "Other test" free-text field, and the sample types we don't use. Keep free-text notes, but optional and folded under "More".
6. **Final classification stays** (the doctor's final diagnosis). Add warnings that never block saving:
   - a test is Positive but the final diagnosis is Not TB
   - the final diagnosis is Confirmed TB but no test is Positive
   - some tests are still waiting for their report
7. **Counts.** Home and the lab list show "Reports waiting": participants with at least one test still waiting.

## Part D: Make the visit lighter (propose only, don't change yet)
Staff find the visit too forced.
- **Table of questions.** In the plan, list every visit question as one of: needed for model training / useful extra / not needed. Propose one of these for each:
  - keep it required
  - make it optional, folded under "More details (optional)"
  - stop asking it
- **Keep required at least:** study group, written consent, audio consent, age, sex, height, weight, temperature, heart rate, cough + days of cough, coughing up blood, fever, night sweats, weight loss, earlier TB treatment, on TB medicines now + days, diabetes, HIV status, the cough recording, X-ray available + source.
- **Two questions to add** (the training model needs them):
  - "Smoked in the last 7 days?" (Yes / No / Don't know)
  - "Where was the earlier TB?" (Lungs / Outside the lungs / Both / Don't know), only if treated for TB before

**Wait for my answers before changing any visit question** other than Part A.

## Part E: Mistake-proofing before the field test
1. **Tests for every part,** including:
   - the database upgrade from the current schema
   - same hospital ID at the same site blocked, at a different site allowed
   - Nikshay ID and phone no longer asked
   - no hospital ID anywhere in an export
   - the read-back screen
   - each result type stored with the right code
   - the warnings in C6
2. **One end-to-end screen test:** register with a hospital ID (typed twice) → choose tests → finish the visit → find the patient by hospital ID → enter each result from a "report" → final classification → export → the export passes `tool/verify_export.dart`.
3. **Update the paperwork:** the export's data dictionary, `tool/verify_export.dart`, the Dataset view columns, `APP_BRIEF.md` and `PROGRESS.md`.
4. **At the end:** run `flutter analyze` and `flutter test`. Give me a short numbered checklist to try on the phone, in plain words. Do not install on the phone or commit until I say so.

## Part F: Not in this stage
Cloud storage. The 15 GB Google Drive limit will be handled in a separate stage.

## Open questions to put in the plan
- Does one hospital ID format work at all three hubs, or should the label differ per site (OP number, IP number, UHID)?
- Can a person take part twice, for example a second visit months later? Or should a repeat hospital ID always be blocked?
- Your proposal for Part A6 (the same patient on two phones).
- Anything in Parts A to E that conflicts with APP_BRIEF.md or the current code.
