import 'package:ai4tb_collect/core/ui/motion.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/motion_off.dart';

Widget _wrap(Widget child) => MaterialApp(home: Scaffold(body: SingleChildScrollView(child: child)));

void main() {
  testWidgets('with animations off everything is in its end state at once', (t) async {
    turnOffAnimations(t);
    await t.pumpWidget(_wrap(Column(
      children: [
        const Rise(index: 5, child: Text('risen')),
        const Breathe(child: Text('breathing')),
        const DrawTick(),
        const CountUp(value: 37),
        const Reveal(visible: true, child: Text('open')),
        const Reveal(visible: false, child: Text('closed')),
      ],
    )));
    expect(t.hasRunningAnimations, isFalse);
    expect(t.widget<Opacity>(find.ancestor(of: find.text('risen'), matching: find.byType(Opacity))).opacity, 1);
    expect(find.text('37'), findsOneWidget);
    expect(find.text('open'), findsOneWidget);
    expect(find.text('closed'), findsNothing);
  });

  testWidgets('with animations on, movements play and finish; the breathing ring keeps going', (t) async {
    await t.pumpWidget(_wrap(const Column(children: [Rise(child: Text('risen')), CountUp(value: 37)])));
    expect(t.widget<Opacity>(find.ancestor(of: find.text('risen'), matching: find.byType(Opacity))).opacity, lessThan(1));
    await t.pumpAndSettle();
    expect(t.widget<Opacity>(find.ancestor(of: find.text('risen'), matching: find.byType(Opacity))).opacity, 1);
    expect(find.text('37'), findsOneWidget);

    await t.pumpWidget(_wrap(const Breathe(child: Text('breathing'))));
    await t.pump(const Duration(seconds: 5));
    expect(t.hasRunningAnimations, isTrue);
    await t.pumpWidget(_wrap(const Breathe(active: false, child: Text('breathing'))));
    await t.pump();
    expect(t.hasRunningAnimations, isFalse);
  });

  testWidgets('a follow-up opens and closes, and is gone from the screen when closed', (t) async {
    Widget reveal(bool visible) => _wrap(Reveal(visible: visible, child: const Text('follow-up')));
    await t.pumpWidget(reveal(false));
    expect(find.text('follow-up'), findsNothing);
    await t.pumpWidget(reveal(true));
    await t.pumpAndSettle();
    expect(find.text('follow-up'), findsOneWidget);
    await t.pumpWidget(reveal(false));
    await t.pumpAndSettle();
    expect(find.text('follow-up'), findsNothing);
  });

  testWidgets('shake, pop and glow play when their trigger changes', (t) async {
    Widget demo(int n) => _wrap(Column(
      children: [
        Shake(trigger: n, child: const Text('pin')),
        Pop(trigger: n, child: const Text('answer')),
        Glow(trigger: n, child: const Text('missing')),
      ],
    ));
    await t.pumpWidget(demo(0));
    expect(t.hasRunningAnimations, isFalse);
    await t.pumpWidget(demo(1));
    await t.pump(const Duration(milliseconds: 100));
    expect(t.hasRunningAnimations, isTrue);
    await t.pumpAndSettle();
    expect(t.hasRunningAnimations, isFalse);
  });
}
