part of 'illustrations.dart';

// How the people in the pictures move. A person is a stack of parts drawn by
// tool/illustrations/people.dart; the positions here match those in scenes.dart.

typedef _Keys = List<(double, double)>;

/// Where a person's drawing sits on the canvas, to turn drawing units into canvas points.
class _Figure {
  const _Figure(this.x, this.y, this.scale, {this.flip = false, this.headAt = Offset.zero});

  final double x;
  final double y;
  final double scale;

  /// Mirrored, facing left.
  final bool flip;

  /// The middle of the skull, in body units.
  final Offset headAt;

  /// 1 facing right, -1 facing left: a nod forward turns the other way when mirrored.
  double get side => flip ? -1 : 1;

  Offset body(double dx, double dy) => Offset(x + dx * scale * side, y + dy * scale);
  Offset head(double dx, double dy) => body(headAt.dx + dx, headAt.dy + dy);

  /// The canvas box around a part between two corners in head units, with room to move.
  Rect headBox(double l, double t, double r, double b) => Rect.fromPoints(head(l, t), head(r, b)).inflate(3);
  Rect bodyBox(double l, double t, double r, double b) => Rect.fromPoints(body(l, t), body(r, b)).inflate(3);

  Act nod(_Keys keys, {double period = 12}) => Act(ActKind.rotate, _times(keys, side), period: period, pivot: head(-1, 32));
  Act leanFrom(double hipY, _Keys keys, {double period = 12}) =>
      Act(ActKind.lean, _times(keys, side), period: period, pivot: body(0, hipY));

  /// The chest rising and falling over a fixed hip.
  Act breathe(double hipY, {double amount = 0.014, double period = 4}) =>
      Act(ActKind.scaleY, [(0, 1), (period * 0.45, 1 + amount), (period, 1)], period: period, pivot: body(0, hipY));

  Act blink(List<double> times, {double period = 12}) => Act(ActKind.scaleY, _blinks(times), period: period, pivot: head(19, -13.4));
  Act talk(List<(double, double)> spells, {double period = 12}) =>
      Act(ActKind.scaleY, _chatter(spells), period: period, pivot: head(26, 8));

  /// The ponytail, swinging around its knot.
  Act swing(_Keys keys, {double period = 12}) => Act(ActKind.rotate, _times(keys, side), period: period, pivot: head(-20, 7));

  Rect get skull => headBox(-41, -46, 36, 42);
  Rect get tail => headBox(-46, 0, -10, 72);
  Rect get eye => headBox(9, -20, 27, -2);
  Rect get mouth => headBox(20, 5, 31, 15);

  static _Keys _times(_Keys keys, double by) => by == 1 ? keys : [for (final (t, v) in keys) (t, v * by)];
}

_Keys _blinks(List<double> times) => [
  (0, 0),
  for (final t in times) ...[(t, 0), (t + 0.07, 1), (t + 0.11, 1), (t + 0.24, 0)],
];

/// A mouth opening and closing unevenly during each (start, end).
_Keys _chatter(List<(double, double)> spells) {
  const sizes = [0.9, 0.5, 1.0, 0.7, 0.35, 0.85];
  final keys = <(double, double)>[(0, 0)];
  for (final (start, end) in spells) {
    var i = 0;
    for (var t = start; t < end; t += 0.26) {
      keys
        ..add((t, 0))
        ..add((t + 0.13, sizes[i++ % sizes.length]));
    }
    keys.add((end + 0.13, 0));
  }
  return keys;
}

const _once = double.infinity;

const _tick = 'common/tick.svg';
const _tickAt = Offset(300, 48);
const _tickBox = Rect.fromLTRB(278, 26, 322, 70);

IllustrationLayer _part(String name, List<Act> acts, Rect box) => IllustrationLayer('people/$name.svg', acts: acts, box: box);

// ---------------------------------------------------------------- the participant in close-up

/// The recording pictures with one person in them, a man or a woman.
class CoughPictures {
  CoughPictures._(_Person who)
    : sit = _coughSit(who),
      phone = _coughPhone(who),
      strong = _coughStrong(who),
      tooLoud = _tooLoud(who),
      tooQuiet = _tooQuiet(who),
      silence = _silence(who);

