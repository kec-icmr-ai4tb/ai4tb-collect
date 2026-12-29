# Stage 8 plan: scan a lab report

**Status: 8a (the hidden test screen) built 2026-12-28; 8b (on the test cards) built 2026-12-29, before the test on real reports (Thiyagu's choice). 8c not started. What was built: sections 8 and 9.**

Adds to [APP_BRIEF.md](../APP_BRIEF.md) §8. The "Never break these" rules in CLAUDE.md still apply.

## 1. Goal

The worker opens a test card (for example AFB smear), taps **Scan report** and photographs the paper report. The app fills in the result, and the worker checks it against the paper and saves.

Scanning is a faster way to type, not a new source of truth:
- The scan only fills in the entry screen. Nothing is saved until the worker taps **Correct, save** on the read-back screen that exists today.
- Entering a result by hand stays exactly as it is.
- The app copies what the report says. It does not interpret it or suggest a diagnosis.

## 2. How it works

| Step | What happens | Technique |
|---|---|---|
| 1. Scan | The worker photographs the page; the app straightens and crops it | Camera screen inside the app |
| 2. Read | The picture becomes text | Text recognition (OCR); for handwriting, handwriting recognition |
| 3. Understand | The text becomes answers: which test, positive or negative, grade, date | **NLP** (the PI's instruction) |
| 4. Fill in | The answers are put in the matching fields and marked "From scan – check" | Existing form engine |
| 5. Check | The worker compares with the paper, corrects, saves | Existing read-back screen |

NLP is step 3. It can only work with what step 2 managed to read, so **handwriting (step 2) is the main risk of this stage**, not the NLP.

## 3. What is filled in

These fields already exist in lab form `1.2.0-draft`:

| Test | Result | Also filled in |
|---|---|---|
| AFB smear | Positive / Negative | Grade: scanty, 1+, 2+, 3+ |
| CBNAAT, TrueNat | Positive / Negative / Invalid-error | Rifampicin resistance: detected / not detected |
| Culture | TB (MTB) / NTM / type not written / negative / contaminated | – |
| All four | – | Sample (sputum or BAL), date on the report |

Not filled in by a scan: the final diagnosis (always the study doctor's), and the radiologist's X-ray reading (free sentences; can be looked at later).

Some reports contain details the form has no field for today:
- CBNAAT "MTB detected – **trace**" and the levels very low / low / medium / high
- Rifampicin "**indeterminate**" (retired in 1.2.0)
- The exact count behind "scanty" (for example "Scanty 4")

The scanner will not force these into another answer. Question 5 asks whether to add them.

## 4. Rules for the "understand" step

- **Unclear stays empty.** A field the app is not sure of is left blank and marked "Not read – please fill in". It is never guessed, and never set to Negative because nothing was found.
- **"Not" is handled first.** "MTB not detected" contains the word "detected". Mistaking one for the other is the worst error this feature can make, so it gets its own tests.
- **Each finding belongs to its own subject.** In "MTB detected, Rif resistance not detected", the second part must not change the first.
- **Many spellings, one meaning:** "No AFB seen", "Neg", "-ve", "Nil" → Negative; "++", "2+" → 2+. Small reading mistakes are tolerated in words, but not in grades: a doubtful grade stays empty.
- **Two conflicting readings** → left empty.
- **Dates** are read day first (05/12/2026 = 5 December). If only a sample date is found, or several dates and it is unclear which is the report date, the date stays empty. A scan does not use the "today" default.
- **Wrong test:** scanning a TrueNat report from the CBNAAT card shows a warning and fills in nothing.
- **Wrong patient:** if a hospital ID can be read, it is compared on the phone with this participant's. A mismatch shows a clear warning. The ID that was read is not saved or logged.

The word lists live in a versioned file (`assets/forms/lab_report_terms_v1.json`), so a hospital's own wording can be added without changing the code. This is rule-based NLP: it works offline, always gives the same answer and can be explained in a paper. A trained language model can be added later if the rules turn out not to be enough.

## 5. Reading the text: fully on the phone

**Decided (Thiyagu, 2026-12-26): the app is standalone.** Google Drive upload is the only thing that may use the internet. Scanning therefore uses no online service, downloads nothing after the app is installed, and sends nothing to anyone.

| Option | Fits the rule? |
|---|---|
| **PaddleOCR**, an open-source reader packed inside the app | **Yes. Chosen for the 8a test** |
| Our own model, trained on our reports and packed inside the app | Yes. The fallback if handwriting fails; needs hundreds of labelled reports |
| Tesseract, an older open-source reader | Yes, but generally reported as weak on handwriting |
| Google ML Kit | **No.** It reads on the phone, but sends usage data to Google ([terms](https://developers.google.com/ml-kit/terms)), and its scanner screen has to be downloaded |
| Online AI services | **No** |

About PaddleOCR (looked up 2026-12-26):
- The makers say its version 5 model handles English and handwriting ([model page](https://huggingface.co/PaddlePaddle/PP-OCRv5_mobile_rec_onnx)). That is their claim, not proof for our lab reports. 8a measures it.
- A Flutter package that includes the models exists ([paddle_ocr_native](https://pub.dev/packages/paddle_ocr_native)). It makes the app about 68 MB bigger (the 29 MB first written here was wrong). It is very new (0.1.1). If it is not good enough, we run the same models through a general package such as [flutter_onnxruntime](https://pub.dev/documentation/flutter_onnxruntime/latest/).
- Checked: Apache 2.0 licence; no network code; needs Android 8 and a 64-bit phone, so on older phones the app still works but scanning is switched off. The speed on the phone is not measured yet.

Without Google's scanner screen, the app has its own camera screen: a frame to line the page up with, then corners the worker can drag to crop. The photo stays inside the app and never reaches the phone's gallery.

Proof for 8a: scanning works in flight mode straight after installing, and the finished app contains no new internet-using parts.

## 6. Build order

**8a. Test first (go / no-go).** A hidden screen next to the developer check: scan a report, see the text that was read and what the app understood. Nothing is saved to any participant. Try it on 20–30 real reports and count, for each field: correct / left empty / wrong.

Proposed pass mark, separately for printed and handwritten reports:
- no wrong Positive or Negative
- at least 7 of 10 results filled in correctly

If handwriting fails, printed reports can still go ahead, handwritten ones are typed as today, and the PI decides with real numbers in hand whether to train our own model.

**8b. In the app.** "Scan report" on the four test cards, the filled-in fields with their marks, the warnings from section 4, English and Tamil text, a "How to use this app" topic.

**8c. Traceability.** Each lab result stores whether it was typed or scanned, what the scan suggested, what was saved, and the version of the reader and word list. This goes into the export, so the scanner's accuracy can be reported in a paper. The full text of the report is never stored, because it contains the name. Needs a database upgrade (schema 9).

## 7. Decisions needed

| # | Question | Who | Suggestion |
|---|---|---|---|
| 1 | Reading method | **Decided** (Thiyagu, 2026-12-26) | Fully on the phone, nothing online (section 5) |
| 2 | Does rule-based NLP meet the PI's instruction, or is a trained model expected (for example for a publication)? | **Decided for now** (Thiyagu, 2026-12-28); PI to confirm | Rules only, no trained model: there are no real reports to train on |
| 3 | Keep the photo of the report? It shows the patient's name. | PI / IEC | Do not keep it; delete it after reading |
| 4 | The brief says the app runs no AI models. Is text reading allowed as an exception? | PI | Yes: it copies a report, it does not diagnose |
| 5 | Add fields for trace / very low–high, rifampicin indeterminate and the scanty count? | PI / clinician | Yes: they cannot be recovered later |
| 6 | Sample reports (none available on 2026-12-28; printed mock-ups are tried first, which cannot prove real handwriting works): 20–30, from all three hospitals, all four tests, printed and handwritten | Thiyagu | Cover the name, hospital number and phone number on the paper **before** photographing. Keep them outside the project folder, which goes to GitHub |

## 8. Build notes for 8a (2026-12-28)

**Where:** Settings → tap the version line 7 times → Developer tools → **Report scan test**. Nothing is saved to any participant.

**Flow:** choose the test and Printed / Handwritten → Take photo or Choose file → drag the four corners → the app straightens and reads the page → **"Does this match?"**: the photo stays on top, the answers are below it and can be changed there (Thiyagu, 2026-12-26) → It matches. The screen then counts right / left empty / wrong per field, printed and handwritten separately.

To count fairly, a badly read report must also be corrected and confirmed with "It matches". Cancel leaves it out of the count.

| Part | Where |
|---|---|
| Word lists (versioned) | `assets/forms/lab_report_terms_v1.json` |
| The NLP: text to answers | `lib/core/scan/` |
| Camera, corners, reader, check screen, count | `lib/features/scan/` |
| Reads a folder of report pictures on an emulator | `tool/scan/read_reports.dart` |

**Stricter than section 4:** if a "not" or "no" may have been misread, the result stays empty. Tests change every single letter of "MTB not detected" and "No AFB seen": none of them ever becomes Positive.

**Privacy:** report photos sit in one temporary folder inside the app and are deleted after each scan, also when it is cancelled or fails, and again when the screen opens. The camera is the app's own, so nothing reaches the gallery. The count file holds right / empty / wrong only, never the text that was read.

**Checked on an emulator in flight mode:** 36 practice pages made on the PC (7 fonts, some that look like handwriting, some tilted) were all read correctly. These are tidy computer fonts. **They say nothing about real handwriting**; only the sample reports can show that.

**Not checked yet:** anything on the real phone (speed, camera sharpness, light), and any real report.

**Not in 8a:** the hospital-ID comparison from section 4 (there is no participant to compare with). It belongs to 8b.

## 9. Build notes for 8b (2026-12-29)

| Part | Where |
|---|---|
| One scan from photo to confirmed answers, used by the cards and by the test screen | `lib/features/scan/scan_report.dart` |
| Is it this participant's report? | `lib/core/scan/patient_id_check.dart` |
| Filling in the entry, the marks, then the read-back | `lib/features/labs/lab_entry_screen.dart` |

- "Different" is only said for an ID that stands after a label such as UHID or OP No and was read surely. A report that shows another kind of number (IP No instead of OP No) can therefore warn although it is the right person.
- The scan is explained in "How to use this app" → After the visit, in one sentence; it has no topic of its own.
- The hidden test screen stays, for counting how well real reports are read.
