import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'domain/grid_repository.dart';
import 'domain/usecases/clear_page_usecase.dart';
import 'domain/usecases/clear_workbook_usecase.dart';
import 'domain/usecases/get_cell_usecase.dart';
import 'domain/usecases/get_page_usecase.dart';
import 'domain/usecases/run_search_usecase.dart';
import 'domain/usecases/set_cell_usecase.dart';
import 'storage/grid_file_store.dart';
import 'storage/grid_serializer.dart';
import 'storage/grid_storage_path.dart';
import 'storage/persistent_grid_repository.dart';

final gridFileStoreProvider = Provider<GridFileStore>((ref) {
  return GridFileStore(pathProvider: getGridWorkbookFilePath);
});

final gridSerializerProvider = Provider<GridSerializer>((ref) => const GridSerializer());

final persistentGridRepositoryProvider = Provider<PersistentGridRepository>((ref) {
  return PersistentGridRepository(
    fileStore: ref.watch(gridFileStoreProvider),
    serializer: ref.watch(gridSerializerProvider),
  );
});

final gridRepositoryInitProvider = FutureProvider<void>((ref) async {
  final repo = ref.watch(persistentGridRepositoryProvider);
  final start = DateTime.now();
  if (kDebugMode) {
    debugPrint('Grid repository init started');
  }
  await repo.loadFromDisk();
  final duration = DateTime.now().difference(start);
  if (kDebugMode) {
    debugPrint('Grid repository init completed in ${duration.inMilliseconds}ms');
  }
});

final gridRepositoryProvider = Provider<GridRepository>((ref) {
  ref.watch(gridRepositoryInitProvider);
  return ref.watch(persistentGridRepositoryProvider);
});

final getPageUseCaseProvider = Provider<GetPageUseCase>((ref) {
  return GetPageUseCase(ref.watch(gridRepositoryProvider));
});

final getCellUseCaseProvider = Provider<GetCellUseCase>((ref) {
  return GetCellUseCase(ref.watch(gridRepositoryProvider));
});

final setCellUseCaseProvider = Provider<SetCellUseCase>((ref) {
  return SetCellUseCase(ref.watch(gridRepositoryProvider));
});

final clearPageUseCaseProvider = Provider<ClearPageUseCase>((ref) {
  return ClearPageUseCase(ref.watch(gridRepositoryProvider));
});

final clearWorkbookUseCaseProvider = Provider<ClearWorkbookUseCase>((ref) {
  return ClearWorkbookUseCase(ref.watch(gridRepositoryProvider));
});

final runSearchUseCaseProvider = Provider<RunSearchUseCase>((ref) {
  return RunSearchUseCase(ref.watch(gridRepositoryProvider));
});
