import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

import '../../core/di/providers.dart';
import '../models/favorite_model.dart';

final favoriteRepositoryProvider = Provider<FavoriteRepository>((ref) {
  return FavoriteRepository(ref.watch(favoriteBoxProvider));
});

class FavoriteRepository {
  FavoriteRepository(this._box);

  final Box<Map> _box;
  static const _uuid = Uuid();

  List<FavoriteModel> getAll() {
    return _box.values
        .map((m) => FavoriteModel.fromJson(Map<String, dynamic>.from(m)))
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  Stream<List<FavoriteModel>> watchAll() {
    late final StreamController<List<FavoriteModel>> ctrl;
    late final StreamSubscription<BoxEvent> sub;
    ctrl = StreamController<List<FavoriteModel>>(
      onListen: () {
        ctrl.add(getAll());
        sub = _box.watch().listen((_) => ctrl.add(getAll()));
      },
      onCancel: () {
        sub.cancel();
        ctrl.close();
      },
    );
    return ctrl.stream;
  }

  bool isFavorite(int surah, int ayah) {
    for (final m in _box.values) {
      if (m['surahNumber'] == surah && m['ayahNumber'] == ayah) return true;
    }
    return false;
  }

  Future<void> toggle(int surah, int ayah) async {
    // Find existing
    String? existingKey;
    for (final key in _box.keys) {
      final m = _box.get(key);
      if (m != null && m['surahNumber'] == surah && m['ayahNumber'] == ayah) {
        existingKey = key as String;
        break;
      }
    }
    if (existingKey != null) {
      await _box.delete(existingKey);
    } else {
      final id = _uuid.v4();
      final fav = FavoriteModel(
        id: id,
        surahNumber: surah,
        ayahNumber: ayah,
        createdAt: DateTime.now(),
      );
      await _box.put(id, fav.toJson());
    }
  }

  Future<void> deleteById(String id) async {
    await _box.delete(id);
  }
}
