import 'parts.dart';

/// One file of a picture. [dx]/[dy] only move it in the preview sheet; the app
/// gives the same offsets in lib/core/ui/illustrations.dart.
class Layer {
  const Layer(this.file, this.svg, {this.dx = 0, this.dy = 0});
  final String file;
  final String svg;
  final double dx;
  final double dy;

  Layer at(double x, double y) => Layer(file, svg, dx: x, dy: y);
}

class Scene {
  const Scene(this.name, this.layers, {this.background = '#EAF2FA'});
  final String name;
  final List<Layer> layers;
  final String background;
}

final _man = head(skin: skinMedium, hair: hairBlack, moustache: true);
final _manCough = head(skin: skinMedium, hair: hairBlack, moustache: true, face: Face.cough);
final _elder = head(skin: skinDeep, hair: hairGrey, style: HairStyle.bun, older: true, earrings: true, noseStud: true, flowers: true);
final _elderShh = head(
  skin: skinDeep,
  hair: hairGrey,
  style: HairStyle.bun,
  older: true,
  earrings: true,
  noseStud: true,
  flowers: true,
  face: Face.shh,
);
final _nurse = head(skin: skinLight, hair: hairBlack, style: HairStyle.plait, face: Face.smile, earrings: true);
final _doctor = head(skin: skinDeep, hair: hairBlack, face: Face.smile, glasses: true);

String _floor(double y) => line('M16 ${y.toStringAsFixed(1)} H344', groundLine, 3);

// Shared layers.
final tick = Layer('common/tick.svg', g(tickBadge(), x: 300, y: 48));
final _bustMan = Layer('cough/bust_man.svg', g(bust(skin: skinMedium, headSvg: _man, outfit: Outfit.kurta), x: 92, y: 118, s: 2.2));
final _bustCough = Layer('cough/bust_man_cough.svg', g(bust(skin: skinMedium, headSvg: _manCough, outfit: Outfit.kurta), x: 92, y: 118, s: 2.2));
final _handPhone = Layer('cough/hand_phone.svg', g(workerHandWithPhone(skinLight), x: 226, y: 117));
final _quietBase = Layer(
  'cough/quiet_room.svg',
  g(disc(46), x: 66, y: 110) +
      g(disc(46), x: 180, y: 110) +
      g(disc(46), x: 294, y: 110) +
      g(fanBody(), x: 66, y: 96, s: 0.75) +
      g(head(skin: skinLight, hair: hairBlack, style: HairStyle.bun, face: Face.smile, earrings: true), x: 158, y: 124, s: 0.46) +
      g(head(skin: skinMedium, hair: hairBlack, moustache: true, face: Face.smile), x: 202, y: 124, s: 0.46, flip: true) +
      g(tv(), x: 294, y: 104),
);
final _fanBlades = Layer('cough/fan_blades.svg', g(fanBlades() + fanGrille(), x: 66, y: 96, s: 0.75));
final _talk = Layer(
  'cough/talk_bubbles.svg',
  g(speechBubble('#8FA3B8'), x: 162, y: 86, s: 0.8) + g(speechBubble('#B7C7D8', tailRight: true), x: 198, y: 80, s: 0.8),
);
final _slash = Layer('common/slash.svg', g(slash(46), x: 66, y: 110));
final _dotGrey = Layer('cough/dots.svg', [for (var i = 0; i < 5; i++) g(dot('#D5DEE8'), x: 236.0 + i * 26, y: 206)].join());
final _dotLit = Layer('cough/dot_lit.svg', g(dot('#0B4F8A'), x: 236, y: 206));

List<Scene> allScenes() => [...peopleScenes(), ...moreScenes()];

