# AI4TB Collect

Flutter Android app for collecting a TB research dataset (cough audio, symptoms, vitals, chest X-ray, lab results) for the ICMR AI4TB-Mobile project. Data collection only: no AI, no predictions, no diagnosis.

## Read first
- At the start of every session, read `docs/PROGRESS.md` (current status, known issues, decisions, next step). Update it at the end of every stage and before every git commit.
- Finished stages in full: `docs/HISTORY.md` (look things up only when needed). Stage plans: `docs/plans/`. When a stage is finished and checked, move its details from PROGRESS.md to HISTORY.md.
- Full requirements: `docs/APP_BRIEF.md`. Read it before starting any work, and follow it. If something in it is unclear or impossible, ask instead of guessing.

## Working with the user
- The user (Thiyagu) knows basic programming but is new to mobile development. Explain things in plain language, with no jargon.
- Build one stage at a time (APP_BRIEF section 15). At the end of each stage: run `flutter analyze` and `flutter test`, install on the phone with `flutter run`, then give the user a short numbered checklist to test on the phone. Wait for the user's go-ahead before starting the next stage.
- Keep code clean and consistent. Skip code comments unless something is genuinely non-obvious.
- Commit to git at the end of each stage with a clear message.

## Never break these
- Cough audio: uncompressed PCM WAV, 44,100 Hz, 16-bit, mono. No noise suppression, echo cancellation or auto gain. Android audio source UNPROCESSED with VOICE_RECOGNITION fallback. Verify by reading the saved file's header.
- Never delete or overwrite raw recordings or X-ray files. Rejected attempts are kept and flagged. The only exceptions: test data, and a whole participant deleted on purpose from Settings → Delete a participant (reason given, study ID typed twice, one log line kept). Its study ID and dataset ID are given out again, unless it was already exported or uploaded. Existing IDs are never renumbered.
- X-ray files are copied byte for byte (no resize or recompress), with a SHA-256 checksum.
- Identifiers (name, phone, hospital no.) live only in the protected identifiers table and never appear in exports.
- Test-mode data is kept separate and excluded from normal exports.
- Questions come from the versioned form JSON (`assets/forms/`), never hard-coded. Every saved answer stores the form version.
- All user-facing text comes from the EN/TA translation files.
- "No", "Don't know" and "Not answered" are distinct stored values.

## Environment
- Windows 11, Flutter stable 3.50, Dart 3.14, Android SDK at `C:\Users\Admin\AppData\Local\Android\Sdk`.
- Test phone: Android 16 (API 36), connected by USB. Target `minSdk 24`. Android only for now.
