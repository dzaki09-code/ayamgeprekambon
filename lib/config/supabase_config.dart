/// Konfigurasi koneksi ke Supabase.
/// Isi [supabaseUrl] dan [supabasePublishableKey] dengan nilai dari
/// Dashboard Supabase -> Connect / Project Settings -> API.
class SupabaseConfig {
  static const String supabaseUrl = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://useuqidnqlpadxnxbkka.supabase.co',
  );

  static const String supabasePublishableKey = String.fromEnvironment(
    'SUPABASE_PUBLISHABLE_KEY',
    defaultValue: 'sb_publishable_uahaRtWkI_shJ8o_ryUO-g_auC-OwaP',
  );

  static bool get isConfigured =>
      supabaseUrl.startsWith('https://') &&
      !supabaseUrl.contains('MASUKKAN_') &&
      !supabasePublishableKey.contains('MASUKKAN_') &&
      supabasePublishableKey.isNotEmpty;
}
