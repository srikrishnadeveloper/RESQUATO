import 'package:flutter/foundation.dart';

/// RESQUATO_DEMO is an explicit credential-free review mode for web builds.
/// It must never be enabled for production builds.
const bool kResquatoDemoMode =
    String.fromEnvironment('RESQUATO_DEMO') == 'true';

final ValueNotifier<List<Map<String, dynamic>>>
demoStatusUpdates = ValueNotifier<List<Map<String, dynamic>>>([
  {
    'status_message': 'Demo review session started',
    'username': 'demo',
    'updated_at':
        DateTime.now().subtract(const Duration(minutes: 12)).toIso8601String(),
  },
  {
    'status_message': 'Roadside assistance team assigned',
    'username': 'demo',
    'updated_at':
        DateTime.now().subtract(const Duration(minutes: 4)).toIso8601String(),
  },
]);

void recordDemoStatus(String message) {
  final entry = {
    'status_message': message,
    'username': 'demo',
    'updated_at': DateTime.now().toIso8601String(),
  };
  demoStatusUpdates.value = [entry, ...demoStatusUpdates.value];
}
