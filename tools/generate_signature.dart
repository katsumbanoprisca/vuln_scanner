// Generateur de signatures.
//
// Analyse un dossier d'installation "modele" et produit :
//   - le tableau JSON des chemins relatifs (la signature)
//   - une requete SQL INSERT prete a coller dans Supabase
//
// Usage (depuis la racine du projet) :
//   dart run tools/generate_signature.dart <dossier> --name "Apache HTTP Server"
//        --version 2.4.49 --cve CVE-2021-41773 --severity critical
//        --desc "Description" [--max 20] [--threshold 100] [--out signature.sql]
import 'dart:convert';
import 'dart:io';

void usage() {
  stderr.writeln('Usage : dart run tools/generate_signature.dart <dossier> '
      '--name <nom> [--version <v>] [--cve <id>] '
      '[--severity low|medium|high|critical] [--desc <texte>] '
      '[--max 20] [--threshold 100] [--out fichier.sql]');
}

String sqlEsc(String s) => s.replaceAll("'", "''");

void main(List<String> args) {
  final opts = <String, String>{};
  final pos = <String>[];
  for (var i = 0; i < args.length; i++) {
    if (args[i].startsWith('--')) {
      if (i + 1 >= args.length) {
        stderr.writeln('Valeur manquante pour ${args[i]}');
        usage();
        exit(64);
      }
      opts[args[i].substring(2)] = args[++i];
    } else {
      pos.add(args[i]);
    }
  }
  if (pos.isEmpty || !opts.containsKey('name')) {
    usage();
    exit(64);
  }

  final dir = Directory(pos.first);
  if (!dir.existsSync()) {
    stderr.writeln('Dossier introuvable : ${pos.first}');
    exit(66);
  }

  final root = dir.absolute.path;
  final rels = <String>[];
  for (final e in dir.absolute.listSync(recursive: true, followLinks: false)) {
    if (e is File) {
      var rel = e.path.substring(root.length).replaceAll('\\', '/');
      while (rel.startsWith('/')) {
        rel = rel.substring(1);
      }
      rels.add(rel);
    }
  }
  rels.sort();

  final max = int.tryParse(opts['max'] ?? '') ?? 20;
  var chosen = rels;
  if (rels.length > max && max > 0) {
    // On garde max elements repartis dans la liste triee.
    chosen = [for (var i = 0; i < max; i++) rels[i * rels.length ~/ max]];
  }

  final severity = opts['severity'] ?? 'medium';
  const allowed = ['low', 'medium', 'high', 'critical'];
  if (!allowed.contains(severity)) {
    stderr.writeln('Severite invalide : $severity (${allowed.join("|")})');
    exit(64);
  }
  final threshold = int.tryParse(opts['threshold'] ?? '') ?? 100;
  final pathsJson = jsonEncode(chosen);

  final sql = StringBuffer()
    ..writeln('insert into public.signatures')
    ..writeln('  (software_name, version, cve_id, severity, description, '
        'paths, match_threshold)')
    ..writeln('values')
    ..writeln("('${sqlEsc(opts['name']!)}', '${sqlEsc(opts['version'] ?? '')}', "
        "'${sqlEsc(opts['cve'] ?? '')}', '$severity', "
        "'${sqlEsc(opts['desc'] ?? '')}', "
        "'${sqlEsc(pathsJson)}'::jsonb, $threshold);");

  stdout.writeln('--- Signature JSON (${chosen.length} element(s)) ---');
  stdout.writeln(pathsJson);
  stdout.writeln('--- Requete SQL ---');
  stdout.write(sql);

  if (opts.containsKey('out')) {
    File(opts['out']!).writeAsStringSync(sql.toString());
    stdout.writeln('\nSQL ecrit dans ${opts['out']}');
  }
}
