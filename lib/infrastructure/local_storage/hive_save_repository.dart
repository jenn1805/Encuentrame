import 'package:hive_flutter/hive_flutter.dart';

import '../../core/save/save_repository.dart';

class HiveSaveRepository implements SaveRepository {
  HiveSaveRepository(this._box);

  static const saveKey = 'current_save';
  final Box<Map> _box;

  static Future<HiveSaveRepository> open() async {
    await Hive.initFlutter();
    final box = await Hive.openBox<Map>('origen_saves');
    return HiveSaveRepository(box);
  }

  @override
  Future<GameSave> load() async {
    final raw = _box.get(saveKey);
    if (raw == null) return GameSave.empty();
    return GameSave.fromJson(Map<String, Object?>.from(raw));
  }

  @override
  Future<void> save(GameSave save) async {
    await _box.put(saveKey, save.toJson());
  }
}
