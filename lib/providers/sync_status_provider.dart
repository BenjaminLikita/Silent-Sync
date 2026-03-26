import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/schedule_checker.dart';
import '../services/sound_service.dart';
import '../services/notification_service.dart';
import '../models/focus_block.dart';
import 'schedule_provider.dart';

const _kOverrideKey = 'manual_override';

/// Whether the user has manually overridden the schedule.
final manualOverrideProvider = StateNotifierProvider<_OverrideNotifier, bool>(
  (ref) => _OverrideNotifier(),
);

class _OverrideNotifier extends StateNotifier<bool> {
  _OverrideNotifier() : super(false) {
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    state = prefs.getBool(_kOverrideKey) ?? false;
  }

  Future<void> toggle() async {
    final prefs = await SharedPreferences.getInstance();
    state = !state;
    await prefs.setBool(_kOverrideKey, state);
  }

  Future<void> set(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    state = value;
    await prefs.setBool(_kOverrideKey, value);
  }
}

/// Polls every 30 s and returns the current [SyncStatus].
/// Also applies sound mode and shows notification as a side-effect.
final syncStatusProvider = StreamProvider<SyncStatus>((ref) {
  final overrideAsync = ref.watch(manualOverrideProvider);
  final blocksAsync = ref.watch(scheduleProvider);

  return Stream.periodic(const Duration(seconds: 30), (_) => 0)
      .startWith(0)
      .asyncMap((_) async {
    try {
      final blocks = blocksAsync.valueOrNull ?? <FocusBlock>[];
      final status = ScheduleChecker.check(
        blocks: blocks,
        manualOverride: overrideAsync,
      );

      // Apply sound mode (catch individual failures to avoid breaking the whole stream)
      try {
        if (status == SyncStatus.synced) {
          await SoundService.setSilent();
        } else {
          await SoundService.setNormal();
        }
      } catch (e) {
        debugPrint('SoundService error in provider: $e');
      }

      // Update notification (catch individual failures)
      try {
        switch (status) {
          case SyncStatus.synced:
            final active = ScheduleChecker.getActiveBlock(blocks: blocks);
            if (active != null) {
              await NotificationService.showSyncNotification(
                title: '🔕 Focus Mode Active',
                body:
                    '${active.title} — silenced until ${FocusBlock.formatTime(active.endTime)}',
              );
            }
            break;
          case SyncStatus.active:
            await NotificationService.showSyncNotification(
              title: '🔔 Phone Active',
              body: 'No focus block right now.',
            );
            break;
          case SyncStatus.manualOverride:
            await NotificationService.showSyncNotification(
              title: '👆 Manual Override',
              body: 'Schedule paused — tap to return to auto.',
            );
            break;
        }
      } catch (e) {
        debugPrint('NotificationService error in provider: $e');
      }

      return status;
    } catch (e) {
      debugPrint('Critical error in syncStatusProvider: $e');
      return SyncStatus.active; // Safe fallback
    }
  });
});

// Extension to make Stream.startWith available without rxdart.
extension _StartWith<T> on Stream<T> {
  Stream<T> startWith(T value) async* {
    yield value;
    yield* this;
  }
}
