<p align="center">
  <img src="docs/readme/banner.png" width="100%" alt="AI4TB Collect: coughs, symptoms, X-rays and lab results for TB research, all on one phone">
</p>

<p align="center">
  <a href="https://github.com/kec-icmr-ai4tb/ai4tb-collect/releases/latest/download/AI4TB-Collect.apk"><img src="docs/readme/download.png" width="340" alt="Download for Android. Works on Android 7.0 or newer."></a>
</p>

<p align="center">
  <a href="https://github.com/kec-icmr-ai4tb/ai4tb-collect/releases">See all versions</a>
</p>

**AI4TB Collect** is an Android app that helps health workers collect information for tuberculosis (TB) research: cough recordings, symptoms, chest X-rays and lab results. It only collects information. It does not test for TB or give a diagnosis.

## Install

Open this page on your Android phone, then:

1. Tap **Download for Android** above. The download starts by itself.
2. Open the downloaded file. The first time, Android asks you to allow it. This is normal for apps from outside the Play Store.
3. Tap **Install**, then **Open**. The app helps you set it up; everything you enter at first is only practice.

To update later, download again and install over the old app. Do not uninstall it first, because that erases everything stored in it.

## How it works

<table>
  <tr>
    <td width="33%" align="center"><img src="docs/readme/home.png" alt="Home page with the Start new participant button"></td>
    <td width="33%" align="center"><img src="docs/readme/recording.png" alt="Recording page with a countdown and sound bars"></td>
    <td width="33%" align="center"><img src="docs/readme/finish.png" alt="Finish page with the study ID"></td>
  </tr>
  <tr>
    <td valign="top"><b>1. Start</b><br>Tap <b>Start new participant</b>. Record the person's consent and answer short questions about their health.</td>
    <td valign="top"><b>2. Record the cough</b><br>Stay silent for 3 seconds, then ask for 5 strong coughs. The app says if the recording is good.</td>
    <td valign="top"><b>3. Finish</b><br>Add the chest X-ray and choose the lab tests. Check the answers, finish, and note the study ID.</td>
  </tr>
</table>

## Recording the cough

The app shows how to do it with moving pictures of a man or a woman, to match the participant.

<p align="center">
  <img src="docs/readme/man.png" width="48%" alt="A man coughs towards a phone held in front of him">
  <img src="docs/readme/woman.png" width="48%" alt="A woman coughs towards a phone held in front of her">
</p>

Use a quiet room, sit upright with the mask off, and hold the phone one hand-span (15–20 cm) from the mouth.

<sub>The participant shown on this page is invented.</sub>

<details>
<summary>For developers</summary>

```
flutter pub get
flutter run            # phone connected by USB
flutter analyze
flutter test

dart run tool/pull_recordings.dart                   # copy recordings from the phone and check them
dart run tool/check_wav.dart <file.wav>              # check any WAV file (must be PCM, 44,100 Hz, 16-bit, mono)
dart run tool/verify_export.dart <export.zip>        # check an export file
flutter test tool/readme/make_readme_pictures.dart   # make the pictures on this page again
```

Requirements: [docs/APP_BRIEF.md](docs/APP_BRIEF.md). Status and decisions: [docs/PROGRESS.md](docs/PROGRESS.md).

| Folder | What is in it |
|---|---|
| `lib/core/` | The parts every screen shares: database, questions, sound, export, upload, scanning, texts |
| `lib/features/` | The screens, one folder each |
| `assets/` | Question files, pictures and fonts that go into the app |
| `android/` | The Android side: the cough recorder and app settings |
| `test/` | Automatic tests, in the same folders as `lib/` |
| `tool/` | Helper programs for the PC; not part of the app |
| `docs/` | Requirements, status and history; stage plans in `docs/plans/` |

`android/gradle.properties` makes Gradle use IPv4. Without this, downloads time out on the development PC's network.

</details>
