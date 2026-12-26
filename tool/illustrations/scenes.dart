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
final _manParts = head(skin: skinMedium, hair: hairBlack, moustache: true, parts: true);
final _woman = womanHead(skinWarm);
final _nurse = womanHead(skinLight, face: Face.smile);
final _doctor = head(skin: skinDeep, hair: hairBlack, face: Face.smile, glasses: true);

String _floor(double y) => line('M16 ${y.toStringAsFixed(1)} H344', groundLine, 3);

// Where each person is in their picture. With [head] the part is in head units.
String _person(String svg, bool head, {required double x, required double y, required double s, bool flip = false}) => g(
  head ? g(svg, x: 2, y: seatedHeadY) : svg,
  x: x,
  y: y,
  s: s,
  flip: flip,
);
String _sit(String svg, {bool head = false}) => _person(svg, head, x: 160, y: 76, s: 0.92);
String _guestAt(String svg, {bool head = false}) => _person(svg, head, x: 104, y: 74, s: 0.85);
String _nurseAt(String svg, {bool head = false}) => _person(svg, head, x: 262, y: 74, s: 0.85, flip: true);
String _doctorAt(String svg, {bool head = false}) => _person(svg, head, x: 120, y: 66, s: 0.73);
String _nurse2At(String svg, {bool head = false}) => _person(svg, head, x: 244, y: 66, s: 0.73, flip: true);

// Shared layers.
final tick = Layer('common/tick.svg', g(tickBadge(), x: 300, y: 48));
String _close(String svg) => g(svg, x: 92, y: 118, s: 2.2);
final _manClose = [
  Layer('people/man_body.svg', _close(bustBody())),
  Layer('people/man_head.svg', _close(_manParts)),
  Layer('people/man_jaw.svg', _close(jaw(skinMedium))),
  Layer('people/man_brow.svg', _close(brow(hairBlack))),
  Layer('people/man_lid.svg', _close(eyelid(skinMedium))),
  Layer('people/man_front.svg', _close(bustFront())),
];
final _womanClose = [
  Layer('people/woman_body.svg', _close(womanBustBody())),
  Layer('people/woman_head.svg', _close(womanHead(skinWarm, parts: true))),
  Layer('people/woman_jaw.svg', _close(womanJaw(skinWarm))),
  Layer('people/woman_brow.svg', _close(womanBrow(hairBlack))),
  Layer('people/woman_lid.svg', _close(womanEyelid(skinWarm))),
  Layer('people/woman_front.svg', _close(womanBustFront())),
  Layer('people/woman_tail.svg', _close(ponytail())),
];

/// A small head and its eyelid and open mouth, for people talking.
List<Layer> _talker(String name, List<String> parts, {required double x, bool flip = false}) => [
  for (final (i, part) in ['head', 'lid', 'mouth'].indexed)
    Layer('people/${name}_$part.svg', g(parts[i], x: x, y: 124, s: 0.46, flip: flip)),
];
final _talkers = [
  ..._talker('talk_woman', [
    bun() + womanHead(skinWarm, face: Face.smile),
    womanEyelid(skinWarm),
    womanTalkingMouth(skinWarm),
  ], x: 158),
  ..._talker(
    'talk_man',
    [head(skin: skinMedium, hair: hairBlack, moustache: true, face: Face.smile), eyelid(skinMedium), talkingMouth(skinMedium)],
    x: 202,
    flip: true,
  ),
];
final _handPhone = Layer('cough/hand_phone.svg', g(workerHandWithPhone(skinLight), x: 226, y: 117));
final _quietBase = Layer(
  'cough/quiet_room.svg',
  g(disc(46), x: 66, y: 110) +
      g(disc(46), x: 180, y: 110) +
      g(disc(46), x: 294, y: 110) +
      g(fanBody(), x: 66, y: 96, s: 0.75) +
      g(tv(), x: 294, y: 104),
);
final _fanBlades = Layer('cough/fan_blades.svg', g(fanBlades() + fanGrille(), x: 66, y: 96, s: 0.75));
final _talk = Layer(
  'cough/talk_bubbles.svg',
  g(speechBubble('#8FA3B8'), x: 162, y: 86, s: 0.8) + g(speechBubble('#B7C7D8', tailRight: true), x: 198, y: 80, s: 0.8),
);
final _slash = Layer('common/slash.svg', g(slash(46), x: 66, y: 110));
final _dotGrey = Layer('cough/dots.svg', [for (var i = 0; i < 5; i++) g(dot('#D5DEE8'), x: 236.0 + i * 26, y: 234)].join());
final _dotLit = Layer('cough/dot_lit.svg', g(dot('#0B4F8A'), x: 236, y: 234));

