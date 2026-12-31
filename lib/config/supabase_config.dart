/// Supabase Data API configuration for Tiny Treats.
///
/// Uses the publishable key (safe for public clients when paired with
/// Row Level Security policies in `supabase/tiny_treats_schema.sql`).
class SupabaseConfig {
  static const String restBaseUrl = String.fromEnvironment(
    'SUPABASE_REST_URL',
    defaultValue: 'https://guzhmzseqldnyeflmfrm.supabase.co/rest/v1',
  );

  static const String publishableKey = String.fromEnvironment(
    'SUPABASE_PUBLISHABLE_KEY',
    defaultValue: 'sb_publishable_qEItEgcMi9RvxdRIsk7NFg_wlNVnFmW',
  );

  static Map<String, String> get headers => {
        'apikey': publishableKey,
        'Authorization': 'Bearer $publishableKey',
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      };
}
