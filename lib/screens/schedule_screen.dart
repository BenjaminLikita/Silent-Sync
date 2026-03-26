import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../app_theme.dart';
import '../models/focus_block.dart';
import '../providers/schedule_provider.dart';
import '../widgets/day_timeline.dart';
import '../widgets/focus_block_card.dart';
import '../services/error_utils.dart';
import 'add_focus_block_screen.dart';

class ScheduleScreen extends ConsumerStatefulWidget {
  const ScheduleScreen({super.key});

  @override
  ConsumerState<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends ConsumerState<ScheduleScreen> {
  int _selectedDay = DateTime.now().weekday;

  @override
  Widget build(BuildContext context) {
    final blocksAsync = ref.watch(scheduleProvider);

    return Scaffold(
      backgroundColor: AppColors.surfaceDark,
      appBar: AppBar(
        title: const Text('Schedule'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded, size: 22),
            tooltip: 'Refresh',
            onPressed: () => ref.read(scheduleProvider.notifier).refresh(),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => AddFocusBlockScreen(initialDay: _selectedDay),
          ),
        ),
        backgroundColor: AppColors.indigoPrimary,
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: const Text(
          'Add Block',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        ),
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),
            DayTimeline(
              selectedDay: _selectedDay,
              onDaySelected: (d) => setState(() => _selectedDay = d),
            ),
            const SizedBox(height: 8),
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    WeekDay.fullName(_selectedDay),
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                  ),
                  blocksAsync.when(
                    loading: () => const SizedBox(),
                    error: (_, __) => const SizedBox(),
                    data: (blocks) {
                      final count = blocks
                          .where((b) => b.daysOfWeek.contains(_selectedDay))
                          .length;
                      return Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 3),
                        decoration: BoxDecoration(
                          color: AppColors.indigoPrimary.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '$count block${count == 1 ? '' : 's'}',
                          style: const TextStyle(
                            color: AppColors.indigoLight,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
            Expanded(
              child: blocksAsync.when(
                loading: () => const Center(
                  child: CircularProgressIndicator(
                    color: AppColors.mint,
                    strokeWidth: 2,
                  ),
                ),
                error: (e, _) => Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 40),
                    child: Text(
                      ErrorUtils.getReadableErrorMessage(e),
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: AppColors.error),
                    ),
                  ),
                ),
                data: (blocks) {
                  final dayBlocks = blocks
                      .where((b) => b.daysOfWeek.contains(_selectedDay))
                      .toList()
                    ..sort((a, b) =>
                        (a.startTime.hour * 60 + a.startTime.minute) -
                        (b.startTime.hour * 60 + b.startTime.minute));

                  if (dayBlocks.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.event_available_outlined,
                            color: AppColors.slate,
                            size: 48,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'No blocks on ${WeekDay.fullName(_selectedDay)}',
                            style: const TextStyle(
                              color: AppColors.slate,
                              fontSize: 15,
                            ),
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            'Tap + Add Block to get started',
                            style: TextStyle(
                              color: AppColors.slate,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
                    itemCount: dayBlocks.length,
                    itemBuilder: (context, i) {
                      final block = dayBlocks[i];
                      return FocusBlockCard(
                        block: block,
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => AddFocusBlockScreen(
                              existingBlock: block,
                              initialDay: _selectedDay,
                            ),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