  final Illustration sit;
  final Illustration phone;
  final Illustration strong;
  final Illustration tooLoud;
  final Illustration tooQuiet;
  final Illustration silence;

  List<Illustration> get all => [sit, phone, strong, tooLoud, tooQuiet, silence];
}

enum _Person {
  man('man', ''),
  woman('woman', '_woman');

  const _Person(this.name, this.suffix);

  /// Start of the names of the close-up files.
  final String name;

  /// End of the picture ids.
  final String suffix;
}

/// Man and woman are drawn around the same points, so they move alike.
const _close = _Figure(92, 118, 2.2);

/// The layers of a person in close-up, given the acts of the body, head, jaw, brow, eyelids
/// and ponytail.
List<IllustrationLayer> _closeUp(
  _Person who, {
  required List<Act> body,
  required Act nod,
  required Act lids,
  required Act tail,
  List<Act> jaw = const [],
  List<Act> brow = const [],
}) {
  final head = [...body, nod];
  final name = who.name;
  return [
    _part('${name}_body', body, const Rect.fromLTRB(-24, 170, 210, 330)),
    _part('${name}_head', head, _close.headBox(-30, -46, 36, 42)),
    _part('${name}_jaw', [...head, ...jaw], _close.headBox(-4, 3, 31, 25)),
    _part('${name}_brow', [...head, ...brow], _close.headBox(11, -21, 27, -12)),
    _part('${name}_lid', [...head, lids], _close.eye),
    _part('${name}_front', body, const Rect.fromLTRB(32, 170, 176, 282)),
    if (who == _Person.woman) _part('woman_tail', [...head, tail], _close.tail),
  ];
}

const _closeBreath = Act(ActKind.moveY, [(0, 0), (1.8, -2.6), (4, 0)], period: 4);

List<IllustrationLayer> _calm(_Person who) => _closeUp(
  who,
  body: const [_closeBreath],
  nod: _close.nod(const [(0, 0), (2, 0), (2.8, 2.6), (5, 2.6), (6, -1.8), (8.8, -1.8), (10, 0), (12, 0)]),
  lids: _close.blink(const [1.4, 4.6, 5, 8.3, 11]),
  tail: _close.swing(const [
    (0, 0),
    (2.2, 0),
    (3.1, 2),
    (3.9, -3.4),
    (4.8, -2.2),
    (5.4, -3),
    (6.3, 2.6),
    (7, 1.2),
    (9, 1.8),
    (10.3, -0.8),
    (12, 0),
  ]),
);

/// One round: a deep breath in, then five coughs; at rest until the next round.
const _coughRound = 6.0;
const _coughs = [1.15, 1.8, 2.45, 3.1, 3.75];

/// [rest] before and after, [breath] at the top of the breath in, and for each cough
/// [ready] just before, [hit] at its peak and [after] once the air is out.
_Keys _coughing({required double rest, required double breath, required double ready, required double hit, required double after}) => [
  (0, rest),
  (0.85, breath),
  (1, breath),
  for (final c in _coughs) ...[
    (c, c == _coughs.first ? breath : ready),
    (c + 0.09, hit),
    (c + 0.2, hit * 0.86 + after * 0.14),
    (c + 0.44, after),
  ],
  (4.9, rest),
  (_coughRound, rest),
];

