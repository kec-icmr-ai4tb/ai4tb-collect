# Stage 5 plan: people, security and the new look

Agreed with Thiyagu on 2026-11-18. Build it in the order of section 6, one part at a time, with the usual end-of-part routine (CLAUDE.md). This plan adds to [APP_BRIEF.md](../APP_BRIEF.md); where they differ, this plan is newer.

Visual reference: the clickable preview at https://claude.ai/artifact/TuH8ydFXGtiUH78tGNVDF6. Its source is in `design/preview/` (removed 2026-12-28, still in the git history): one `.dc.html` file per screen, HTML with inline SVG and CSS animations. Thiyagu liked the preview, with one exception: **the people in the pictures looked unfinished** (section 4.4).

---

## 1. Decisions (Thiyagu, 2026-11-18)

| # | Question | Decision |
|---|---|---|
| 1 | How many roles? | **Two: Worker and Admin.** Thiyagu is currently the only project staff, so the roles stay light. Setup creates him as the admin, and the admin can do everything, including data collection. Worker accounts only matter when someone else joins (e.g. staff at the Ooty or Chennai site). |
| 2 | Can workers see names, phone and hospital numbers? | **Yes, always**, so they can find the right person later. Screenshots stay blocked app-wide. |
| 3 | Can workers amend finished visits? | **Yes**, with a reason, logged as now. |
| 4 | The admin's "entire dataset" | **All data stays on one device for now.** The admin sees everything stored on that phone. Combining several phones or sites comes later (Stage 6 or the PC tools). |
| 5 | Forgotten admin PIN | **A one-time recovery code** shown at setup, which Thiyagu writes down in the study file. |
| 6 | Password on the export ZIP | **Not now.** Keep the ZIP as it is and ask the PI/IEC (added to APP_BRIEF §16). |
| 7 | Visual preview before building | Done. Approved, apart from the people illustrations. |

Small choices made by default. Thiyagu can change any of them:
- The admin PIN has 6 digits; worker PINs have 4 (APP_BRIEF §4).
- After setup, **test mode starts ON**. Only the admin can turn it off, and turning it off asks for a confirmation ("From now on, entries are real participant data"). This is because both forms are still drafts.
- Cough audio and X-ray files stay in app-private storage without extra encryption. Android already keeps them out of reach of other apps, and the byte-for-byte rule stays simple. Revisit this with the PI if needed.

## 2. Roles and permissions

| Action | Worker | Admin |
|---|:-:|:-:|
| Start or continue a visit, record coughs, add an X-ray | ✓ | ✓ |
| Enter lab results, X-ray reading, final classification | ✓ | ✓ |
| Records list and record details | ✓ | ✓ |
| See identifiers (name, phone, hospital no.) | ✓ | ✓ |
| Amend a finished visit, lab test or classification (with reason) | ✓ | ✓ |
| Set aside a lab test | ✓ | ✓ |
| Exclude or re-include a participant | ✗ | ✓ |
| Export dataset, save or share the ZIP | ✗ | ✓ |
| Test mode on/off, delete all test data | ✗ | ✓ |
| Add or deactivate workers, reset a worker's PIN | ✗ | ✓ |
| Site, device registration, study-ID range | ✗ | ✓ |
| Full audit log (all participants, logins, settings) | ✗ | ✓ |
| Developer check screen and hidden cough test | ✗ | ✓ |

Hide what a worker can't use; don't show it disabled. The Home "Admin only" section, the Exclude button and the Export entry are simply absent for a worker. Every repository method that changes protected data must also check the role, so a bug in the screens can't bypass the permissions.

## 3. Security

Four layers: the door lock (PIN login and auto-lock), who holds which keys (roles), the safe (an encrypted database), and the visitor log (the audit log).

### 3.1 Workers and PINs
- New `workers` table:
  - id (`W-<short uuid>` or initials plus a number, shown on records)
  - display name
  - role (`worker` | `admin`)
  - PIN hash, salt, hashing parameters
  - active flag
  - created at/by
  - failed-attempt count and locked-until time

  Workers are **never deleted**, only deactivated, because their ID is on records.