final _speakerDisc = Layer('cough/speaker_disc.svg', g(disc(40), x: 288, y: 58));
final _speaker = Layer('cough/speaker.svg', g(speaker(), x: 284, y: 58));
final _speakerWaves = Layer('cough/speaker_waves.svg', g(speakerWaves(), x: 284, y: 58));
final _speakerOff = Layer('cough/speaker_off.svg', g(slash(40), x: 288, y: 58));

List<Scene> allScenes() => [...coughScenes('', _manClose), ...coughScenes('_woman', _womanClose), ...peopleScenes(), ...moreScenes()];

/// The recording pictures, once with the man and once with the woman.
List<Scene> coughScenes(String who, List<Layer> close) => [
  Scene('cough_phone$who', [
    ...close,
    _handPhone,
    Layer('cough/measure.svg', g(measure(68), x: 158, y: 184)),
    Layer('cough/mic_ring.svg', g(ring(9), x: 230, y: 140)),
  ]),
  Scene('cough_strong$who', [
    ...close,
    _handPhone,
    Layer('cough/cough_arcs.svg', g(coughArcs(), x: 164, y: 140)),
    _dotGrey,
    for (var i = 0; i < 5; i++) _dotLit.at(i * 26.0, 0),
  ]),
  Scene('quality_too_loud$who', [...close, _handPhone, Layer('cough/arrow_away.svg', g(arrow(64), x: 250, y: 230))]),
  Scene('quality_too_quiet$who', [...close, _handPhone, Layer('cough/arrow_closer.svg', g(arrow(64, left: true), x: 214, y: 230))]),
  Scene('silence$who', [...close, _handPhone, _speakerDisc, _speaker, _speakerWaves, _speakerOff]),
];

List<Scene> peopleScenes() => [
  Scene('cough_sit', [
    Layer('people/sit_lower.svg', _floor(238) + _sit(seatedLower(skinMedium, Outfit.kurta))),
    Layer('people/sit_torso.svg', _sit(seatedTorso(skinMedium, Outfit.kurta))),
    Layer('people/sit_seat.svg', _sit(seatedSeat())),
    Layer('people/sit_head.svg', _sit(_man, head: true)),
    Layer('people/sit_lid.svg', _sit(eyelid(skinMedium), head: true)),
    Layer('people/sit_front.svg', _sit(seatedFront(skinMedium, Outfit.kurta))),
    Layer('cough/sit_mask.svg', _sit(mask(), head: true)),
    Layer('cough/upright_arrow.svg', line('M90 216 V62 M76 78 L90 62 L104 78', '#0B4F8A', 4)),
    tick,
  ]),
  Scene('cough_sit_woman', [
    Layer('people/sit_woman_lower.svg', _floor(238) + _sit(seatedLower(skinWarm, Outfit.salwar))),
    Layer('people/sit_woman_torso.svg', _sit(seatedTorso(skinWarm, Outfit.salwar))),
    Layer('people/sit_seat.svg', _sit(seatedSeat())),
    Layer('people/sit_woman_tail.svg', _sit(ponytail(), head: true)),
    Layer('people/sit_woman_head.svg', _sit(_woman, head: true)),
    Layer('people/sit_woman_lid.svg', _sit(womanEyelid(skinWarm), head: true)),
    Layer('people/sit_woman_front.svg', _sit(seatedFront(skinWarm, Outfit.salwar))),
    Layer('cough/sit_mask.svg', _sit(mask(), head: true)),
    Layer('cough/upright_arrow.svg', line('M90 216 V62 M76 78 L90 62 L104 78', '#0B4F8A', 4)),
    tick,
  ]),
  Scene('cough_quiet', [_quietBase, _fanBlades, ..._talkers, _talk, _slash, _slash.at(114, 0), _slash.at(228, 0), tick.at(-120, 166)]),
  Scene('quality_noise', [_quietBase, _fanBlades, ..._talkers, _talk]),
  Scene('xray_pick_file', [
    Layer('xray/file_list.svg', g(phoneFileList(), x: 131, y: 30, s: 1.4)),
    Layer('xray/pointing_hand.svg', g(pointingHand(skinLight), x: 192, y: 141)),
  ]),
  Scene('finish_write_id', [
    Layer('scenes/write_id_base.svg', g(phoneShowingId(), x: 30, y: 66) + g(clipboard(), x: 128, y: 40)),
    Layer('scenes/write_id_text.svg', g(handwriting(), x: 128, y: 40)),
    Layer('scenes/write_id_hand.svg', g(penHand(skinLight), x: 214, y: 98)),
  ]),
  Scene('home_start', [
    Layer(
      'people/start_lower.svg',
      _floor(224) + _guestAt(seatedLower(skinWarm, Outfit.salwar)) + _nurseAt(seatedLower(skinLight, Outfit.coatSalwar)),
    ),
    Layer('people/start_guest_torso.svg', _guestAt(seatedTorso(skinWarm, Outfit.salwar))),
    Layer('people/start_nurse_plait.svg', _nurseAt(plait(hairBlack), head: true)),
    Layer('people/start_nurse_torso.svg', _nurseAt(seatedTorso(skinLight, Outfit.coatSalwar))),
    Layer('people/start_seats.svg', _guestAt(seatedSeat()) + _nurseAt(seatedSeat())),
    Layer('people/start_guest_tail.svg', _guestAt(ponytail(), head: true)),
    Layer('people/start_guest_head.svg', _guestAt(_woman, head: true)),
    Layer('people/start_guest_lid.svg', _guestAt(womanEyelid(skinWarm), head: true)),
    Layer('people/start_guest_mouth.svg', _guestAt(womanTalkingMouth(skinWarm), head: true)),
    Layer('people/start_guest_front.svg', _guestAt(seatedFront(skinWarm, Outfit.salwar))),
    Layer('people/start_nurse_head.svg', _nurseAt(_nurse, head: true)),
    Layer('people/start_nurse_lid.svg', _nurseAt(womanEyelid(skinLight), head: true)),
    Layer('people/start_nurse_mouth.svg', _nurseAt(womanTalkingMouth(skinLight), head: true)),
    Layer(
      'people/start_nurse_front.svg',
      _nurseAt(seatedFront(skinLight, Outfit.coatSalwar, extras: idBadge(), arms: seatedArmsPhone(skinLight, Outfit.coatSalwar))),
    ),
  ]),
  Scene('setup_welcome', [
    Layer('people/welcome_doctor_body.svg', _floor(248) + _doctorAt(standingBody(Outfit.coatTrousers))),
    Layer('people/welcome_doctor_head.svg', _doctorAt(_doctor, head: true)),
    Layer('people/welcome_doctor_lid.svg', _doctorAt(eyelid(skinDeep), head: true)),
    Layer('people/welcome_doctor_front.svg', _doctorAt(standingFront(stethoscope: true))),
    Layer('people/welcome_doctor_forearm.svg', _doctorAt(wavingForearm(skinDeep))),
    Layer('people/welcome_doctor_arm.svg', _doctorAt(wavingUpperArm())),
    Layer('people/welcome_nurse_plait.svg', _nurse2At(plait(hairBlack), head: true)),
    Layer('people/welcome_nurse_body.svg', _nurse2At(standingBody(Outfit.coatSalwar))),
    Layer('people/welcome_nurse_head.svg', _nurse2At(_nurse, head: true)),
    Layer('people/welcome_nurse_lid.svg', _nurse2At(womanEyelid(skinLight), head: true)),
    Layer('people/welcome_nurse_front.svg', _nurse2At(standingFront() + armWithPhone(skinLight))),
  ]),
];

