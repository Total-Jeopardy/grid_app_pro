import 'dart:io';

import 'package:path_provider/path_provider.dart';

const _gridWorkbookFileName = 'grid_workbook_v1.bin';

Future<String> getGridWorkbookFilePath() async {
  final directory = await getApplicationDocumentsDirectory();
  return '${directory.path}${Platform.pathSeparator}$_gridWorkbookFileName';
}
