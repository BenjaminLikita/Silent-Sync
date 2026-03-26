import 'package:flutter/material.dart';

/// Represents a recurring weekly focus block (class/study session).
class FocusBlock {
  final String? id;
  final String title;
  final TimeOfDay startTime;
  final TimeOfDay endTime;
  final List<int> daysOfWeek; // 1=Mon, 7=Sun

  const FocusBlock({
    this.id,
    required this.title,
    required this.startTime,
    required this.endTime,
    required this.daysOfWeek,
  });

  // ── Supabase / JSON serialisation ───────────────────────────────────────────

  factory FocusBlock.fromJson(Map<String, dynamic> json) {
    return FocusBlock(
      id: json['id'] as String?,
      title: json['title'] as String,
      startTime: TimeOfDay(
        hour: json['start_hour'] as int,
        minute: json['start_minute'] as int,
      ),
      endTime: TimeOfDay(
        hour: json['end_hour'] as int,
        minute: json['end_minute'] as int,
      ),
      daysOfWeek: List<int>.from(json['days_of_week'] as List),
    );
  }

  Map<String, dynamic> toJson() => {
        if (id != null) 'id': id,
        'title': title,
        'start_hour': startTime.hour,
        'start_minute': startTime.minute,
        'end_hour': endTime.hour,
        'end_minute': endTime.minute,
        'days_of_week': daysOfWeek,
      };

  FocusBlock copyWith({
    String? id,
    String? title,
    TimeOfDay? startTime,
    TimeOfDay? endTime,
    List<int>? daysOfWeek,
  }) =>
      FocusBlock(
        id: id ?? this.id,
        title: title ?? this.title,
        startTime: startTime ?? this.startTime,
        endTime: endTime ?? this.endTime,
        daysOfWeek: daysOfWeek ?? this.daysOfWeek,
      );

  // ── Helpers ─────────────────────────────────────────────────────────────────

  /// Formats a [TimeOfDay] as "HH:MM".
  static String formatTime(TimeOfDay t) {
    final h = t.hour.toString().padLeft(2, '0');
    final m = t.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  String get formattedRange =>
      '${formatTime(startTime)} – ${formatTime(endTime)}';

  @override
  String toString() => 'FocusBlock($title $formattedRange days=$daysOfWeek)';
}

/// Static helpers for day-of-week naming (ISO: 1=Mon … 7=Sun).
class WeekDay {
  static const _short = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  static const _full = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  static String shortName(int day) => _short[day - 1];
  static String fullName(int day) => _full[day - 1];
}