final _tickedBox = Layer('scenes/collect_tick.svg', g(tickedBox(), x: 145, y: 145));

List<Scene> moreScenes() => [
  Scene('login_collect', [
    Layer(
      'scenes/collect_back.svg',
      circle(180, 130, 118, '#DFEBF7') +
          ellipse(182, 230, 92, 7, '#C5D8EA') +
          circle(42, 74, 5, '#F4B740') +
          circle(334, 216, 5, '#8FB8E0') +
          line('M306 40 V54 M299 47 H313', '#8FB8E0', 3) +
          line('M24 186 V198 M18 192 H30', '#B7CFE6', 3),
    ),
    Layer('scenes/collect_film.svg', g(framedFilm(), x: 238, y: 72, rotate: 9)),
    Layer('scenes/collect_phone.svg', g(phoneRecording(), x: 36, y: 107, rotate: -8)),
    Layer('scenes/collect_clipboard.svg', g(collectClipboard(), x: 116, y: 46)),
    _tickedBox,
    _tickedBox.at(0, 22),
    _tickedBox.at(0, 44),
    Layer('scenes/collect_ring.svg', g(ring(15), x: 83.7, y: 195.2)),
  ], background: '#F4F7FB'),
  Scene('empty_unfinished', [Layer('empty/all_done.svg', g(clipboardAllDone(), x: 116, y: 50)), tick.at(-50, 20)]),
  Scene('empty_records', [Layer('empty/no_records.svg', g(emptyFolder(), x: 92, y: 60))]),
  Scene('empty_labs', [Layer('empty/no_labs.svg', g(tubeRack(), x: 105, y: 90)), tick.at(-40, 26)]),
  Scene('empty_export', [Layer('empty/nothing_to_export.svg', g(emptyBox(), x: 110, y: 84))]),
  Scene('permission_mic', [Layer('permission/mic_off.svg', g(disc(90), x: 180, y: 130) + g(micOff(), x: 180, y: 130))]),
];