List<IllustrationLayer> _coughingHard(_Person who) => _closeUp(
  who,
  body: [
    Act(ActKind.moveY, _coughing(rest: 0, breath: -6, ready: -1, hit: 5, after: 1), period: _coughRound),
    Act(
      ActKind.rotate,
      _coughing(rest: 0, breath: -1.6, ready: 0.4, hit: 4.2, after: 1.4),
      period: _coughRound,
      pivot: const Offset(80, 330),
    ),
  ],
  nod: _close.nod(_coughing(rest: 0, breath: -7, ready: -1.6, hit: 10, after: 3), period: _coughRound),
  jaw: [Act(ActKind.rotate, _coughing(rest: 0, breath: 7, ready: 3, hit: 17, after: 4), period: _coughRound, pivot: _close.head(2, 5))],
  brow: [Act(ActKind.moveY, _coughing(rest: 0, breath: -2.4, ready: 2, hit: 4.4, after: 2.6), period: _coughRound)],
  lids: Act(
    ActKind.scaleY,
    [(0, 0), (1.1, 0), (1.2, 1), (4.3, 1), (4.5, 0), (5.3, 0), (5.37, 1), (5.41, 1), (5.54, 0), (_coughRound, 0)],
    period: _coughRound,
    pivot: _close.head(19, -13.4),
  ),
  // The hair follows the head a moment later: thrown back by each cough, then falling forward.
  tail: _close.swing([
    (0, 0),
    (0.95, 6),
    for (final c in _coughs) ...[(c + 0.05, c == _coughs.first ? 5 : -4), (c + 0.18, 6), (c + 0.44, -12)],
    (4.55, -5),
    (4.95, 3),
    (5.4, -1.2),
    (_coughRound, 0),
  ], period: _coughRound),
);

/// The sound arcs: out with every cough.
final _coughArcs = IllustrationLayer(
  'cough/cough_arcs.svg',
  acts: [
    Act(ActKind.moveX, [
      for (final c in _coughs) ...[(c + 0.02, 10), (c + 0.42, 28), (c + 0.45, 10)],
    ], period: _coughRound),
    Act(ActKind.moveY, [
      for (final c in _coughs) ...[(c, 22), (c + 0.42, 16), (c + 0.45, 22)],
    ], period: _coughRound),
    Act(ActKind.opacity, [
      (0, 0),
      for (final c in _coughs) ...[(c + 0.03, 0), (c + 0.12, 1), (c + 0.4, 0)],
    ], period: _coughRound),
  ],
  box: const Rect.fromLTRB(156, 108, 204, 172),
);

/// The worker's hand is never perfectly still.
const _handSway = [
  Act(ActKind.moveY, [(0, 0), (1.4, 1.5), (3, -0.8), (4, 0)], period: 4),
  Act(ActKind.moveX, [(0, 0), (2.6, 1), (6, 0)], period: 6),
];
const _handBox = Rect.fromLTRB(214, 98, 420, 266);

IllustrationLayer _handPhone({Move? move}) => IllustrationLayer('cough/hand_phone.svg', acts: _handSway, move: move, box: _handBox);

Illustration _coughPhone(_Person who) => Illustration('cough_phone${who.suffix}', [
  ..._calm(who),
  _handPhone(move: const Move.slideIn(Offset(120, 0), start: 0.2, seconds: 1.1)),
  const IllustrationLayer('cough/measure.svg', move: Move.fadeIn(start: 1.3), box: Rect.fromLTRB(150, 168, 234, 200)),
  const IllustrationLayer(
    'cough/mic_ring.svg',
    acts: _handSway,
    move: Move.fadeIn(start: 1.3),
    loop: Loop(LoopKind.pulse, pivot: Offset(230, 140)),
    box: Rect.fromLTRB(216, 126, 244, 154),
  ),
]);

Illustration _coughStrong(_Person who) => Illustration('cough_strong${who.suffix}', still: 4.2, [
  ..._coughingHard(who),
  _handPhone(),
  _coughArcs,
  const IllustrationLayer('cough/dots.svg', box: Rect.fromLTRB(224, 222, 354, 246)),
  for (final (i, c) in _coughs.indexed)
    IllustrationLayer(
      'cough/dot_lit.svg',
      offset: Offset(26.0 * i, 0),
      acts: [
        Act(
          ActKind.scale,
          [(0, 0), (c + 0.05, 0), (c + 0.2, 1.25), (c + 0.32, 1), (5.5, 1), (5.7, 0)],
          period: _coughRound,
          pivot: Offset(236 + 26.0 * i, 234),
        ),
      ],
      box: const Rect.fromLTRB(226, 224, 246, 244),
    ),
]);

Illustration _tooLoud(_Person who) => Illustration('quality_too_loud${who.suffix}', [
  ..._coughingHard(who),
  _coughArcs,
  _handPhone(
    move: const Move(start: 0.4, seconds: 1.2, from: Offset(-50, 0), curve: Curves.easeInOut),
  ),
  const IllustrationLayer(
    'cough/arrow_away.svg',
    move: Move.fadeIn(start: 0.2),
    loop: Loop(LoopKind.nudge, amount: 8),
    box: Rect.fromLTRB(244, 214, 318, 246),
  ),
]);

