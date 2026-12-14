import 'dart:io';

import 'package:path/path.dart' as p;

import '../models/finding.dart';
import '../models/signature.dart';

class ScanReport {
  final List<Finding> findings;
  final int foldersScanned;
  final bool cancelled;
  const ScanReport(this.findings, this.foldersScanned, this.cancelled);
}

/// Parcourt un dossier racine (ex: C:\Program Files) et compare chaque
/// sous-dossier d'installation aux signatures.
class ScannerService {
  Future<ScanReport> scan({
    required String root,
    required List<Signature> signatures,
    int maxDepth = 1,
    void Function(String current, int done, int total)? onProgress,
    bool Function()? isCancelled,
  }) async {
    final candidates = await _candidates(Directory(root), maxDepth);
    final findings = <Finding>[];
    var done = 0;

    for (final dir in candidates) {
      if (isCancelled?.call() ?? false) {
        return ScanReport(_sorted(findings), done, true);
      }
      onProgress?.call(dir.path, done, candidates.length);

      for (final sig in signatures) {
        final f = _match(dir, sig);
        if (f != null) findings.add(f);
      }
      done++;
      // Laisse l'interface se rafraichir.
      await Future<void>.delayed(Duration.zero);
    }
    onProgress?.call('', done, candidates.length);
    return ScanReport(_sorted(findings), done, false);
  }

  Finding? _match(Directory dir, Signature sig) {
    final parts = sig.paths.where((e) => e.trim().isNotEmpty).toList();
    if (parts.isEmpty) return null;

    var found = 0;
    for (final rel in parts) {
      final segments = rel.split('/').where((s) => s.isNotEmpty).toList();
      final full = p.joinAll([dir.path, ...segments]);
      if (FileSystemEntity.typeSync(full) != FileSystemEntityType.notFound) {
        found++;
      }
    }
    final score = (found * 100) ~/ parts.length;
    if (score >= sig.threshold) {
      return Finding(
        folderPath: dir.path,
        signature: sig,
        score: score,
        foundCount: found,
      );
    }
    return null;
  }

  /// Liste les dossiers candidats : ceux situes jusqu'a [maxDepth] niveaux
  /// sous la racine (profondeur 1 = sous-dossiers directs).
  Future<List<Directory>> _candidates(Directory root, int maxDepth) async {
    final out = <Directory>[];

    Future<void> walk(Directory d, int depth) async {
      if (depth > maxDepth) return;
      try {
        await for (final e in d.list(followLinks: false)) {
          if (e is Directory) {
            out.add(e);
            await walk(e, depth + 1);
          }
        }
      } on FileSystemException {
        // Dossier inaccessible (droits) : on l'ignore.
      }
    }

    await walk(root, 1);
    return out;
  }

  List<Finding> _sorted(List<Finding> l) {
    l.sort((a, b) {
      final c = b.signature.severityRank.compareTo(a.signature.severityRank);
      return c != 0 ? c : b.score.compareTo(a.score);
    });
    return l;
  }
}
