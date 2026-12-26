import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:expirygo/features/activity/data/datasources/activity_local_datasource.dart';
import 'package:expirygo/features/activity/data/models/activity_model.dart';
import 'package:expirygo/features/activity/domain/entities/activity_entry.dart';
import 'package:expirygo/features/activity/domain/repositories/activity_repository.dart';

final activityRepositoryProvider = Provider<ActivityRepository>(
  (ref) => SqliteActivityRepository(
    ref.watch(activityLocalDatasourceProvider),
  ),
);

class SqliteActivityRepository implements ActivityRepository {
  const SqliteActivityRepository(this._datasource);

  final ActivityLocalDatasource _datasource;

  @override
  Future<List<ActivityEntry>> getAll() async {
    final models = await _datasource.getAll();
    return models.map((model) => model.toEntity()).toList();
  }

  @override
  Future<void> add(ActivityEntry entry) {
    return _datasource.insert(
      ActivityModel(
        type: entry.type,
        productName: entry.productName,
        quantityChange: entry.quantityChange,
        createdAt: entry.createdAt,
      ),
    );
  }

  @override
  Future<void> clear() => _datasource.clear();
}
