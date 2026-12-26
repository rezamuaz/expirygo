import 'package:expirygo/features/activity/domain/entities/activity_entry.dart';

abstract class ActivityRepository {
  Future<List<ActivityEntry>> getAll();
  Future<void> add(ActivityEntry entry);
  Future<void> clear();
}
