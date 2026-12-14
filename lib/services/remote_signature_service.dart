import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/signature.dart';

/// Acces a la base de signatures en ligne (Supabase).
class RemoteSignatureService {
  SupabaseClient get _client => Supabase.instance.client;

  /// Recupere les signatures modifiees depuis [since]
  /// (toutes si [since] est null). Les lignes desactivees sont incluses
  /// pour que le client puisse les supprimer de sa copie locale.
  Future<List<Signature>> fetchSince(DateTime? since) async {
    final base = _client.from('signatures').select();
    final filtered = since == null
        ? base
        : base.gt('updated_at', since.toUtc().toIso8601String());
    final rows = await filtered.order('updated_at', ascending: true);
    return rows.map((e) => Signature.fromJson(e)).toList();
  }
}
