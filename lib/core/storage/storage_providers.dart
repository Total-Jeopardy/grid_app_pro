import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app_kv_store.dart';

final appKvStoreProvider = Provider<AppKvStore>((ref) {
  return SharedPrefsAppKvStore();
});
