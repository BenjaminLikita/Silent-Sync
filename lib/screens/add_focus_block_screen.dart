import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../app_theme.dart';
import '../models/focus_block.dart';
import '../providers/schedule_provider.dart';

class AddFocusBlockScreen extends ConsumerStatefulWidget {
  final FocusBlock? existingBlock;
  final int initialDay;

  const AddFocusBlockScreen({
    super.key,
    this.existingBlock,
    this.initialDay = 1,
  });

  @override
  ConsumerState<AddFocusBlockScreen> createState() =>
      _AddFocusBlockScreenState();
}

class _AddFocusBlockScreenState extends ConsumerState<AddFocusBlockScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleCtrl;
  late TimeOfDay _startTime;
  late TimeOfDay _endTime;
  late List<int> _selectedDays;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final b = widget.existingBlock;
    _titleCtrl = TextEditingController(text: b?.title ?? '');
    _startTime = b?.startTime ?? const TimeOfDay(hour: 9, minute: 0);
    _endTime = b?.endTime ?? const TimeOfDay(hour: 10, minute: 0);
    _selectedDays = b?.daysOfWeek.toList() ?? [widget.initialDay];
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickTime({required bool isStart}) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: isStart ? _startTime : _endTime,
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.dark(
            primary: AppColors.mint,
            surface: AppColors.surfaceCard,
            onSurface: Colors.white,
          ),
        ),
        child: child!,
      ),
    );
    if (picked == null) return;
    setState(() {
      if (isStart) {
        _startTime = picked;
        // Auto-advance end time by 1h if end <= start
        final startMin = picked.hour * 60 + picked.minute;
        final endMin = _endTime.hour * 60 + _endTime.minute;
        if (endMin <= startMin) {
          final newEnd = startMin + 60;
          _endTime = TimeOfDay(
            hour: (newEnd ~/ 60).clamp(0, 23),
            minute: newEnd % 60,
          );
        }
      } else {
        _endTime = picked;
      }
    });
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedDays.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Select at least one day')));
      return;
    }

    final startMin = _startTime.hour * 60 + _startTime.minute;
    final endMin = _endTime.hour * 60 + _endTime.minute;
    if (endMin <= startMin) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('End time must be after start time')),
      );
      return;
    }

    setState(() => _isSaving = true);

    final block = FocusBlock(
      id: widget.existingBlock?.id,
      title: _titleCtrl.text.trim(),
      startTime: _startTime,
      endTime: _endTime,
      daysOfWeek: List.from(_selectedDays),
    );

    if (widget.existingBlock != null) {
      await ref.read(scheduleProvider.notifier).updateBlock(block);
    } else {
      await ref.read(scheduleProvider.notifier).addBlock(block);
    }

    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.existingBlock != null;

    return Scaffold(
      backgroundColor: AppColors.surfaceDark,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: Text(
          isEditing ? 'Edit Focus Block' : 'New Focus Block',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          onPressed: () => Navigator.of(context).pop(),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: TextButton(
              onPressed: _isSaving ? null : _save,
              child: _isSaving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.mint,
                      ),
                    )
                  : const Text('Save'),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Title ───────────────────────────────────────────────
                _sectionLabel('Title'),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _titleCtrl,
                  style: const TextStyle(color: Colors.white),
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    hintText: 'e.g. Data Structures Lecture',
                    prefixIcon: Icon(
                      Icons.edit_outlined,
                      color: AppColors.slate,
                      size: 20,
                    ),
                  ),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Enter a title' : null,
                ),

                const SizedBox(height: 24),

                // ── Time ─────────────────────────────────────────────────
                _sectionLabel('Time'),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: _timeTile(
                        label: 'Start',
                        time: _startTime,
                        onTap: () => _pickTime(isStart: true),
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Icon(
                      Icons.arrow_forward_rounded,
                      color: AppColors.slate,
                      size: 20,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _timeTile(
                        label: 'End',
                        time: _endTime,
                        onTap: () => _pickTime(isStart: false),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                // ── Days ──────────────────────────────────────────────────
                _sectionLabel('Repeat on'),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: List.generate(7, (i) {
                    final day = i + 1;
                    final selected = _selectedDays.contains(day);
                    return GestureDetector(
                      onTap: () => setState(() {
                        if (selected) {
                          _selectedDays.remove(day);
                        } else {
                          _selectedDays.add(day);
                          _selectedDays.sort();
                        }
                      }),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          color: selected
                              ? AppColors.indigoPrimary
                              : AppColors.surfaceCard,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: selected
                                ? AppColors.mint
                                : const Color(0xFF263352),
                            width: selected ? 1.5 : 1,
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              WeekDay.shortName(day),
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color:
                                    selected ? Colors.white : AppColors.slate,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                ),

                const SizedBox(height: 40),

                // ── Save button ──────────────────────────────────────────
                ElevatedButton.icon(
                  onPressed: _isSaving ? null : _save,
                  icon: Icon(
                    isEditing ? Icons.check_rounded : Icons.add_rounded,
                    size: 20,
                  ),
                  label: Text(isEditing ? 'Update Block' : 'Add Focus Block'),
                ),

                if (isEditing) ...[
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        await ref
                            .read(scheduleProvider.notifier)
                            .deleteBlock(widget.existingBlock!.id);
                        if (context.mounted) Navigator.of(context).pop();
                      },
                      icon: const Icon(
                        Icons.delete_outline_rounded,
                        color: AppColors.error,
                      ),
                      label: const Text(
                        'Delete Block',
                        style: TextStyle(color: AppColors.error),
                      ),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(double.infinity, 52),
                        side: const BorderSide(color: AppColors.error),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _sectionLabel(String text) {
    return Text(
      text.toUpperCase(),
      style: Theme.of(context).textTheme.labelMedium?.copyWith(
            color: AppColors.mint,
            letterSpacing: 1.2,
          ),
    );
  }

  Widget _timeTile({
    required String label,
    required TimeOfDay time,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
        decoration: BoxDecoration(
          color: AppColors.surfaceCard,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFF263352)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: Theme.of(
                context,
              ).textTheme.labelMedium?.copyWith(fontSize: 10),
            ),
            const SizedBox(height: 4),
            Text(
              FocusBlock.formatTime(time),
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
