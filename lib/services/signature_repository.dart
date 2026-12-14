import '../models/local_snapshot.dart';
import 'local_signature_store.dart';
import 'remote_signature_service.dart';

/// Coordonne la base distante (Supabase) et la copie locale.
class SignatureRepository {
  SignatureRepository({
    LocalSignatureStore? local,
    RemoteSignatureService? remote,
  })  : _local = local ?? LocalSignatureStore(),
        _remote = remote ?? RemoteSignatureService();

  final LocalSignatureStore _local;
  final RemoteSignatureService _remote;

  Future<LocalSnapshot> loadLocal() => _local.read();

  /// Mise a jour INCREMENTALE : on ne telecharge que ce qui a change
  /// depuis la derniere synchronisation.
  Future<SyncResult> sync() async {
    final snap = await _local.read();
    final changes = await _remote.fetchSince(snap.lastSync);

    final byId = {for (final s in snap.signatures) s.id: s};
    var added = 0, updated = 0, removed = 0;
    DateTime? latest = snap.lastSync;

    for (final s in changes) {
      if (!s.isActive) {
        if (byId.remove(s.id) != null) removed++;
      } else {
        if (byId.containsKey(s.id)) {
          updated++;
        } else {
          added++;
        }
        byId[s.id] = s;
      }
      if (latest == null || s.updatedAt.isAfter(latest)) latest = s.updatedAt;
    }

    await _local.write(LocalSnapshot(
      lastSync: latest,
      checkedAt: DateTime.now().toUtc(),
      signatures: byId.values.toList(),
    ));
    return SyncResult(added, updated, removed);
  }
}
