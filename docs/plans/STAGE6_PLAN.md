# Stage 6 plan: dataset view, cloud upload, natural cough

Started 2026-11-21. Adds to [APP_BRIEF.md](../APP_BRIEF.md) §10 and §15; where they differ, this plan is newer. Built in parts, each with the usual end-of-part routine (CLAUDE.md).

| Part | What | Status |
|---|---|---|
| 6a | **Dataset view** on the phone (Summary + Table) | Built 2026-11-21, waiting for the phone check |
| 6b | **Upload to Google Drive** (compare, send, check) | Built 2026-11-21 (§2.5), waiting for the phone check |
| 6c | Natural-cough mode | Not started |

---

## 1. Dataset view (6a)

Asked by Thiyagu on 2026-11-21: "a view of the dataset within the application itself, like a table". Before 6a the only view was Records (one card per person).

**Where:** Home → **Dataset** (below Records). Open to workers and the admin, because it shows no identifiers and changes nothing.

**What it shows:** exactly the rows of `manifest.csv` that an export made now would contain (the exporter builds them; no files are written). Finished visits only; unfinished ones are counted in a note. Study data and test data are kept apart with the same two chips as the Export screen.

- **Summary** tab:
  - four number tiles (participants, with a cough recording, with an X-ray, final classification done)
  - "What is complete" bars (cough recording, X-ray file, at least one lab test, final classification), with notes on recordings used with a warning and on participants who did not agree to storing audio
  - bars for study group (cohort), sex, age bands (0–17, 18–29, 30–44, 45–59, 60+) and the final classification (pending shown in grey)
  - visits finished per week (last 8 weeks, Monday to Sunday)
  - space used on this phone (recordings, X-rays, export files, total, average per participant), which helps plan cloud storage (§2.3)
  - excluded participants are left out of the numbers (a note says how many) but stay in the table, marked in red
- **Table** tab:
  - a spreadsheet: the Study ID column and the header row stay in place while scrolling
  - one group of columns at a time (Main, then one per visit step, Lab results, Visit details), because the phone is in portrait
  - answers in words in the chosen language
  - "—" = not asked (skipped because of an earlier answer), *Not answered* in grey italics, and Yes / No / Don't know with their own icons, so the four never look alike
  - tap a column name to sort (empty cells always last)
  - tap a row to open the participant's record
- Built with Flutter's own `two_dimensional_scrollables` table (flutter.dev).
- The form file got two new roles, `age` and `sex`, so the summary finds those questions without hard-coded keys. This adds labels only; no stored data changes.

## 2. Where the dataset is stored (6b)

### 2.1 Decision (Thiyagu, 2026-11-21)
A **new Google account created for the project**, used only for this, with its **Google Drive** (15 GB free). Only people the study team approves get access. The hospital has approved this for the data-collection phase (no AI, no predictions). *Keep that approval in writing (email or letter) in the study file.*

### 2.2 Why this is acceptable, and the safeguards
- The app uploads only what the export contains: **never names, phone numbers or hospital numbers**; audio only with consent; test data in its own folder.
- The app asks Google only for the `drive.file` permission: it can see and change **only the files it uploaded itself**, not the rest of the Drive or the Gmail.
- No password or key is stored in the app. The admin signs in to the project account once, on the project phone.
- Account safeguards (to do on the Google account):
  1. Turn on 2-step verification.
  2. Recovery phone and email belong to the project or PI, not to one person.
  3. Share the upload folder only with named people, as **Viewer**, never "Anyone with the link".
  4. Check "Manage access" on the folder now and then.
  5. Do not use the account for anything else.
- The USB export stays as a second copy.

