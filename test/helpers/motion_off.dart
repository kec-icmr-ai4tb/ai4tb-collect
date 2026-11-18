import 'package:flutter_test/flutter_test.dart';

/// Runs the test as if Android's "Remove animations" setting were on, so the
/// app's movements jump to their end state and looping ones never start
/// (otherwise pumpAndSettle would wait for them forever).
void turnOffAnimations(WidgetTester t) {
  t.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(disableAnimations: true);
  addTearDown(t.platformDispatcher.clearAccessibilityFeaturesTestValue);
}
