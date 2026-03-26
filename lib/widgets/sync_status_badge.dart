import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/sync_status_provider.dart';
import '../services/schedule_checker.dart';
import '../app_theme.dart';

class SyncStatusBadge extends ConsumerWidget {
  const SyncStatusBadge({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statusAsync = ref.watch(syncStatusProvider);

    return statusAsync.when(
      loading: () => const _Badge(
        label: 'Checking…',
        icon: Icons.sync,
        color: AppColors.slate,
        pulse: true,
      ),
      error: (_, __) => const _Badge(
        label: 'Error',
        icon: Icons.error_outline,
        color: AppColors.error,
        pulse: false,
      ),
      data: (status) {
        switch (status) {
          case SyncStatus.synced:
            return _Badge(
              label: '🔕  Silenced',
              iconWidget: Image.asset('assets/icon/logo.png', height: 18),
              color: AppColors.mint,
              pulse: true,
            );
          case SyncStatus.active:
            return _Badge(
              label: '🔔  Phone Active',
              iconWidget: Image.asset(
                'assets/icon/logo.png',
                height: 18,
                color: AppColors.indigoLight,
                colorBlendMode: BlendMode.srcIn,
              ),
              color: AppColors.indigoLight,
              pulse: false,
            );
          case SyncStatus.manualOverride:
            return const _Badge(
              label: '👆  Override',
              icon: Icons.back_hand_outlined,
              color: AppColors.warning,
              pulse: true,
            );
        }
      },
    );
  }
}

class _Badge extends StatefulWidget {
  final String label;
  final IconData? icon;
  final Widget? iconWidget;
  final Color color;
  final bool pulse;

  const _Badge({
    required this.label,
    this.icon,
    this.iconWidget,
    required this.color,
    required this.pulse,
  });

  @override
  State<_Badge> createState() => _BadgeState();
}

class _BadgeState extends State<_Badge> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _opacity;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _opacity = Tween<double>(begin: 0.4, end: 1.0).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut),
    );
    if (widget.pulse) _ctrl.repeat(reverse: true);
  }

  @override
  void didUpdateWidget(_Badge old) {
    super.didUpdateWidget(old);
    if (widget.pulse && !_ctrl.isAnimating) {
      _ctrl.repeat(reverse: true);
    } else if (!widget.pulse && _ctrl.isAnimating) {
      _ctrl.stop();
      _ctrl.value = 1.0;
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _opacity,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          color: widget.color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(50),
          border: Border.all(color: widget.color.withValues(alpha: 0.5)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (widget.iconWidget != null)
              widget.iconWidget!
            else if (widget.icon != null)
              Icon(widget.icon, color: widget.color, size: 18),
            const SizedBox(width: 8),
            Text(
              widget.label,
              style: TextStyle(
                color: widget.color,
                fontWeight: FontWeight.w700,
                fontSize: 14,
                letterSpacing: 0.3,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
