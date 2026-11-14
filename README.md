# AI4TB Collect

Android data-collection app for the ICMR AI4TB-Mobile project. Requirements: [docs/APP_BRIEF.md](docs/APP_BRIEF.md).

## Run

```
flutter pub get
flutter run            # phone connected by USB
flutter analyze
flutter test
```

## Checking cough recordings on the PC

```
dart run tool/pull_recordings.dart        # copy recordings from the phone, then check them
dart run tool/check_wav.dart <file.wav>   # check any WAV file
```

A recording passes only if it is PCM, 44,100 Hz, 16-bit, mono.

## Layout

- `android/app/src/main/kotlin/icmr/ai4tb/app/CoughRecorder.kt`: raw microphone recorder (AudioRecord, UNPROCESSED source with VOICE_RECOGNITION fallback, effects off)
- `lib/core/`: audio, storage, i18n (EN/TA `.arb` files), theme
- `lib/features/`: one folder per feature
- `tool/`: PC-side helper scripts

## Build note

`android/gradle.properties` makes Gradle use IPv4 (`-Djava.net.preferIPv4Stack=true`). Without this, downloads time out on the development PC's network.
