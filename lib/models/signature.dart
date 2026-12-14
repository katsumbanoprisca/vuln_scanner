/// Une signature = la "structure attendue" du dossier d'installation
/// d'un logiciel vulnerable (liste de chemins relatifs).
class Signature {
  final String id;
  final String softwareName;
  final String version;
  final String cveId;
  final String severity; // low | medium | high | critical
  final String description;
  final List<String> paths;
  final int threshold; // % de chemins devant etre presents (1..100)
  final bool isActive;
  final DateTime updatedAt;

  const Signature({
    required this.id,
    required this.softwareName,
    required this.version,
    required this.cveId,
    required this.severity,
    required this.description,
    required this.paths,
    required this.threshold,
    required this.isActive,
    required this.updatedAt,
  });

  factory Signature.fromJson(Map<String, dynamic> j) => Signature(
        id: j['id'].toString(),
        softwareName: j['software_name'] as String,
        version: (j['version'] ?? '') as String,
        cveId: (j['cve_id'] ?? '') as String,
        severity: (j['severity'] ?? 'medium') as String,
        description: (j['description'] ?? '') as String,
        paths: List<String>.from(j['paths'] as List),
        threshold: (j['match_threshold'] ?? 100) as int,
        isActive: (j['is_active'] ?? true) as bool,
        updatedAt: DateTime.parse(j['updated_at'] as String),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'software_name': softwareName,
        'version': version,
        'cve_id': cveId,
        'severity': severity,
        'description': description,
        'paths': paths,
        'match_threshold': threshold,
        'is_active': isActive,
        'updated_at': updatedAt.toUtc().toIso8601String(),
      };

  /// Pour trier : plus grand = plus grave.
  int get severityRank {
    switch (severity) {
      case 'critical':
        return 4;
      case 'high':
        return 3;
      case 'medium':
        return 2;
      default:
        return 1;
    }
  }
}
