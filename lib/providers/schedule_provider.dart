import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/focus_block.dart';
import 'package:uuid/uuid.dart';

const _kLocalKey = 'focus_blocks_local';

class ScheduleNotifier extends AsyncNotifier<List<FocusBlock>> {
  @override
  Future<List<FocusBlock>> build() async {
    return _loadFromCache();
  }

  Future<List<FocusBlock>> _loadFromCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_kLocalKey);
      if (raw == null) return [];

      final list = jsonDecode(raw) as List;
      return list
          .map((e) => FocusBlock.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      debugPrint('Error loading from cache: $e');
      return [];
    }
  }

  Future<void> _persistLocally(List<FocusBlock> blocks) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _kLocalKey,
        jsonEncode(blocks.map((b) => b.toJson()).toList()),
      );
    } catch (e) {
      debugPrint('Error persisting locally: $e');
    }
  }

  Future<void> addBlock(FocusBlock block) async {
    final current = state.valueOrNull ?? [];

    final newBlock = block.id == null || block.id!.isEmpty
        ? block.copyWith(id: const Uuid().v4())
        : block;

    final updated = [...current, newBlock];
    state = AsyncData(updated);
    await _persistLocally(updated);
  }

  Future<void> updateBlock(FocusBlock block) async {
    final current = state.valueOrNull ?? [];
    final updated = current.map((b) => b.id == block.id ? block : b).toList();

    state = AsyncData(updated);
    await _persistLocally(updated);
  }

  Future<void> deleteBlock(String? id) async {
    if (id == null) return;
    final current = state.valueOrNull ?? [];
    final updated = current.where((b) => b.id != id).toList();

    state = AsyncData(updated);
    await _persistLocally(updated);
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => _loadFromCache());
  }
}

final scheduleProvider =
    AsyncNotifierProvider<ScheduleNotifier, List<FocusBlock>>(
  ScheduleNotifier.new,
);