### 2.3 Space
- One cough attempt is about 1.1 MB (10 s cough 0.88 MB + 3 s quiet-room sample 0.26 MB). Most participants need 1–3 attempts, so about 1–3.5 MB.
- An X-ray is about 3–6 MB as a phone photo, and 5–30 MB as a DICOM file.
- So one participant is roughly **5–30 MB**, and 15 GB (shared with that account's Gmail and Photos) holds roughly **500–3,000 participants**.
- The Summary tab shows the real average per participant on this phone.
- If space runs short, a paid Google One plan on the same account needs no change in the app.

### 2.4 Questions for Thiyagu before building 6b (answered 2026-11-21)
1. Upload the X-ray files too? They may show the patient's name (DICOM tags or the image). **Yes** (a switch on the Upload screen, on by default).
2. Upload over mobile data, or on Wi-Fi only? **Both Wi-Fi and mobile data.**
3. Roughly how many participants are planned in total? **Not needed yet** (development stage); space is looked at again if the data grows.

Also asked by Thiyagu: **never delete or wipe anything from the phone because of an upload**, and make sure data changed later (e.g. an X-ray added after the upload) can still reach Drive. Both are built in (§2.5).

### 2.5 How the upload works (built 2026-11-21)
- **One swappable uploader module** (APP_BRIEF §10, `lib/core/cloud/cloud_store.dart`).
  - Google Drive is the first destination.
  - A Kongu Google Workspace shared drive uses the same code.
  - A server or an Indian-region bucket can replace it later without changing the rest of the app.
- **Same structure as the export.** One folder per phone:
  - study data in `AI4TB/study/<phone>_<random>/`, test data in `AI4TB/TEST/TEST_<phone>_<random>/`; the name is made at the first upload and then kept, whatever hospital is set (until 2026-12-30 it was `<site>_<phone>`)
  - inside: the same `<category>/<StudyID>/…` folders (`confirmed_tb`, `presumptive_tb`, `other_respiratory`, `healthy_control`; until 2026-12-31 `participants/<StudyID>/…`), CSVs, `data_dictionary.csv`, `README.txt`, `checksums.sha256` and `export_info.json` as the export ZIP
  - a downloaded copy of the folder passes `tool/verify_export.dart`
  - each upload also adds a dated copy of `export_info.json` in `uploads/`
- **Only what is new or changed is sent.** Each upload builds the dataset exactly as an export would (without the ZIP), asks Drive for its list of files and their checksums, and compares the two:
  - files not on Drive are sent
  - CSV and JSON files that changed on the phone **replace** their copy on Drive (the same Drive file gets new content; Drive keeps earlier versions for a while)
  - files that are the same are skipped
  - recordings and X-rays never change, so each is sent once
  - order: recordings and X-rays first, then each participant's JSON, then the dataset-wide files, so the manifest on Drive never lists a file that isn't there yet
- **Data changed after an upload** (Thiyagu's question, 2026-11-21): the phone keeps everything, so a later change (an X-ray added to a finished visit, an amended answer, a lab result, an exclusion) is picked up at the next upload. For an X-ray added later, that means the X-ray file plus that participant's `visit.json`, `manifest.csv` and `checksums.sha256`. This fits the rest of the app: finished visits are amended in Records as before, and the upload just mirrors the current state.
- **No separate queue table** (changed from the first plan). Comparing with Drive each time is simpler and recovers from everything:
  - an upload stopped by no internet, a full Drive or Stop carries on next time with what is missing
  - a file deleted on Drive by mistake is sent again
  - a reinstalled app doesn't send everything again
  - a small `cloud_files` table remembers what was on Drive, only so the screen can show "waiting to upload" without internet
- **Checked.** For every file sent, the SHA-256 (or MD5) that Google reports for the stored copy must match the phone's. A mismatch is sent again, up to 3 tries with growing waits, and then listed. A recording or X-ray that no longer matches the checksum saved when it was recorded or copied is not sent; it is listed for checking.
- **Screen:** Home → Upload to Google Drive (admin only; also linked from Export):
  - the account (connect / disconnect)
  - Study / Test data
  - what is waiting, the last upload, the Drive folder
  - X-rays on/off
  - Upload now with progress and Stop
  - the result
  - Wi-Fi and mobile data both work.
- **A corrected study group moves the participant's folder** on Drive to the right category in one step, before anything is sent (2026-12-31). If the move fails, that participant's files are not sent, so nobody ends up in two categories; the next upload tries again.
- **Nothing is ever deleted**, from the phone or from Drive. Files that leave the dataset (an X-ray set aside later, test data deleted on the phone) stay on Drive; `visit.json` shows their status. Freeing phone space after a confirmed upload stays a separate admin action, for later (APP_BRIEF §10).
- Logged in the Activity log: account connected/disconnected, the X-ray setting, and each upload (folder, files sent, why it stopped early).
- For now an upload runs only while the app is open, when the admin taps Upload now. An automatic upload in the background can be added later if wanted.

### 2.6 Google setup (Thiyagu does this once, in a browser, signed in as the project account)
1. Open https://console.cloud.google.com and create a project named **AI4TB Collect**.
2. *APIs & Services → Library* → search **Google Drive API** → **Enable**.
3. *Google Auth Platform → Branding*: app name **AI4TB Collect**, support email = the project account.
4. *Audience*: user type **External**. Then press **Publish app** so it is "In production". Otherwise Google signs the phone out every 7 days. The `drive.file` permission does not need a Google review.
5. *Data access → Add or remove scopes*: add `https://www.googleapis.com/auth/drive.file` (shown as "See, edit, create and delete only the specific Google Drive files you use with this app").
6. *Clients → Create client → Android*:
   - package name `icmr.ai4tb.app`
   - SHA-1 `65:0B:83:BC:63:54:B6:6C:7D:83:06:17:0B:C1:DA:BD:6B:C5:51:8E` (the signing key of the development builds on this PC; the release key is added before the release build)
7. *Clients → Create client → Web application*, name "AI4TB Collect server ID". Send Claude only its **Client ID** (ends in `.apps.googleusercontent.com`). It is not a secret. The Android sign-in library needs it.
8. Do **not** create a service account or download any key file. None is needed.

**Done 2026-11-21.** Step 4: "Publish app" was refused, because production needs a home page URL and a privacy policy URL, and the project has neither yet. Decision (2026-11-21): stay in **Testing** for development, with the project account added under *Audience → Test users*. Google may ask for sign-in again about every 7 days; the app shows "sign in again" and the next upload carries on. Before real participants: make a home page and privacy policy (e.g. Google Sites with the project account; Claude drafts the wording, the ethics committee checks it), put both links in Branding, then Publish. Web client ID (not a secret): `107388886632-lukl8cs9nb2sjj5j14cgnkpvms3j3qtm.apps.googleusercontent.com`. The Android client has package `icmr.ai4tb.app` and the debug SHA-1 above. Still to do before the release build: add the release key's SHA-1 as a second Android client.

### 2.7 Alternatives considered
| Option | For | Against |
|---|---|---|
| **Project Gmail + Drive** (chosen) | Free, ready now, private sharing, approved by the hospital | Consumer account; Google does not promise the files stay in India; 15 GB; depends on one account's password |
| Kongu Google Workspace shared drive | Same app code; the college owns the data, not one person; more space; IT manages access | Needs college IT |
| Institutional server (APP_BRIEF's first choice) | Full control, data stays on site | Someone must run and secure a server and an upload API |
| Indian-region cloud bucket (e.g. Google Cloud or AWS, Mumbai) | Data stays in India; cheap per GB; scales | Needs a billing account and a small server for sign-in; more setup |

Move to the Workspace or institutional option before the full study if the IEC asks where the data physically lives.

## 3. Natural-cough mode (6c)
Not planned in detail yet (APP_BRIEF §6, "Natural cough mode"). It will be planned after 6b.
