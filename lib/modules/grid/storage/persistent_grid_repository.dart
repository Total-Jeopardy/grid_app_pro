import 'dart:async';

import 'package:flutter/foundation.dart';

import '../data/cell_address.dart';
import '../data/grid_constants.dart';
import '../data/grid_page_data.dart';
import '../data/grid_search.dart';
import '../data/grid_workbook_data.dart';
import '../data/search_query.dart';
import '../data/search_result.dart';
import '../domain/grid_repository.dart';
import '../domain/grid_validators.dart';
import 'grid_file_store.dart';
import 'grid_serializer.dart';

class PersistentGridRepository implements GridRepository {
  PersistentGridRepository({
    required GridFileStore fileStore,
    required GridSerializer serializer,
  })  : _fileStore = fileStore,
        _serializer = serializer;

  final GridFileStore _fileStore;
  final GridSerializer _serializer;
  final GridWorkbookData _cache = GridWorkbookData();
  Future<void> _pendingSave = Future.value();
  Timer? _debounceTimer;
  _SaveAction? _nextSaveAction;

  Future<void> loadFromDisk() async {
    try {
      final bytes = await _fileStore.readBytes();
      if (bytes == null) {
        return;
      }
      final loaded = _serializer.deserialize(bytes);
      _replaceCache(loaded);
    } catch (_) {
      // ignore corrupt file or IO errors and keep empty cache
    }
  }

  @override
  GridPageData getPage(int pageIndex) {
    validatePageIndex(pageIndex);
    return _cache.page(pageIndex);
  }

  @override
  int? getCell({required int pageIndex, required CellAddress address}) {
    validatePageIndex(pageIndex);
    validateRowCol(address.row, address.col);
    return _cache.page(pageIndex).get(address);
  }

  @override
  void setCell({
    required int pageIndex,
    required CellAddress address,
    required int? value,
  }) {
    validatePageIndex(pageIndex);
    validateRowCol(address.row, address.col);
    validateCellValue(value);
    _cache.page(pageIndex).set(address, value);
    if (kDebugMode) {
      debugPrint(
          'PersistentGridRepository.setCell page=$pageIndex row=${address.row} col=${address.col} value=$value');
    }
    _scheduleSave();
  }

  @override
  void clearPage(int pageIndex) {
    validatePageIndex(pageIndex);
    _cache.page(pageIndex).clearAll();
    _scheduleSave();
  }

  @override
  void clearWorkbook() {
    _cache.clearAllPages();
    _scheduleSave(deleteFile: true);
  }

  @override
  List<SearchResult> searchPage({
    required int pageIndex,
    required SearchQuery query,
  }) {
    validatePageIndex(pageIndex);
    validateSearchQuery(query);
    return GridSearch.run(page: _cache.page(pageIndex), query: query);
  }

  void _replaceCache(GridWorkbookData loaded) {
    for (var i = 0; i < kGridPages; i++) {
      final target = _cache.page(i);
      target.clearAll();
      final source = loaded.page(i);
      for (final entry in source.values.entries) {
        target.set(entry.key, entry.value);
      }
    }
  }

  void _scheduleSave({bool deleteFile = false}) {
    final action = deleteFile ? _SaveAction.delete : _SaveAction.write;
    if (_nextSaveAction == _SaveAction.delete) {
      // delete already pending; keep priority.
    } else {
      _nextSaveAction = action;
    }
    _debounceTimer?.cancel();
    _debounceTimer = Timer(_saveDelay, () {
      final pendingAction = _nextSaveAction;
      _nextSaveAction = null;
      if (pendingAction == null) {
        return;
      }
      _pendingSave = _pendingSave.then((_) async {
        if (pendingAction == _SaveAction.delete) {
          if (kDebugMode) {
            debugPrint('Grid storage delete scheduled');
          }
          await _fileStore.deleteFile();
          return;
        }
        await _writeSnapshot();
      });
    });
  }

  Future<void> _writeSnapshot() async {
    final snapshot = _captureSnapshot();
    final start = DateTime.now();
    if (kDebugMode) {
      debugPrint('Serialization flush start (${snapshot.length} entries)');
    }
    final bytes = await compute(_serializeEntriesForCompute, snapshot);
    await _fileStore.writeBytes(bytes);
    if (kDebugMode) {
      final duration = DateTime.now().difference(start);
      debugPrint('Serialization flush completed in ${duration.inMilliseconds}ms');
    }
  }

  List<List<int>> _captureSnapshot() {
    final snapshot = <List<int>>[];
    for (var pageIndex = 0; pageIndex < kGridPages; pageIndex++) {
      final page = _cache.page(pageIndex);
      for (final entry in page.entriesSortedRowMajor()) {
        snapshot.add([
          pageIndex,
          entry.key.row,
          entry.key.col,
          entry.value,
        ]);
      }
    }
    return snapshot;
  }

  static const _saveDelay = Duration(milliseconds: 300);
}

enum _SaveAction { write, delete }

Future<Uint8List> _serializeEntriesForCompute(List<List<int>> entries) async {
  return const GridSerializer().serializeFromEntryList(entries);
}
