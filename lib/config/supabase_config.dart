/// Parametres de connexion Supabase.
/// Remplacez ces deux valeurs par celles de VOTRE projet
/// (Supabase > Project Settings > API).
/// La cle "anon" est publique : elle ne permet que la LECTURE
/// grace a la politique RLS definie dans supabase/schema.sql.
class SupabaseConfig {
  static const String url = 'https://ruuonayfxjrgcqtoietd.supabase.co';
  static const String anonKey = 'sb_publishable_Y67pAKTMsbsV9uCyydor9g_RP10c7jL';

  static bool get isConfigured =>
      !url.contains('VOTRE-PROJET') && !anonKey.contains('VOTRE_CLE');
}
