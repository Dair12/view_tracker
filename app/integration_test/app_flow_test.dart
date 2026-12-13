import 'package:integration_test/integration_test.dart';

import '../test/app_flow_test.dart' as app_flow;

/// Runs the app walk-through from `test/app_flow_test.dart` on a real
/// phone or emulator:
///
///     flutter test integration_test
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  app_flow.main();
}
