import 'dart:typed_data';

import '../data/cell_address.dart';
import '../data/grid_constants.dart';
import '../data/grid_workbook_data.dart';

class GridSerializer {
  const GridSerializer();

  static const _magic = 'GRD1';
  static const _version = 1;
  static const _headerLength = 13;

  Uint8List serialize(GridWorkbookData workbook) {
    final entries = _entriesFromWorkbook(workbook);
    return serializeFromEntryList(entries);
  }

  Uint8List serializeFromEntryList(List<List<int>> entries) {
    final builder = BytesBuilder(copy: false);
    builder.add(_magic.codeUnits);
    builder.addByte(_version);
    builder.addByte(kGridPages);
    builder.addByte(kGridRows);
    builder.add(_toBytes16(kGridCols));
    builder.add(_toBytes32(entries.length));

    for (final entry in entries) {
      if (entry.length != 4) {
        continue;
      }
      builder.addByte(_clamp(entry[0], 0, 255));
      builder.addByte(_clamp(entry[1], 0, 255));
      builder.addByte(_clamp(entry[2], 0, 255));
      builder.addByte(_clamp(entry[3], 0, 255));
    }

    return builder.toBytes();
  }

  GridWorkbookData deserialize(Uint8List bytes) {
    if (bytes.length < _headerLength) {
      return GridWorkbookData();
    }

    final header = ByteData.sublistView(bytes, 0, _headerLength);
    final magic = String.fromCharCodes(bytes.sublist(0, 4));
    if (magic != _magic) {
      return GridWorkbookData();
    }

    final version = header.getUint8(4);
    if (version != _version) {
      return GridWorkbookData();
    }

    final pages = header.getUint8(5);
    final rows = header.getUint8(6);
    final cols = header.getUint16(7, Endian.big);
    if (pages != kGridPages || rows != kGridRows || cols != kGridCols) {
      return GridWorkbookData();
    }

    final entryCount = header.getUint32(9, Endian.big);
    final expectedLength = _headerLength + entryCount * 4;
    if (bytes.length < expectedLength) {
      return GridWorkbookData();
    }

    final workbook = GridWorkbookData();
    final data = bytes;
    for (var index = 0; index < entryCount; index++) {
      final offset = _headerLength + index * 4;
      final pageIndex = data[offset];
      final row = data[offset + 1];
      final col = data[offset + 2];
      final value = data[offset + 3];

      if (!_isValidPageIndex(pageIndex) ||
          !_isValidRow(row) ||
          !_isValidCol(col) ||
          !_isValidValue(value)) {
        return GridWorkbookData();
      }

      final page = workbook.page(pageIndex);
      final address = CellAddress(row: row, col: col);
      page.set(address, value);
    }

    return workbook;
  }

  List<List<int>> _entriesFromWorkbook(GridWorkbookData workbook) {
    final entries = <List<int>>[];
    for (var pageIndex = 0; pageIndex < workbook.pages.length; pageIndex++) {
      final page = workbook.page(pageIndex);
      for (final entry in page.entriesSortedRowMajor()) {
        entries.add([
          pageIndex,
          entry.key.row,
          entry.key.col,
          entry.value,
        ]);
      }
    }
    return entries;
  }

  int _clamp(int value, int min, int max) {
    if (value < min) return min;
    if (value > max) return max;
    return value;
  }

  Uint8List _toBytes16(int value) {
    final buffer = Uint8List(2);
    final data = ByteData.sublistView(buffer);
    data.setUint16(0, value, Endian.big);
    return buffer;
  }

  Uint8List _toBytes32(int value) {
    final buffer = Uint8List(4);
    final data = ByteData.sublistView(buffer);
    data.setUint32(0, value, Endian.big);
    return buffer;
  }

  bool _isValidPageIndex(int pageIndex) => pageIndex >= 0 && pageIndex < kGridPages;
  bool _isValidRow(int row) => row >= 0 && row < kGridRows;
  bool _isValidCol(int col) => col >= 0 && col < kGridCols;
  bool _isValidValue(int value) => value >= 0 && value <= 99;
}