Illustration _tooQuiet(_Person who) => Illustration('quality_too_quiet${who.suffix}', [
  ..._coughingHard(who),
  _coughArcs,
  _handPhone(
    move: const Move(start: 0.4, seconds: 1.2, from: Offset(70, 0), curve: Curves.easeInOut),
  ),
  const IllustrationLayer(
    'cough/arrow_closer.svg',
    move: Move.fadeIn(start: 0.2),
    loop: Loop(LoopKind.nudge, amount: -8),
    box: Rect.fromLTRB(210, 214, 284, 246),
  ),
]);

/// Everyone is quiet while the phone records the room: the loudspeaker is switched off.
Illustration _silence(_Person who) {
  const disc = Rect.fromLTRB(246, 16, 330, 100);
  const settle = Act(ActKind.moveX, [(1.5, 0), (1.9, 10)], period: _once);
  return Illustration('silence${who.suffix}', still: 6, [
    ..._calm(who),
    _handPhone(),
    const IllustrationLayer('cough/speaker_disc.svg', box: disc),
    const IllustrationLayer('cough/speaker.svg', acts: [settle], box: disc),
    const IllustrationLayer(
      'cough/speaker_waves.svg',
      acts: [
        Act(ActKind.opacity, [(0, 1), (0.35, 0.25), (0.7, 1), (1.05, 0.25), (1.4, 1), (1.7, 0)], period: _once),
      ],
      box: disc,
    ),
    const IllustrationLayer('cough/speaker_off.svg', move: Move.wipe(255, 321, start: 1.5), box: disc),
  ]);
}

// ---------------------------------------------------------------- sitting up straight, mask off

Illustration _coughSit(_Person who) {
  const figure = _Figure(160, 76, 0.92, headAt: Offset(2, -31));
  final name = who == _Person.woman ? 'sit_woman' : 'sit';
  // Bent forward at first, then sitting up as the arrow is drawn.
  final body = [
    figure.leanFrom(108, const [(0, 13), (0.3, 13), (1.1, -1.6), (1.5, 0)], period: _once),
    figure.breathe(108),
  ];
  final head = [
    ...body,
    figure.nod(const [(0, 16), (0.3, 16), (1.2, -3), (1.6, 0)], period: _once),
    figure.nod(const [(0, 0), (4, 0), (4.8, 3), (6.4, 3), (7.4, -2), (9.6, -2), (10.6, 0), (12, 0)]),
  ];
  return Illustration('cough_sit${who.suffix}', still: 10.8, [
    _part('${name}_lower', const [], const Rect.fromLTRB(12, 84, 348, 244)),
    _part('${name}_torso', body, figure.bodyBox(-32, -4, 54, 114)),
    _part('sit_seat', const [], figure.bodyBox(-44, 104, 56, 180)),
    if (who == _Person.woman)
      _part('sit_woman_tail', [
        ...head,
        figure.swing(const [(0, -24), (0.4, -24), (1.2, 10), (1.7, -6), (2.2, 2), (2.7, 0)], period: _once),
        figure.swing(const [(0, 0), (4.2, 0), (5.1, -3), (6.6, -2), (7.7, 3), (9.8, 1), (10.9, -1), (12, 0)]),
      ], figure.tail),
    _part('${name}_head', head, figure.headBox(-30, -46, 36, 42)),
    _part('${name}_lid', [
      ...head,
      figure.blink(const [2.3, 5.2, 5.6, 8.8]),
    ], figure.eye),
    _part('${name}_front', body, figure.bodyBox(-20, -4, 74, 100)),
    IllustrationLayer(
      'cough/sit_mask.svg',
      acts: [
        ...head,
        const Act(ActKind.moveX, [(1.3, 0), (2.1, 20)], period: _once),
        const Act(ActKind.moveY, [(1.3, 0), (1.6, 3), (2.3, 46)], period: _once),
        Act(ActKind.rotate, const [(1.3, 0), (2.3, 24)], period: _once, pivot: figure.head(24, 10)),
        const Act(ActKind.opacity, [(1.8, 1), (2.3, 0)], period: _once),
      ],
      box: const Rect.fromLTRB(152, 36, 200, 74),
    ),
    const IllustrationLayer(
      'cough/upright_arrow.svg',
      move: Move(start: 0.3, seconds: 0.8, wipeUp: (218, 58)),
      box: Rect.fromLTRB(70, 56, 110, 222),
    ),
    const IllustrationLayer(_tick, move: Move.popIn(_tickAt, start: 2.4), box: _tickBox),
  ]);
}

