import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:workmanager/workmanager.dart';
import '../models/focus_block.dart';
import '../services/schedule_checker.dart';
import '../services/sound_service.dart';
import '../services/notification_service.dart';

const kScheduleCheckTask = 'com.silentysnc.scheduleCheck';
const kScheduleCheckTaskUnique = 'silentSyncPeriodicCheck';
const _kLocalKey = 'focus_blocks_local';

@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    if (task == kScheduleCheckTask) {
      await _runScheduleCheck();
    }
    return Future.value(true);
  });
}

Future<void> _runScheduleCheck() async {
  try {
    debugPrint('[BackgroundWorker] Starting periodic check...');

    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_kLocalKey);
    if (raw == null) {
      debugPrint('[BackgroundWorker] No local blocks found. Skipping.');
      return;
    }

    List<FocusBlock> blocks = [];
    try {
      final List decoded = jsonDecode(raw) as List;
      blocks = decoded
          .map((e) => FocusBlock.fromJson(e as Map<String, dynamic>))
          .toList();
      debugPrint('[BackgroundWorker] Loaded ${blocks.length} blocks.');
    } catch (e) {
      debugPrint('[BackgroundWorker] Decode error: $e');
      return;
    }

    final override_ = prefs.getBool('manual_override') ?? false;

    final status = ScheduleChecker.check(
      blocks: blocks,
      manualOverride: override_,
    );
    debugPrint('[BackgroundWorker] Current Status: $status');

    switch (status) {
      case SyncStatus.synced:
        debugPrint('[BackgroundWorker] Attempting to SILENCE...');
        await SoundService.setSilent();
        break;
      case SyncStatus.active:
      case SyncStatus.manualOverride:
        debugPrint('[BackgroundWorker] Attempting to RESTORE NORMAL...');
        await SoundService.setNormal();
        break;
    }

    final activeBlock = ScheduleChecker.getActiveBlock(blocks: blocks);
    if (activeBlock != null && status == SyncStatus.synced) {
      try {
        debugPrint('[BackgroundWorker] Showing focus notification...');
        await NotificationService.initialize();
        await NotificationService.showSyncNotification(
          title: '🔕 Focus Mode Active',
          body:
              '${activeBlock.title} — Phone silenced until ${FocusBlock.formatTime(activeBlock.endTime)}',
        );
      } catch (e) {
        debugPrint('[BackgroundWorker] Notification error: $e');
      }
    }

    debugPrint('[BackgroundWorker] Task completed successfully.');
  } catch (e) {
    debugPrint('[BackgroundWorker] CRITICAL ERROR: $e');
  }
}

Future<void> registerBackgroundWorker() async {
  await Workmanager().initialize(callbackDispatcher);

  await Workmanager().registerPeriodicTask(
    kScheduleCheckTaskUnique,
    kScheduleCheckTask,
    // Android minimum is 15 minutes
    frequency: const Duration(minutes: 15),
    constraints: Constraints(
      networkType: NetworkType.notRequired,
      requiresBatteryNotLow: false,
      requiresCharging: false,
      requiresDeviceIdle: false,
      requiresStorageNotLow: false,
    ),
    existingWorkPolicy: ExistingPeriodicWorkPolicy.update,
  );
}
