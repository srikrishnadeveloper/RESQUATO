import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('status page keeps realtime/manual refresh without fixed polling', () {
    final src = File('lib/screens/status_page.dart').readAsStringSync();
    expect(src.contains('Timer.periodic'), isFalse);
    expect(src.contains('_refreshTimer'), isFalse);
    expect(src.contains('_setupRealtimeUpdates()'), isTrue);
    expect(src.contains('_fetchStatusUpdates()'), isTrue);
    expect(src.contains('fetchStatusManually'), isTrue);
  });
}
