import 'package:permission_handler/permission_handler.dart';
import 'package:sound_mode/sound_mode.dart';
import 'package:sound_mode/utils/ringer_mode_statuses.dart';

/// Manages Android ringer mode (silent / normal).
abstract class SoundService {
  static Future<void> setSilent() async {
    if (!await hasDndPermission()) return;
    try {
      await SoundMode.setSoundMode(RingerModeStatus.silent);
    } catch (_) {}
  }

  static Future<void> setNormal() async {
    if (!await hasDndPermission()) return;
    try {
      await SoundMode.setSoundMode(RingerModeStatus.normal);
    } catch (_) {}
  }

  static Future<RingerModeStatus> currentMode() async {
    try {
      return await SoundMode.ringerModeStatus;
    } catch (_) {
      return RingerModeStatus.unknown;
    }
  }

  static Future<bool> requestPermission() async {
    final status = await Permission.accessNotificationPolicy.status;
    if (status.isGranted) return true;
    final result = await Permission.accessNotificationPolicy.request();
    return result.isGranted;
  }

  static Future<bool> hasDndPermission() async {
    final status = await Permission.accessNotificationPolicy.status;
    return status.isGranted;
  }
}