- Display names are staff names, not participant identifiers. They may appear in export_info.json and records (as now with `exported_by` / `operator_id`). Use the worker ID, not the name, in exported data.
- PINs are never stored as typed. Use PBKDF2-HMAC-SHA256 with a random salt per worker and about 100k+ iterations, run in a background isolate so the screen doesn't freeze. The recovery code is hashed the same way.
- Lockout: after 5 wrong PINs, wait 30 s, then double the wait each time up to 15 min. The wait survives restarting the app (stored in the DB). Wrong PINs and lockouts go into the audit log.
- Recovery code: 12 characters in groups of 4, shown once at setup and again after each use. Using it lets you set a new admin PIN (logged), then a new code is shown.

### 3.2 Login and session
- The app opens on Login. If it is a fresh install, or the `workers` table is empty, it opens the setup wizard instead (section 5.1).
- `AppContext.operatorId` comes from the logged-in worker and replaces `placeholderOperatorId = 'DEV'`. Existing rows keep `DEV`.
- **Auto-lock:**
  - The app locks after 5 minutes with no touches, and on return after ≥ 1 minute in the background.
  - Never lock **during a recording**.
  - Never lock while the **system file picker or camera** is open for the X-ray. Those send the app to the background, so pause the timer around them.
  - After unlocking, the screen underneath is exactly where it was, and the visit stays saved.
  - Someone else can unlock with their own PIN ("Switch person"). From then on, everything is stamped with the new person.
- `answers` has no "who saved it" column today; visits only store `operatorId`, the person who started the visit. Add `saved_by` to answers (schema v5) so a mid-visit hand-over can be traced.
- The lock screen and Home have a "Lock / switch person" action.

### 3.3 Database encryption
- Encrypt the drift database with SQLCipher. Keep the key in the Android Keystore through `flutter_secure_storage`: a random 256-bit key created on first run, never shown, never exported.
- **Check the drift documentation for the current way to use SQLCipher** before adding packages. It has changed between `sqlcipher_flutter_libs` and newer `sqlite3` build-hook setups.
- Moving existing data:
  1. On the first start of the Stage 5 app, if a plain database exists, copy it into a new encrypted file (`sqlcipher_export` or attach-and-copy).
  2. Check the row counts.
  3. Only then remove the plain file.

  **Before installing**, back up the phone's database to the PC as in earlier stages.
- `tool/pull_recordings.dart` / `pull_exports.dart` only copy files and ZIPs, not the database. Check that they still work.
- Tests run on an in-memory database without encryption, so the encryption setup must be swappable.

### 3.4 Other protections
- **Block screenshots and the recent-apps preview** app-wide with `FLAG_SECURE` on the Android window, set in `MainActivity.kt`. Since 2026-12-24 this applies to release builds only; debug builds allow screenshots.
- Release builds only: no debug logging of answers or identifiers.

### 3.5 Audit log additions
New actions:
- `login`, `login_failed`, `locked_out`, `auto_locked`, `switched_person`
- `worker_added`, `worker_deactivated`, `pin_reset`, `pin_changed`, `recovery_code_used`
- `setting_changed` (old → new), `test_mode_on`, `test_mode_off`, `test_data_deleted`, `device_registered`

`export_created` already exists as an exports row; also log it.

Admin screen: **Activity log**, every entry with filters (people / settings / participants), using the existing `HistoryTile` style.

## 4. Design upgrade