// ---------------------------------------------------------------- the quiet room

const _woman = _Figure(158, 124, 0.46);
const _friend = _Figure(202, 124, 0.46, flip: true);

/// Two people chatting; with [until] they stop talking after that many seconds.
List<IllustrationLayer> _chat({double? until}) {
  final period = until == null ? 6.0 : _once;
  final her = _woman.nod(
    until == null ? const [(0, 0), (0.6, 5), (1.2, 0), (1.9, 6), (2.8, 0), (6, 0)] : [(0, 0), (0.5, 5), (until, 0)],
    period: period,
  );
  final him = _friend.nod(
    until == null ? const [(0, 0), (2.9, 0), (3.6, 6), (4.3, 0), (5, 5), (6, 0)] : [(0, 0), (0.7, 4), (until, 0)],
    period: period,
  );
  return [
    _part('talk_woman_head', [her], _woman.skull),
    _part('talk_woman_lid', [
      her,
      _woman.blink(const [1.7, 4.4, 9.2]),
    ], _woman.eye),
    _part('talk_woman_mouth', [
      her,
      _woman.talk([(0.1, until ?? 2.8)], period: period),
    ], _woman.mouth),
    _part('talk_man_head', [him], _friend.skull),
    _part('talk_man_lid', [
      him,
      _friend.blink(const [2.6, 6.8, 7.2]),
    ], _friend.eye),
    _part('talk_man_mouth', [
      him,
      _friend.talk([if (until == null) (3.1, 5.7) else (0.3, until)], period: period),
    ], _friend.mouth),
  ];
}

const _slashBox = Rect.fromLTRB(27, 71, 105, 149);

Illustration _coughQuiet() => Illustration('cough_quiet', still: 11, [
  const IllustrationLayer('cough/quiet_room.svg', box: Rect.fromLTRB(16, 60, 344, 160)),
  const IllustrationLayer(
    'cough/fan_blades.svg',
    box: Rect.fromLTRB(40, 70, 92, 122),
    move: Move(seconds: 1.6, turns: -3, pivot: Offset(66, 96), curve: Curves.decelerate),
  ),
  ..._chat(until: 1.3),
  const IllustrationLayer(
    'cough/talk_bubbles.svg',
    box: Rect.fromLTRB(145, 68, 215, 104),
    move: Move(start: 1.2, seconds: 0.4, toOpacity: 0),
  ),
  const IllustrationLayer('common/slash.svg', box: _slashBox, move: Move.wipe(32, 100, start: 0.5)),
  const IllustrationLayer('common/slash.svg', box: _slashBox, offset: Offset(114, 0), move: Move.wipe(32, 100, start: 1.0)),
  const IllustrationLayer('common/slash.svg', box: _slashBox, offset: Offset(228, 0), move: Move.wipe(32, 100, start: 1.5)),
  const IllustrationLayer(_tick, offset: Offset(-120, 166), move: Move.popIn(_tickAt, start: 2.0), box: _tickBox),
]);

Illustration _noise() => Illustration('quality_noise', [
  const IllustrationLayer('cough/quiet_room.svg', box: Rect.fromLTRB(16, 60, 344, 160)),
  const IllustrationLayer(
    'cough/fan_blades.svg',
    box: Rect.fromLTRB(40, 70, 92, 122),
    loop: Loop(LoopKind.spin, pivot: Offset(66, 96), seconds: 0.75),
  ),
  ..._chat(),
  const IllustrationLayer(
    'cough/talk_bubbles.svg',
    box: Rect.fromLTRB(145, 68, 215, 104),
    loop: Loop(LoopKind.wobble, pivot: Offset(180, 84), amount: 4),
  ),
]);

