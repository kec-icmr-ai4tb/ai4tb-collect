# Illustration sources

Where every picture in the app comes from, and under what licence (STAGE5_PLAN §4.4).

## Summary

**All pictures are drawn for this project.** No third-party illustrations, icons-as-pictures or stock art are used, so there is no licence to track and nothing to credit inside the app.

The style reference [reference/seated_person_style_reference.png](reference/seated_person_style_reference.png) (licence unknown) was used only to judge the level of finish. It is not shipped, copied or traced.

## How the pictures are made

- Source: [tool/illustrations/](../../tool/illustrations/) (Dart).
  - `parts.dart` and `things.dart`: the drawing parts (heads, bodies, hands, clothes, chair, phone, fan, TV, X-ray film, clipboard…) with one shared palette.
  - `scenes.dart`: which parts make up each picture, and which files (layers) it is split into.
- Run `dart run tool/illustrations/make_illustrations.dart` to rewrite the SVG files in [assets/illustrations/](../../assets/illustrations/). Add `--sheet <file.html>` to get a page that shows every picture in a browser.
- A test fails if the SVG files don't match the source, contain text, or load anything from outside the app.
- The app's list of pictures, with the movement of each layer, is in [lib/core/ui/illustrations.dart](../../lib/core/ui/illustrations.dart).

## Pictures (19, in 35 layer files)

- People and scenes (13): cough guide 1–4, results too loud / too quiet / noisy, quiet-room sample, X-ray pick file and photograph the film, finish (write the study ID), Home start scene, setup welcome.
- Empty states (4): no unfinished visits, no records, no lab results pending, nothing to export.
- Permissions (2): microphone off, camera off.

## Searched first (2026-11-18), not used

| Source | Licence | Why not used |
|---|---|---|
| Open Peeps | CC0 | Black hand-drawn outline style, not flat colour with shading; no cough / phone poses. |
| Humaaans | Reported as CC0 by some sources and CC BY 4.0 by others | Licence unclear; faces have almost no features; no Indian clothing; no needed poses. |
| unDraw | Own licence (free use, no redistribution as a pack, no AI training) | People have no facial features; licence forbids redistributing the assets as a collection. |
| Indian-themed packs (Obvious library, Flexiple/Scale, studio packs on Gumroad, IconScout) | Unclear, own terms, or paid | Licence not clearly free for app use, or paid; no cough / phone / X-ray-film poses. |

As the plan expected, no free pack had the needed poses (phone held one hand-span from the mouth, coughing toward the phone, photographing an X-ray film).

## Fonts (not pictures, listed for completeness)

Noto Sans and Noto Sans Tamil, SIL Open Font License 1.1, from the Noto project ([notofonts.github.io](https://notofonts.github.io/)). The licence files are next to the fonts in `assets/fonts/`.

Icons: Material Symbols (Apache License 2.0) through the `material_symbols_icons` package.
