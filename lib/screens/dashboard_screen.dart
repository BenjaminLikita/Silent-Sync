import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../app_theme.dart';
import '../providers/sync_status_provider.dart';
import '../providers/schedule_provider.dart';
import '../services/supabase_service.dart';
import '../services/schedule_checker.dart';
import '../widgets/sync_status_badge.dart';
import '../widgets/countdown_timer.dart';
import 'schedule_screen.dart';
import 'login_screen.dart';
import '../services/error_utils.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surfaceCard,
        title: const Text(
          'Sign Out',
          style: TextStyle(fontSize: 20),
        ),
        content: const Text('Are you sure you want to sign out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child:
                const Text('Cancel', style: TextStyle(color: AppColors.slate)),
          ),
          TextButton(
            onPressed: () async {
              Navigator.of(ctx).pop();
              await SupabaseService.signOut();
              if (context.mounted) {
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                  (_) => false,
                );
              }
            },
            child: const Text('Sign Out',
                style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final override = ref.watch(manualOverrideProvider);
    final blocksAsync = ref.watch(scheduleProvider);

    final activeBlock = blocksAsync.valueOrNull != null
        ? ScheduleChecker.getActiveBlock(blocks: blocksAsync.value!)
        : null;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF0D1B2A), Color(0xFF1A2744), Color(0xFF0D1B2A)],
          ),
        ),
        child: SafeArea(
          child: CustomScrollView(
            slivers: [
              SliverAppBar(
                pinned: false,
                backgroundColor: Colors.transparent,
                title: Row(
                  children: [
                    Image.asset(
                      'assets/icon/logo.png',
                      height: 24,
                      errorBuilder: (_, __, ___) => const Icon(
                        Icons.volume_off_rounded,
                        color: AppColors.mint,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      'Silent Sync',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                  ],
                ),
                actions: [
                  IconButton(
                    icon: const Icon(Icons.calendar_month_outlined, size: 22),
                    tooltip: 'Schedule',
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const ScheduleScreen(),
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.logout_rounded, size: 22),
                    tooltip: 'Sign out',
                    onPressed: () => _showLogoutDialog(context),
                  ),
                ],
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 40),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(child: _StatusCard(activeBlock: activeBlock)),
                      const SizedBox(height: 28),

                      const _Section(
                        title: 'Next Event',
                        child: Center(child: CountdownTimer()),
                      ),
                      const SizedBox(height: 24),

                      _Section(
                        title: 'Manual Override',
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                override
                                    ? 'Schedule paused – you are in control'
                                    : 'Let the schedule manage your ringer',
                                style: const TextStyle(
                                  color: AppColors.slate,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                            Switch(
                              value: override,
                              onChanged: (_) => ref
                                  .read(manualOverrideProvider.notifier)
                                  .toggle(),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Container(
                      //   padding: const EdgeInsets.all(12),
                      //   decoration: BoxDecoration(
                      //     color: Colors.white.withValues(alpha: 0.05),
                      //     borderRadius: BorderRadius.circular(12),
                      //   ),
                      //   child: Row(
                      //     children: [
                      //       const Icon(Icons.info_outline_rounded,
                      //           color: AppColors.mint, size: 18),
                      //       const SizedBox(width: 12),
                      //       Expanded(
                      //         child: Text(
                      //           'Note: Android checks your schedule every 15 minutes in the background. For 100% reliability while locked, please disable "Battery Optimization" for Silent Sync in your phone settings.',
                      //           style: TextStyle(
                      //             color: AppColors.slate.withValues(alpha: 0.8),
                      //             fontSize: 11,
                      //             height: 1.4,
                      //           ),
                      //         ),
                      //       ),
                      //     ],
                      //   ),
                      // ),
                      const SizedBox(height: 24),

                      _Section(
                        title: 'Today\'s Blocks',
                        child: blocksAsync.when(
                          loading: () => const Center(
                            child: CircularProgressIndicator(
                              color: AppColors.mint,
                              strokeWidth: 2,
                            ),
                          ),
                          error: (e, _) => Text(
                            ErrorUtils.getReadableErrorMessage(e),
                            style: const TextStyle(color: AppColors.error),
                          ),
                          data: (blocks) {
                            final today = DateTime.now().weekday;
                            final todayBlocks = blocks
                                .where((b) => b.daysOfWeek.contains(today))
                                .toList()
                              ..sort((a, b) =>
                                  (a.startTime.hour * 60 + a.startTime.minute) -
                                  (b.startTime.hour * 60 + b.startTime.minute));

                            if (todayBlocks.isEmpty) {
                              return const Padding(
                                padding: EdgeInsets.symmetric(vertical: 12),
                                child: Text(
                                  'No focus blocks today — enjoy the quiet!',
                                  style: TextStyle(color: AppColors.slate),
                                ),
                              );
                            }
                            return Column(
                              children: todayBlocks
                                  .map((b) => Padding(
                                        padding:
                                            const EdgeInsets.only(bottom: 8),
                                        child: _MiniBlockTile(block: b),
                                      ))
                                  .toList(),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 32),

                      // ── Schedule CTA ─────────────────────────────────────
                      OutlinedButton.icon(
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const ScheduleScreen(),
                          ),
                        ),
                        icon: const Icon(Icons.edit_calendar_outlined,
                            size: 18, color: AppColors.mint),
                        label: const Text(
                          'Manage Schedule',
                          style: TextStyle(color: AppColors.mint),
                        ),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(double.infinity, 52),
                          side:
                              const BorderSide(color: AppColors.mint, width: 1),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusCard extends ConsumerWidget {
  final dynamic activeBlock;
  const _StatusCard({this.activeBlock});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF263352)),
        boxShadow: [
          BoxShadow(
            color: AppColors.mint.withValues(alpha: 0.05),
            blurRadius: 30,
            spreadRadius: 5,
          ),
        ],
      ),
      child: Column(
        children: [
          const SyncStatusBadge(),
          if (activeBlock != null) ...[
            const SizedBox(height: 12),
            Text(
              activeBlock.title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              activeBlock.formattedRange,
              style: const TextStyle(color: AppColors.slate, fontSize: 13),
            ),
          ],
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  final String title;
  final Widget child;
  const _Section({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title.toUpperCase(),
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: AppColors.mint,
                letterSpacing: 1.2,
              ),
        ),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surfaceCard,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFF263352)),
          ),
          child: child,
        ),
      ],
    );
  }
}

class _MiniBlockTile extends StatelessWidget {
  final dynamic block;
  const _MiniBlockTile({required this.block});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
            width: 3,
            height: 35,
            decoration: BoxDecoration(
              color: AppColors.mint,
              borderRadius: BorderRadius.circular(8),
            )),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                block.title,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
              Text(
                block.formattedRange,
                style: const TextStyle(color: AppColors.slate, fontSize: 11),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