### 4.1 Ground rules (never break these)
- **Recording is untouched.** Animations only draw the screen; audio is captured by the native `AudioRecord` channel. **No vibration and no sounds while recording or during the quiet-room sample.** Check that the countdown and wave animations don't cause dropped audio frames on a cheap phone.
- **Speed.** Most animations last 150–400 ms and never block a tap. Looping animations are only decoration (breathing record button, guide pictures).
- **Remove animations.** When Android's "Remove animations" setting is on (`MediaQuery.disableAnimations`), every animation jumps to its end state. Widget tests run with animations off; see 4.6.
- **The APP_BRIEF §11 rules still hold:**
  - Touch targets 56 dp or more, body text 18 sp or more.
  - Layouts still work at the largest phone font size.
  - Colour is never the only signal.
  - High contrast outdoors, light theme.
  - Portrait, one-handed.
- **No words inside pictures.** All text comes from the EN/TA ARB files, so pictures work in both languages. Labels like "15–20 cm" are text under or beside the picture.
- **Everything works offline.** Fonts, icons, pictures and animations are bundled in the app. No Google Fonts downloads at runtime.

### 4.2 Look (taken from the preview)
- Colours (put them in `AppColors`):

  | Token | Value |
  |---|---|
  | primary | `#0B4F8A` |
  | primaryDark | `#083B68` |
  | primarySoft | `#E3EEF8` / `#EAF2FA` |
  | ground (screen background) | `#F4F7FB` |
  | surface | `#FFFFFF` |
  | ink | `#0F1B2A` |
  | inkSoft | `#4A5868` |
  | line | `#E1E8F0` |
  | lineStrong | `#C9D6E3` |
  | good | `#1B6E34` on `#E5F3E8` |
  | warning | `#8A5300` on `#FFF2DC` |
  | bad | `#B3261E` on `#FCE8E6` |
  | labs accent | `#6B2F86` on `#F1E8F6` |
  | test banner | `#C62828` |

- Shapes:
  - Cards: radius 18–20 with a 1 px `line` border, no heavy shadows.
  - Buttons: radius 18, 60 dp tall.
  - Chips: radius 16–22.
  - The main "Start new participant" card is the only element with a soft coloured shadow.
- Fonts: **Noto Sans** (400/600/700/800) and **Noto Sans Tamil** (400/600/700), bundled under `assets/fonts/`. Both use the Open Font License; keep the licence files next to them. Headings are weight 800, body 18–20 sp.
- Icons: one rounded line style everywhere. Use the `material_symbols_icons` package (rounded) if it is maintained and works with `material_ui`; otherwise use the built-in rounded Material icons. Check pub.dev first.

### 4.3 Standard movements (put them in one helper, e.g. `lib/core/ui/motion.dart`)

| Name | Use | Feel |
|---|---|---|
| rise | Cards and list items appearing, staggered by 50 ms | fade + move up 16 px, 400 ms |
| pop | A chosen answer or a ticked box | scale 1 → 1.06 → 1, 300 ms |
| open | A follow-up (show-if) question appearing or disappearing | size + fade, 350 ms |
| shake | Wrong PIN; tapping a disabled Next | small left-right shake, 450 ms |
| glow | Missing question after tapping a disabled Next | amber ring that fades, 1.4 s; also scroll to it |
| draw tick | Success (login, saved, accepted) | the tick is drawn, 450 ms |
| count up | Home numbers | 0 → value, 800 ms ease-out |
| page | Moving between visit steps | slide in the direction of travel |
| breathe | Record button while waiting | soft expanding ring, 2.4 s loop |

Use the `flutter_animate` package for these if it is maintained and works with Flutter 3.50 / `material_ui`; otherwise use Flutter's own animation widgets. Check pub.dev first.

### 4.4 Illustrations (people)

**Feedback from Thiyagu:** the people in the preview looked unfinished. They must look clear and complete, at least as good as `design/reference/seated_person_style_reference.png` (removed 2026-12-28, still in the git history). That image is a style reference only and must not be shipped (its licence is unknown).

Requirements for every person picture:
- **A clean, finished flat-vector style.** Full body where the pose needs it, correct proportions, and two-tone shading on skin, clothes and hair.
- **Real features:** eye, eyebrow, nose, mouth and ear; hands with fingers suggested; shoes.
- **An Indian look:** a range of brown skin tones, dark hair, and everyday clothing:
  - Participants: shirt and trousers, kurta, or saree/salwar.
  - Health worker: white coat or nurse's uniform with an ID badge.
  - Include men and women, younger and older.
