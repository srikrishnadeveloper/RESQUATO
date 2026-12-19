import 'package:flutter/foundation.dart';

/// RESQUATO_DEMO is an explicit credential-free review mode for web builds.
/// It must never be enabled for production builds.
const bool kResquatoDemoMode =
    String.fromEnvironment('RESQUATO_DEMO') == 'true';

List<Map<String, dynamic>> buildDemoStatusBaseline() {
  return [
    {
      'status_message': 'Roadside assistance team assigned',
      'username': 'demo',
      'service_type': 'roadside',
      'status': 'assigned',
      'updated_at':
          DateTime.now().subtract(const Duration(minutes: 4)).toIso8601String(),
    },
    {
      'status_message': 'Demo review session started',
      'username': 'demo',
      'service_type': 'demo',
      'status': 'received',
      'updated_at':
          DateTime.now()
              .subtract(const Duration(minutes: 12))
              .toIso8601String(),
    },
  ];
}

final ValueNotifier<List<Map<String, dynamic>>> demoStatusUpdates =
    ValueNotifier<List<Map<String, dynamic>>>(buildDemoStatusBaseline());

void resetDemoStatusUpdates() {
  demoStatusUpdates.value = buildDemoStatusBaseline();
}

void recordDemoStatus(
  String message, {
  String serviceType = 'request',
  String status = 'received',
}) {
  final entry = {
    'status_message': message,
    'username': 'demo',
    'service_type': serviceType,
    'status': status,
    'updated_at': DateTime.now().toIso8601String(),
  };
  demoStatusUpdates.value = [entry, ...demoStatusUpdates.value];
}
