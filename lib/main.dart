import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app.dart';
import 'core/save/save_repository.dart';
import 'infrastructure/local_storage/hive_save_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final saveRepository = await HiveSaveRepository.open();
  runApp(
    ProviderScope(
      overrides: [
        saveRepositoryProvider.overrideWithValue(saveRepository),
      ],
      child: const OrigenApp(),
    ),
  );
}
