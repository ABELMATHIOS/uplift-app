import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Calls the database function public.health() and prints the result.
/// It proves the app can reach the Supabase project.
Future<void> logSupabaseHealth() async {
  try {
    final result = await Supabase.instance.client.rpc('health');
    debugPrint('Supabase health check: $result');
  } catch (error) {
    debugPrint('Supabase health check FAILED: $error');
  }
}