// ---------------------------------------------------------------- hands

Illustration _writeId() => Illustration('finish_write_id', [
  const IllustrationLayer('scenes/write_id_base.svg'),
  const IllustrationLayer(
    'scenes/write_id_text.svg',
    move: Move.wipe(154, 220, start: 0.3, seconds: 1.6, curve: Curves.linear),
    box: Rect.fromLTRB(153, 83, 219, 105),
  ),
  IllustrationLayer(
    'scenes/write_id_hand.svg',
    acts: [
      // Up and down with each stroke, then the pen lifts off and the hand rests.
      Act(ActKind.moveY, [
        for (var i = 0; i < 9; i++) (0.3 + i * 0.2, i.isEven ? 0 : (i % 4 == 1 ? -6 : 5)),
        (2.4, -10),
        (2.8, -8),
      ], period: _once),
      const Act(ActKind.moveX, [(1.9, 0), (2.4, 9)], period: _once),
      const Act(ActKind.rotate, [(0, 0), (2, 1.2), (4, 0)], period: 4, pivot: Offset(340, 200)),
    ],
    move: const Move(start: 0.3, seconds: 1.6, from: Offset(-58, 0), curve: Curves.linear),
    box: const Rect.fromLTRB(205, 20, 456, 280),
  ),
]);

// ---------------------------------------------------------------- Home: a participant and a health worker talking

Illustration _homeStart() {
  const guest = _Figure(104, 74, 0.85, headAt: Offset(2, -31));
  const nurse = _Figure(262, 74, 0.85, flip: true, headAt: Offset(2, -31));

  final guestBody = [
    guest.leanFrom(108, const [(0, 0), (4.6, 0), (5.6, 2.4), (9, 2.4), (10.2, 0), (12, 0)]),
    guest.breathe(108),
  ];
  final guestHead = [
    ...guestBody,
    guest.nod(const [(0, 0), (3, 0), (3.4, 6), (3.8, 0), (4.2, 5), (4.7, 0), (6, -3), (7, 3), (8, -2), (9.2, 0), (12, 0)]),
  ];
  // The nurse asks, listens, nods, and looks down to note the answer on the phone.
  final nurseBody = [
    nurse.leanFrom(108, const [(0, 0), (0.8, 2), (3.4, 2), (4.6, 0), (12, 0)]),
    nurse.breathe(108, period: 6),
  ];
  final nurseHead = [
    ...nurseBody,
    nurse.nod(const [
      (0, 9),
      (0.5, -1),
      (1.4, 3),
      (2.4, -1),
      (3.6, 0),
      (6.4, 0),
      (6.8, 6),
      (7.2, 0),
      (7.6, 5),
      (8, 0),
      (8.8, 0),
      (9.6, 12),
      (11.6, 12),
      (12, 9), //
    ]),
  ];
  final plait = [
    ...nurseBody,
    nurse.nod(const [(0, 3), (0.7, -2), (1.6, 2), (2.7, 0), (6.6, 0), (7, 3), (7.8, 0), (9.9, 5), (11.6, 4), (12, 3)]),
  ];
  final typing = [
    ...nurseBody,
    const Act(ActKind.moveY, [
      (0, 0),
      (9.6, 0),
      (9.8, 1),
      (10, 0),
      (10.2, 1.2),
      (10.4, 0),
      (10.6, 1),
      (10.8, 0),
      (11, 1.2),
      (11.2, 0),
      (12, 0),
    ]),
  ];
  return Illustration('home_start', still: 5.2, [
    const IllustrationLayer('people/start_lower.svg'),
    _part('start_guest_torso', guestBody, guest.bodyBox(-32, -4, 54, 114)),
    _part('start_nurse_plait', plait, nurse.headBox(-34, -4, -6, 92)),
    _part('start_nurse_torso', nurseBody, nurse.bodyBox(-32, -4, 54, 114)),
    const IllustrationLayer('people/start_seats.svg', box: Rect.fromLTRB(50, 158, 320, 230)),
    _part('start_guest_tail', [
      ...guestHead,
      guest.swing(const [(0, 0), (3.1, 0), (3.6, -4), (4, 2), (4.5, -4), (5, 1), (6.3, 3), (7.3, -3), (8.3, 2), (9.5, 0), (12, 0)]),
    ], guest.tail),
    _part('start_guest_head', guestHead, guest.headBox(-30, -46, 36, 42)),
    _part('start_guest_lid', [
      ...guestHead,
      guest.blink(const [1.6, 4.9, 7.5, 7.9, 10.6]),
    ], guest.eye),
    _part('start_guest_mouth', [
      ...guestHead,
      guest.talk(const [(5.7, 8.7)]),
    ], guest.mouth),
    _part('start_guest_front', guestBody, guest.bodyBox(-20, -4, 74, 100)),
    _part('start_nurse_head', nurseHead, nurse.headBox(-29, -46, 36, 42)),
    _part('start_nurse_lid', [
      ...nurseHead,
      nurse.blink(const [0.4, 3.5, 6.2, 8.8, 11.7]),
    ], nurse.eye),
    _part('start_nurse_mouth', [
      ...nurseHead,
      nurse.talk(const [(0.8, 3.2)]),
    ], nurse.mouth),
    _part('start_nurse_front', typing, nurse.bodyBox(-20, -4, 68, 84)),
  ]);
}

