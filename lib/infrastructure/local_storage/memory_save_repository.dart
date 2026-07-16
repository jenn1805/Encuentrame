import '../../core/save/save_repository.dart';

class MemorySaveRepository implements SaveRepository {
  GameSave _save = GameSave.empty();

  @override
  Future<GameSave> load() async => _save;

  @override
  Future<void> save(GameSave save) async {
    _save = save;
  }
}
