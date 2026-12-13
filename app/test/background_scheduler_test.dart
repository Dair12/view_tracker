import 'package:flutter_test/flutter_test.dart';
import 'package:view_tracker/background/background_scheduler.dart';
import 'package:workmanager/workmanager.dart';

void main() {
  test(
    'Disabling refresh cancels both periodic and queued manual jobs',
    () async {
      final workmanager = _RecordingWorkmanager();

      await WorkmanagerScheduler(workmanager).cancelDailySync();

      expect(workmanager.cancelled, ['daily-sync', 'daily-sync-now']);
    },
  );
}

class _RecordingWorkmanager implements Workmanager {
  final cancelled = <String>[];

  @override
  Future<void> cancelByUniqueName(String uniqueName) async {
    cancelled.add(uniqueName);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
