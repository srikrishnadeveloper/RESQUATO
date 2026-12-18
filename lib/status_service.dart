import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

Future<void> recordProductionStatus({
  required SupabaseClient supabase,
  required String username,
  required String serviceType,
  required String message,
  String status = 'received',
}) async {
  try {
    await supabase.from('status_updates').insert({
      'username': username,
      'service_type': serviceType,
      'status': status,
      'status_message': message,
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    });
  } catch (error) {
    debugPrint('Status update insert failed for $serviceType: $error');
  }
}
