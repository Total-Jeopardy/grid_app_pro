import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grid_master/core/utils/logger/app_logger.dart';

final loggerProvider = Provider<Logger>((ref) {
  return const ConsoleLogger();
});