- **One consistent style across the whole app:** same line weight (or no outlines), palette and level of detail.
- **Built in layers** for anything that moves (phone, hand, mask, cough lines, crossed-out icons), so the app can animate those parts.

How to get them:
1. First look for free illustrations whose licence clearly allows use in this app (public domain / CC0, or a licence allowing app use without paid licensing) that match the requirements.
   - Record every source and licence in `docs/ILLUSTRATION_SOURCES.md`.
   - Avoid stock sites that need paid licences or attribution inside the app, unless Thiyagu and the PI approve.
   - Ready-made packs rarely have the exact poses needed (phone held one hand-span from the mouth, coughing toward the phone, X-ray film photo).
2. Otherwise, **draw them as custom SVG files** in the reference style, under `assets/illustrations/` (for example `people/participant_seated.svg`, `cough/phone_distance_*.svg`).
3. Show every illustration in the hidden **Style gallery** screen (part 5a) and get Thiyagu's approval on the phone **before** putting them in the real screens. Iterate there; this is the part he cares about most.

Needed pictures:
- **Cough guide:** sitting upright and taking the mask off; the phone one hand-span from the mouth with the microphone end toward the mouth; a quiet room (fan, talking, TV crossed out); coughing strongly 5 times.
- **Quality results:** phone further away (too loud); phone closer (too quiet); noise (fan, talking).
- **Silence sample:** "please stay quiet".
- **X-ray:** picking a file, and photographing the film flat with no glare and the whole film in the frame.
- **Finish:** writing the study ID on the paper form.
- **Home:** the start-participant scene (worker with participant).
- **Empty states:** no unfinished visits, no records, no lab results pending, nothing to export.
- **Permission:** microphone, camera.
- **Setup:** welcome.
- **Small step pictures for the visit headers:** consent, participant, symptoms, vitals, cough, X-ray, review.

Use `flutter_svg` for SVG files (check that it works with `material_ui`). Pictures that move are layered: either several SVGs stacked, or one SVG for the still parts plus Flutter-drawn moving parts.

### 4.5 Screen by screen
Follow the preview files for layout and motion. In short:

- **Setup wizard (new; one step per screen, step dots on top):**
  1. Welcome picture.
  2. Language (two big cards).
  3. Site (HUB / OTY / CHN, from settings).
  4. Create the admin (name, 6-digit PIN twice).
  5. Register the device (device ID, study-ID range).
  6. Recovery code (write it down; tick "I have written it down").
  7. Test mode starts ON.
- **Login** (preview: `Main.dc.html`):
  - App mark and site at the top, language switch.
  - "Who is collecting today?" with name cards (coloured initials circle, role badge).
  - PIN dots that pop as you type; a big 3×4 keypad.
  - Wrong PIN shakes and shows the tries left; correct PIN draws a tick and opens Home.
  - "Forgot your PIN? Ask the admin." The admin card also offers "Use recovery code".
- **Home** (`Home.dc.html`):
  - Blue header with greeting, name, site and date chips.
  - Four count tiles that count up: today, unfinished, lab pending, not exported.
  - The big "Start new participant" card with a picture.
  - Rows for Continue unfinished, Add lab results and Records, with count badges.
  - "Admin only" section (Export, Settings, Activity log) shown to the admin only.
  - The avatar locks or switches the person.
  - The test-mode banner gets moving diagonal stripes, but stays readable and static when animations are off.
