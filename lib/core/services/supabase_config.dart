class SupabaseConfig {
  // TODO: Set your Supabase project URL and anon key.
  static const supabaseUrl = '';
  static const supabaseAnonKey = '';

  static bool get isConfigured =>
      supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty;
}
