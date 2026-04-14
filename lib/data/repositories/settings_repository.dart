import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';

import '../../core/di/providers.dart';
import '../models/settings_model.dart';

final settingsRepositoryProvider = Provider<SettingsRepository>((ref) {
  return SettingsRepository(ref.watch(settingsBoxProvider));
});

class SettingsRepository {
  SettingsRepository(this._box);

  final Box<Map> _box;
  static const _key = 'app_settings';

  SettingsModel getSettings() {
    final m = _box.get(_key);
    if (m == null) {
      final defaults = SettingsModel();
      _box.put(_key, defaults.toJson());
      return defaults;
    }
    return SettingsModel.fromJson(Map<String, dynamic>.from(m));
  }

  Stream<SettingsModel> watchSettings() {
    late final StreamController<SettingsModel> ctrl;
    late final StreamSubscription<BoxEvent> sub;
    ctrl = StreamController<SettingsModel>(
      onListen: () {
        ctrl.add(getSettings());
        sub = _box.watch(key: _key).listen((_) => ctrl.add(getSettings()));
      },
      onCancel: () {
        sub.cancel();
        ctrl.close();
      },
    );
    return ctrl.stream;
  }

  Future<void> update(SettingsModel updated) async {
    await _box.put(_key, updated.toJson());
  }

  Future<void> updateField(void Function(SettingsModel s) mutate) async {
    final s = getSettings();
    mutate(s);
    await update(s);
  }
}
