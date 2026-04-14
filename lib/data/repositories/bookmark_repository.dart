import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

import '../../core/di/providers.dart';
import '../models/bookmark_model.dart';

final bookmarkRepositoryProvider = Provider<BookmarkRepository>((ref) {
  return BookmarkRepository(ref.watch(bookmarkBoxProvider));
});

class BookmarkRepository {
  BookmarkRepository(this._box);

  final Box<Map> _box;
  static const _uuid = Uuid();

  List<BookmarkModel> getAllBookmarks() {
    final list = _box.values
        .map((m) => BookmarkModel.fromJson(Map<String, dynamic>.from(m)))
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  Stream<List<BookmarkModel>> watchAll() {
    late final StreamController<List<BookmarkModel>> ctrl;
    late final StreamSubscription<BoxEvent> sub;
    ctrl = StreamController<List<BookmarkModel>>(
      onListen: () {
        ctrl.add(getAllBookmarks());
        sub = _box.watch().listen((_) => ctrl.add(getAllBookmarks()));
      },
      onCancel: () {
        sub.cancel();
        ctrl.close();
      },
    );
    return ctrl.stream;
  }

  BookmarkModel? getBookmark(int surah, int ayah) {
    for (final m in _box.values) {
      if (m['surahNumber'] == surah && m['ayahNumber'] == ayah) {
        return BookmarkModel.fromJson(Map<String, dynamic>.from(m));
      }
    }
    return null;
  }

  bool isBookmarked(int surah, int ayah) => getBookmark(surah, ayah) != null;

  Future<void> addBookmark(int surah, int ayah, {String note = ''}) async {
    if (isBookmarked(surah, ayah)) return;
    final id = _uuid.v4();
    final bm = BookmarkModel(
      id: id,
      surahNumber: surah,
      ayahNumber: ayah,
      note: note,
      createdAt: DateTime.now(),
    );
    await _box.put(id, bm.toJson());
  }

  Future<void> removeBookmark(int surah, int ayah) async {
    final bm = getBookmark(surah, ayah);
    if (bm == null) return;
    await _box.delete(bm.id);
  }

  Future<void> updateNote(String id, String note) async {
    final m = _box.get(id);
    if (m == null) return;
    final updated = Map<String, dynamic>.from(m);
    updated['note'] = note;
    await _box.put(id, updated);
  }

  Future<void> deleteById(String id) async {
    await _box.delete(id);
  }
}
