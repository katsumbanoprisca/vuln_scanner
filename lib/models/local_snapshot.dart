import 'signature.dart';

/// Contenu du fichier local signatures.json
class LocalSnapshot {
  /// Plus grand updated_at recu du serveur (sert a la synchro incrementale).
  final DateTime? lastSync;

  /// Date de la derniere verification reussie aupres de Supabase.
  final DateTime? checkedAt;
  final List<Signature> signatures;

  const LocalSnapshot({
    this.lastSync,
    this.checkedAt,
    this.signatures = const [],
  });
}

class SyncResult {
  final int added;
  final int updated;
  final int removed;
  const SyncResult(this.added, this.updated, this.removed);

  bool get hasChanges => added + updated + removed > 0;
}
