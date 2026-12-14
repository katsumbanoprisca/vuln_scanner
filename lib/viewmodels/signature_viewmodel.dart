import 'package:flutter/foundation.dart';

import '../config/supabase_config.dart';
import '../models/signature.dart';
import '../services/signature_repository.dart';

/// ViewModel de la base de signatures locale + mise a jour.
class SignatureViewModel extends ChangeNotifier {
  SignatureViewModel(this._repo);

  final SignatureRepository _repo;

  List<Signature> signatures = [];
  DateTime? checkedAt;
  bool isUpdating = false;
  String? message;
  bool messageIsError = false;

  Future<void> init() async {
    final snap = await _repo.loadLocal();
    signatures = snap.signatures;
    checkedAt = snap.checkedAt;
    notifyListeners();
    // Mise a jour automatique au demarrage (si Supabase est configure).
    if (SupabaseConfig.isConfigured) {
      await update(silentIfOffline: true);
    }
  }

  Future<void> update({bool silentIfOffline = false}) async {
    if (isUpdating) return;
    if (!SupabaseConfig.isConfigured) {
      _setMessage(
          'Supabase n\'est pas configure : editez lib/config/supabase_config.dart.',
          true);
      return;
    }
    isUpdating = true;
    message = null;
    notifyListeners();
    try {
      final r = await _repo.sync();
      final snap = await _repo.loadLocal();
      signatures = snap.signatures;
      checkedAt = snap.checkedAt;
      _setMessage(
          r.hasChanges
              ? 'Mise a jour terminee : ${r.added} ajoutee(s), '
                  '${r.updated} modifiee(s), ${r.removed} supprimee(s).'
              : 'La base locale est deja a jour.',
          false);
    } catch (e) {
      if (!silentIfOffline) {
        _setMessage('Echec de la mise a jour (connexion ?) : $e', true);
      } else {
        _setMessage(
            'Hors ligne : utilisation de la copie locale (${signatures.length} signatures).',
            false);
      }
    } finally {
      isUpdating = false;
      notifyListeners();
    }
  }

  void _setMessage(String m, bool error) {
    message = m;
    messageIsError = error;
  }
}