- **Visit flow** (`Question.dc.html`):
  - The top progress row becomes step icons joined by a line: done steps are green with a tick, the current step pulses, the rest are grey.
  - "Step 3 of 7 · Symptoms" under it.
  - Each question is a card with a small icon.
  - Yes / No / Don't know are three big buttons with ✓ ✕ ? icons. The chosen one fills primary and pops. The colour is the same for every answer, because no answer is "good".
  - Choice questions can be **picture cards** (icon plus label, with a tick badge when chosen).
  - Follow-up questions slide open under their parent.
  - Number boxes are big, with a unit badge; range warnings slide in with an icon.
  - Bottom bar: Back | Next, with a line saying how many answers are missing.
  - Tapping a disabled Next scrolls to the first missing question and makes it glow.
- **Picture cards come from the form JSON.** Add an optional `"icon"` to a question and to each choice, using names from a fixed icon catalogue in code (e.g. `smoking_never`, `place_opd`). Questions still come only from the JSON. Adding icons changes the form files, so bump the form versions (e.g. visit `1.2.0-draft`, labs `1.1.0-draft`) and add a form test that every icon name exists in the catalogue.
- **Cough step** (`CoughGuide.dc.html`, `CoughRecord.dc.html`):
  1. **How-to guide:**
     - 4 animated pictures that play by themselves (story-style progress bars, 5 s each) with back/next arrows.
     - Each has a title and a line under it, and "Skip guide".
     - "Show to participant" switches to a dark full-screen view with large Tamil (or English) text for the participant.
     - Shown before the first attempt of a visit; reachable again with "See the guide again".
  2. **Checklist** chips with a drawn tick (quiet room, fan/AC off, mask removed, no one talking) and **environment** chips with icons (OPD room, ward, lab, home, outdoor, other). These come from the form as today, with icons added.
  3. **Record button:** big, round, breathing, labelled "Tap to start". The text explains 3 s of silence and then 10 s of coughs.
  4. **Silence sample:** a 3-second ring, a muted-speaker icon and "Please stay quiet".
  5. **Recording:**
     - A red 10-second ring with the seconds left, a live sound-wave bar row driven by the real level meter, and "Ask for 5 strong coughs".
     - "Coughs heard" dots that light up **only if live cough detection proves reliable on the phone**; otherwise leave them out.
     - "Stop early".
  6. **Result card** (traffic light): verdict word plus icon plus colour (RETRY / CHECK / GOOD), a title, a plain-language message, a mini animation for the problem (phone moving away / closer, noise wobbling), and "N coughs detected" dots.
     - The playback row has a progress overlay on the wave.
     - A failed attempt shows "This attempt is kept and marked rejected" and **Record again**. A passed one shows **Keep this recording**.
     - After the maximum number of attempts, the existing "use flagged recording + reason" path stays.
  7. **Saved:** a drawn tick, "Cough recording saved", how many attempts were kept and rejected, then Next.
- **X-ray:** a picture card for each way to add one (pick a file / photograph the film) with tips; after saving, a "verified" shield badge once the SHA-256 is done.
- **Review and finish:**
  - Review groups answers into cards with step icons.
  - Finish reveals the study ID large with a short tick-and-burst (about 1 s), and a picture reminding the worker to write the ID on the paper form.
- **Records, Labs, Export, Settings:**
  - Lists use the rise stagger; badges have icons; search and filter chips animate.
  - Lab test types get icons (cartridge NAAT, microscope smear, culture tube); results show as coloured chips with icons.
  - Export shows progress steps (checking files → packing → checking the ZIP) with an animated picture, ending in a shield tick.
  - Settings is grouped cards with icons.
- **Empty states and errors:** each gets a picture, one plain sentence and one clear button (e.g. "Microphone is off → Turn on").

### 4.6 Tests and quality
- **Turn animations off in widget tests** (e.g. wrap the test app in `MediaQuery(disableAnimations: true)` or use a provider the motion helper reads), so `pumpAndSettle` doesn't time out on looping animations. Looping animations must also stop when not visible.
- Golden or screen tests aren't needed for the pictures, but **check every new screen at the largest font size and in Tamil** on the phone.
- New ARB keys for every new text, EN and TA. Tamil stays an unreviewed draft until the reviewer checks it.