// ---------------------------------------------------------------- setup: two health workers saying hello

Illustration _welcome() {
  const doctor = _Figure(120, 66, 0.73, headAt: Offset(2, -31));
  const nurse = _Figure(244, 66, 0.73, flip: true, headAt: Offset(2, -31));

  final doctorBody = [doctor.breathe(250, amount: 0.007)];
  final doctorHead = [
    ...doctorBody,
    doctor.nod(const [(0, 0), (0.6, -4), (3, -4), (3.8, 3), (6.2, 3), (6.8, -4), (9, -4), (10, 0), (12, 0)]),
  ];
  final nurseBody = [nurse.breathe(250, amount: 0.007, period: 6)];
  final nurseHead = [
    ...nurseBody,
    nurse.nod(const [(0, 8), (0.8, 8), (1.4, -4), (4, -4), (4.4, 3), (4.8, -3), (6, 0), (8.8, 0), (9.6, 9), (12, 8)]),
  ];
  return Illustration('setup_welcome', still: 5.6, [
    _part('welcome_doctor_body', doctorBody, const Rect.fromLTRB(0, 60, 360, 260)),
    _part('welcome_doctor_head', doctorHead, doctor.skull),
    _part('welcome_doctor_lid', [
      ...doctorHead,
      doctor.blink(const [1.9, 4.2, 4.6, 8.2, 10.9]),
    ], doctor.eye),
    _part('welcome_doctor_front', doctorBody, doctor.bodyBox(-16, -4, 26, 72)),
    _part('welcome_doctor_forearm', [
      ...doctorBody,
      Act(ActKind.rotate, const [
        (0, 0), (0.4, -16), (0.75, 12), (1.1, -16), (1.45, 12), (1.8, -16), (2.15, 12), (2.7, 0), //
        (6.4, 0), (6.8, -16), (7.15, 12), (7.5, -16), (7.85, 12), (8.4, 0), (12, 0),
      ], pivot: doctor.body(34, 30)),
    ], doctor.bodyBox(24, -56, 82, 40)),
    _part('welcome_doctor_arm', doctorBody, doctor.bodyBox(-20, -4, 46, 42)),
    _part('welcome_nurse_plait', [
      ...nurseBody,
      nurse.nod(const [(0, 3), (1, 3), (1.8, -2), (4.6, 0), (9.8, 3), (12, 3)]),
    ], nurse.headBox(-34, -4, -6, 92)),
    _part('welcome_nurse_body', nurseBody, nurse.bodyBox(-34, -4, 34, 256)),
    _part('welcome_nurse_head', nurseHead, nurse.headBox(-29, -46, 36, 42)),
    _part('welcome_nurse_lid', [
      ...nurseHead,
      nurse.blink(const [1.3, 3.8, 6.9, 7.3, 10.2]),
    ], nurse.eye),
    _part('welcome_nurse_front', nurseBody, nurse.bodyBox(-20, -4, 62, 74)),
  ]);
}
