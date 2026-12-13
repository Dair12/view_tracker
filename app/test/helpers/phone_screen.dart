import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Gives the test a phone-sized screen (412 x 915 dp, a Pixel in portrait).
///
/// The default test screen is 800 dp wide, where lists show movie details
/// beside them instead of opening a page. Tests about phone navigation
/// call this first.
void usePhoneScreen(WidgetTester tester) {
  tester.view.physicalSize = const Size(412, 915);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}