## 5. New screens and data (summary)

### 5.1 Setup wizard
Runs once. It writes:
- `settings` (site, device ID, study-ID range, test mode = on);
- the first `workers` row (admin);
- the recovery-code hash;
- audit entries (`device_registered`, `worker_added`).

Device registration sets `device_registered`. The study ID stays `<SITE>-<NNNN>`, with the serial taken from the device's range (APP_BRIEF §9). Test mode keeps the `TEST-` prefix and the separate serials it has today.

### 5.2 Settings (admin)
Sections:
- **People:** workers list, add, deactivate, reset PIN, change own PIN.
- **This phone:** site, device ID, study-ID range, next serial (read-only).
- **Test mode:** a switch with a confirmation, and "Delete all test data", which moves here from Home/Dev.
- **Language.**
- **Security:** new recovery code, auto-lock minutes shown as fixed at 5.
- **About:** app version; tap 7 times for the developer check (APP_BRIEF §14).

Every change is logged as `setting_changed`.

### 5.3 Schema v5 (one migration, with a v4 → v5 migration test like before)
- `workers` table.
- `answers.saved_by` (nullable; old rows null).
- Lockout fields.
- Any new settings keys need no schema change.
- Encryption is a file-level change (3.3), not a schema change.

## 6. Order of work

| Part | What | Done when |
|---|---|---|
| **5a** | Design foundation: bundled fonts, colours/shapes in the theme, icon set, motion helper, "Remove animations" support, test harness with animations off, **Style gallery** (hidden, admin/dev) showing colours, type, buttons, chips, movements and **the illustrations** | Thiyagu approves the gallery on the phone, especially the people pictures |
| **5b** | Workers, roles, setup wizard, login (PIN, lockout, recovery code), Settings, role checks in screens and repositories, real operator ID, `answers.saved_by`, audit additions, test mode in Settings | A fresh install goes through setup; admin and worker see the right things; wrong PINs lock out; changes appear in the activity log |
| **5c** | Security: SQLCipher with the Keystore key and moving the existing data, auto-lock (with the recording and X-ray picker exceptions), `FLAG_SECURE` | The phone's existing data survives the upgrade (counts match the PC backup); the DB file pulled off the phone can't be opened without the key; the app locks after 5 min; screenshots are blocked |
| **5d** | Visit flow redesign and the full cough experience (guide, participant view, checklist, recording, results, saved), form `icon` fields and version bumps | A full test visit feels like the preview; audio is still 44,100 Hz / 16-bit / mono / UNPROCESSED (header check); Remove-animations mode works |
| **5e** | X-ray, review/finish, Home, records, labs, export, settings polish, empty states, error states | Every screen uses the new look; `flutter analyze` and all tests pass; Thiyagu's phone check |

Each part:
1. Run `flutter analyze` and `flutter test`.
2. Install with `flutter run`, **only after telling Thiyagu and getting his go-ahead**. Back up the phone DB first for 5b and 5c.
3. Give him a numbered phone checklist.
4. Update PROGRESS.md and commit.

Check package versions and maintenance on pub.dev before adding any package, and confirm each works with Flutter 3.50 / `material_ui`. Planned new packages:
- flutter_svg
- flutter_animate
- material_symbols_icons
- flutter_secure_storage
- the SQLCipher setup drift currently recommends

## 7. Things not to change
Everything in CLAUDE.md "Never break these" still applies, in particular:
- **Audio:** WAV at 44,100 Hz, 16-bit, mono, UNPROCESSED, with no effects.
- **Files:** no deleting or overwriting of recordings or X-rays.
- **Identifiers** never appear in exports.
- **Test data** stays separate.
- **Questions** come only from the form JSON, with versions stored.
- **All text** comes from EN/TA files.
- **No / Don't know / Not answered** stay distinct.

The export format doesn't change in Stage 5, except for adding worker IDs, which are already exported as `operator_id` / `created_by`.
