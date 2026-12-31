import 'package:flutter_test/flutter_test.dart';
import 'package:tiny_treats/config/supabase_config.dart';

void main() {
  test('Supabase configuration points to Tiny Treats REST API', () {
    expect(
      SupabaseConfig.restBaseUrl,
      contains('guzhmzseqldnyeflmfrm.supabase.co/rest/v1'),
    );
    expect(SupabaseConfig.publishableKey, isNotEmpty);
  });
}
