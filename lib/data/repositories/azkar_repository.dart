import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../models/azkar_model.dart';

final azkarRepositoryProvider = Provider<AzkarRepository>((ref) {
  return AzkarRepository(ref.watch(_azkarBoxProvider));
});

final _azkarBoxProvider = Provider<Box<Map>>((ref) {
  // We'll reuse the progress box or create a new one. 
  // For now, let's assume a dedicated box for Azkar if it was in di/providers, 
  // but since it's not, we'll open it here or use 'settings' if shared.
  // Actually, I should have added it to initHive. I'll do that in a moment.
  return Hive.box<Map>('azkar');
});

class AzkarRepository {
  AzkarRepository(this._box);
  final Box<Map> _box;

  bool get isSeeded => _box.isNotEmpty;

  Future<void> seedFromJson(List<Map<String, dynamic>> jsonList) async {
    await _box.clear();
    final map = {for (var item in jsonList) item['id']: item};
    await _box.putAll(map);
  }

  Future<List<AzkarModel>> getAll() async {
    return _box.values
        .map((m) => AzkarModel.fromJson(Map<String, dynamic>.from(m)))
        .toList();
  }

  Future<List<AzkarModel>> getByCategory(String category) async {
    final all = await getAll();
    return all.where((a) => a.category == category).toList();
  }

  Future<List<String>> getCategories() async {
    final all = await getAll();
    return all.map((a) => a.category).toSet().toList();
  }
}
