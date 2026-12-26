import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:expirygo/features/activity/data/repositories/sqlite_activity_repository.dart';
import 'package:expirygo/features/activity/domain/entities/activity_entry.dart';

class ActivityState {
  const ActivityState({
    this.entries = const [],
    this.isLoading = false,
    this.errorMessage,
  });

  final List<ActivityEntry> entries;
  final bool isLoading;
  final String? errorMessage;
}

final activityControllerProvider =
    NotifierProvider<ActivityController, ActivityState>(
  ActivityController.new,
);

class ActivityController extends Notifier<ActivityState> {
  @override
  ActivityState build() => const ActivityState();

  Future<void> load() async {
    state = ActivityState(entries: state.entries, isLoading: true);
    try {
      final entries =
          await ref.read(activityRepositoryProvider).getAll();
      state = ActivityState(entries: entries);
    } catch (error) {
      state = ActivityState(
        entries: state.entries,
        errorMessage: error.toString(),
      );
    }
  }

  Future<void> clear() async {
    await ref.read(activityRepositoryProvider).clear();
    await load();
  }
}