List<Scene> peopleScenes() => [
  Scene('cough_sit', [
    Layer('cough/sit_base.svg', _floor(238) + g(seatedPerson(skin: skinMedium, headSvg: _man, outfit: Outfit.kurta), x: 160, y: 76, s: 0.92)),
    Layer('cough/sit_mask.svg', g(g(mask(), x: 2, y: seatedHeadY), x: 160, y: 76, s: 0.92)),
    Layer('cough/upright_arrow.svg', line('M90 216 V62 M76 78 L90 62 L104 78', '#0B4F8A', 4)),
    tick,
  ]),
  Scene('cough_phone', [
    _bustMan,
    _handPhone,
    Layer('cough/measure.svg', g(measure(68), x: 158, y: 184)),
    Layer('cough/mic_ring.svg', g(ring(9), x: 230, y: 140)),
  ]),
  Scene('cough_quiet', [_quietBase, _fanBlades, _talk, _slash, _slash.at(114, 0), _slash.at(228, 0), tick.at(-120, 166)]),
  Scene('cough_strong', [
    _bustCough,
    _handPhone,
    Layer('cough/cough_arcs.svg', g(coughArcs(), x: 164, y: 140)),
    _dotGrey,
    for (var i = 0; i < 5; i++) _dotLit.at(i * 26.0, 0),
  ]),
  Scene('quality_too_loud', [_bustCough, _handPhone, Layer('cough/arrow_away.svg', g(arrow(64), x: 250, y: 206))]),
  Scene('quality_too_quiet', [_bustCough, _handPhone, Layer('cough/arrow_closer.svg', g(arrow(64, left: true), x: 186, y: 206))]),
  Scene('quality_noise', [_quietBase, _fanBlades, _talk]),
  Scene('silence', [
    Layer(
      'cough/stay_quiet.svg',
      g(bust(skin: skinDeep, headSvg: _elderShh, outfit: Outfit.saree, extras: shhHand(skinDeep, blouseGreen)), x: 140, y: 118, s: 2.2),
    ),
  ]),
  Scene('xray_pick_file', [
    Layer('xray/file_list.svg', g(phoneFileList(), x: 131, y: 30, s: 1.4)),
    Layer('xray/pointing_hand.svg', g(pointingHand(skinLight), x: 192, y: 141)),
  ]),
  Scene('xray_photo_film', [
    Layer('xray/light_box.svg', g(lightBox(), x: 105, y: 14)),
    Layer('xray/phone_hands.svg', g(phoneInTwoHands(skinLight, g(xrayFilm(w: 46, h: 56), x: 37, y: 10)), x: 106, y: 140)),
    Layer('xray/frame_corners.svg', g(g(frameCorners(), x: 14, y: 10), x: 106, y: 140)),
    tick.at(0, 10),
  ]),
  Scene('finish_write_id', [
    Layer('scenes/write_id_base.svg', g(phoneShowingId(), x: 30, y: 66) + g(clipboard(), x: 128, y: 40)),
    Layer('scenes/write_id_text.svg', g(handwriting(), x: 128, y: 40)),
    Layer('scenes/write_id_hand.svg', g(penHand(skinLight), x: 214, y: 98)),
  ]),
  Scene('home_start', [
    Layer(
      'scenes/start_participant.svg',
      _floor(224) +
          g(seatedPerson(skin: skinDeep, headSvg: _elder, outfit: Outfit.saree), x: 104, y: 74, s: 0.85) +
          g(
            seatedPerson(
              skin: skinLight,
              headSvg: _nurse,
              outfit: Outfit.coatSalwar,
              backHair: g(plait(hairBlack), x: 2, y: seatedHeadY),
              armOnKnee: false,
              extrasFront: idBadge(),
              hands: seatedArmsPhone(skinLight, Outfit.coatSalwar),
            ),
            x: 262,
            y: 74,
            s: 0.85,
            flip: true,
          ),
    ),
  ]),
  Scene('setup_welcome', [
    Layer(
      'scenes/welcome.svg',
      _floor(248) +
          g(
            standingWorker(skin: skinDeep, headSvg: _doctor, outfit: Outfit.coatTrousers, arm: StandingArm.wave, stethoscope: true),
            x: 120,
            y: 66,
            s: 0.73,
          ) +
          g(
            standingWorker(
              skin: skinLight,
              headSvg: _nurse,
              outfit: Outfit.coatSalwar,
              backHair: g(plait(hairBlack), x: 2, y: seatedHeadY),
              arm: StandingArm.phone,
            ),
            x: 244,
            y: 66,
            s: 0.73,
            flip: true,
          ),
    ),
  ]),
];

List<Scene> moreScenes() => [
  Scene('empty_unfinished', [
    Layer('empty/all_done.svg', g(clipboardAllDone(), x: 116, y: 50)),
    tick.at(-50, 20),
  ]),
  Scene('empty_records', [Layer('empty/no_records.svg', g(emptyFolder(), x: 92, y: 60))]),
  Scene('empty_labs', [Layer('empty/no_labs.svg', g(tubeRack(), x: 105, y: 90)), tick.at(-40, 26)]),
  Scene('empty_export', [Layer('empty/nothing_to_export.svg', g(emptyBox(), x: 110, y: 84))]),
  Scene('permission_mic', [Layer('permission/mic_off.svg', g(disc(90), x: 180, y: 130) + g(micOff(), x: 180, y: 130))]),
  Scene('permission_camera', [Layer('permission/camera_off.svg', g(disc(90), x: 180, y: 130) + g(cameraOff(), x: 180, y: 120))]),
];
