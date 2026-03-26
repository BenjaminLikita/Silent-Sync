import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/schedule_checker.dart';
import '../providers/schedule_provider.dart';
import '../app_theme.dart';

class CountdownTimer extends ConsumerStatefulWidget {
  const CountdownTimer({super.key});

  @override
  ConsumerState<CountdownTimer> createState() => _CountdownTimerState();
}

class _CountdownTimerState extends ConsumerState<CountdownTimer> {
  Timer? _timer;
  Duration? _remaining;

  @override
  void initState() {
    super.initState();
    _tick();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  void _tick() {
    final blocks = ref.read(scheduleProvider).valueOrNull ?? [];
    final dur = ScheduleChecker.timeUntilNextEvent(blocks: blocks);
    if (mounted) setState(() => _remaining = dur);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_remaining == null) {
      return const Text(
        'No upcoming blocks today',
        style: TextStyle(color: AppColors.slate, fontSize: 13),
      );
    }

    final h = _remaining!.inHours;
    final m = _remaining!.inMinutes.remainder(60);
    final s = _remaining!.inSeconds.remainder(60);

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _Segment(value: h, label: 'hr'),
        const _Colon(),
        _Segment(value: m, label: 'min'),
        const _Colon(),
        _Segment(value: s, label: 'sec'),
      ],
    );
  }
}

class _Segment extends StatelessWidget {
  final int value;
  final String label;
  const _Segment({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          value.toString().padLeft(2, '0'),
          style: const TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.w800,
            color: Colors.white,
            fontFeatures: [FontFeature.tabularFigures()],
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            fontSize: 10,
            color: AppColors.slate,
            letterSpacing: 0.5,
          ),
        ),
      ],
    );
  }
}

class _Colon extends StatelessWidget {
  const _Colon();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 4),
      child: Text(
        ':',
        style: TextStyle(
          fontSize: 28,
          fontWeight: FontWeight.w700,
          color: AppColors.slate,
        ),
      ),
    );
  }
}
