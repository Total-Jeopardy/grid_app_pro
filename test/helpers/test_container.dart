import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grid_master/core/network/network_providers.dart';
import 'package:grid_master/core/network/transport/network_transport.dart';

ProviderContainer createTestContainer({required NetworkTransport transport}) {
  return ProviderContainer(
    overrides: [networkTransportProvider.overrideWithValue(transport)],
  );
}
