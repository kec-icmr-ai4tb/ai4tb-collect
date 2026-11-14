# Progress

Updated at the end of every stage and before every git commit. Requirements: [APP_BRIEF.md](APP_BRIEF.md).

Last updated: 2026-11-14 (end of Stage 1)

## Status

| Stage | What | Status |
|---|---|---|
| 1 | Project setup + cough recorder prototype | **Done**, tested on the phone 2026-11-14 |
| 2 | Database, form engine, EN/TA switch, visit steps 1–7, auto-save, resume | Not started (waiting for go-ahead) |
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

## In progress
Nothing.

## Known issues
- **Recording levels are low** with the raw microphone (cough peaks around −30 to −38 dBFS; room ambient around −57 dBFS). This is expected with no gain applied, but Stage 3's "too quiet" threshold must be set from real cough recordings, not guessed.
- **Tamil text is an unreviewed draft.** It needs a native Tamil-speaking clinician or staff member (APP_BRIEF §12).
- The language choice is not saved yet; the app always opens in English (Stage 2).
- Recordings use the placeholder study ID `PROTO` until registration exists (Stage 2).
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

## Dev environment notes
- Gradle needs IPv4 on this PC: `-Djava.net.preferIPv4Stack=true` is set in `android/gradle.properties`. Without it, downloads time out.
- Android NDK 28.2.13676358 was installed by hand into `Sdk/ndk/` from the official r28c zip, because the new Android CLI (`android sdk install`) stalled.
- Java for command-line Gradle: `C:\Program Files\Android\Android Studio\jbr`.

## Next step
Stage 2, after Thiyagu's go-ahead: local database (drift), form engine reading `assets/forms/visit_form_v1.json`, saved EN/TA switch, visit steps 1–7 with auto-save and resume.
