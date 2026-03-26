import '../models/focus_block.dart';

/// Describes the current sync state.
enum SyncStatus {
  /// A focus block is active right now → phone should be silenced.
  synced,

  /// No focus block active → phone can ring normally.
  active,

  /// User manually overrode the schedule.
  manualOverride,
}

abstract class ScheduleChecker {
  /// Returns the current [SyncStatus] based on [blocks] and optional override.
  static SyncStatus check({
    required List<FocusBlock> blocks,
    required bool manualOverride,
  }) {
    if (manualOverride) return SyncStatus.manualOverride;
    final active = getActiveBlock(blocks: blocks);
    return active != null ? SyncStatus.synced : SyncStatus.active;
  }

  /// Returns the [FocusBlock] that is currently active, or null.
  static FocusBlock? getActiveBlock({required List<FocusBlock> blocks}) {
    final now = DateTime.now();
    final weekday = now.weekday; // 1=Mon … 7=Sun
    final nowMin = now.hour * 60 + now.minute;

    for (final block in blocks) {
      if (!block.daysOfWeek.contains(weekday)) continue;
      final startMin = block.startTime.hour * 60 + block.startTime.minute;
      final endMin = block.endTime.hour * 60 + block.endTime.minute;
      if (nowMin >= startMin && nowMin < endMin) return block;
    }
    return null;
  }

  /// Returns the minutes until the next event (start or end of a block).
  /// Returns null if there are no upcoming events today.
  static Duration? timeUntilNextEvent({required List<FocusBlock> blocks}) {
    final now = DateTime.now();
    final weekday = now.weekday;
    final nowMin = now.hour * 60 + now.minute;

    int? minDiff;
    for (final block in blocks) {
      if (!block.daysOfWeek.contains(weekday)) continue;
      final startMin = block.startTime.hour * 60 + block.startTime.minute;
      final endMin = block.endTime.hour * 60 + block.endTime.minute;

      if (startMin > nowMin) {
        final diff = startMin - nowMin;
        if (minDiff == null || diff < minDiff) minDiff = diff;
      }
      if (endMin > nowMin) {
        final diff = endMin - nowMin;
        if (minDiff == null || diff < minDiff) minDiff = diff;
      }
    }
    return minDiff != null ? Duration(minutes: minDiff) : null;
  }
}
