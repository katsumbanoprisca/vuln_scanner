/// Parametres de connexion Supabase.
/// Remplacez ces deux valeurs par celles de VOTRE projet
/// (Supabase > Project Settings > API).
/// La cle "anon" est publique : elle ne permet que la LECTURE
/// grace a la politique RLS definie dans supabase/schema.sql.
class SupabaseConfig {
  static const String url = "https://poyezzkwtnkgdlzzlbxu.supabase.co";
  static const String anonKey = 'sb_publishable_0JaX5UhO3tzcVI33vrkQpA_H8CwovGR';

  static bool get isConfigured =>
      !url.contains('VOTRE-PROJET') && !anonKey.contains('VOTRE_CLE');
}
