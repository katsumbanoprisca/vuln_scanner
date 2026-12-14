import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../models/local_snapshot.dart';
import '../models/signature.dart';

/// Copie locale de la base de signatures (fichier JSON).
/// Elle permet de scanner meme sans connexion internet.
class LocalSignatureStore {
  Future<File> _file() async {
    final dir = await getApplicationSupportDirectory();
    await dir.create(recursive: true);
    return File(p.join(dir.path, 'signatures.json'));
  }

  Future<LocalSnapshot> read() async {
    try {
      final f = await _file();
      if (!await f.exists()) return const LocalSnapshot();
      final m = jsonDecode(await f.readAsString()) as Map<String, dynamic>;
      return LocalSnapshot(
        lastSync: m['last_sync'] == null
            ? null
            : DateTime.parse(m['last_sync'] as String),
        checkedAt: m['checked_at'] == null
            ? null
            : DateTime.parse(m['checked_at'] as String),
        signatures: (m['signatures'] as List)
            .map((e) => Signature.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
    } catch (_) {
      // Fichier corrompu : on repart d'une base vide, la synchro la refera.
      return const LocalSnapshot();
    }
  }

  Future<void> write(LocalSnapshot s) async {
    final f = await _file();
    final data = {
      'last_sync': s.lastSync?.toUtc().toIso8601String(),
      'checked_at': s.checkedAt?.toUtc().toIso8601String(),
      'signatures': s.signatures.map((e) => e.toJson()).toList(),
    };
    await f.writeAsString(jsonEncode(data));
  }
}
