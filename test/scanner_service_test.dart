import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:vuln_scanner/models/signature.dart';
import 'package:vuln_scanner/services/scanner_service.dart';

void main() {
  test('detecte un dossier correspondant a une signature', () async {
    final tmp = await Directory.systemTemp.createTemp('scan_test');
    final app = Directory('${tmp.path}/FakeApp')..createSync();
    Directory('${app.path}/bin').createSync();
    File('${app.path}/bin/fake.exe').writeAsStringSync('x');
    File('${app.path}/readme.txt').writeAsStringSync('x');
    Directory('${tmp.path}/Autre').createSync();

    final sig = Signature(
      id: '1',
      softwareName: 'FakeApp',
      version: '1.0',
      cveId: 'CVE-TEST',
      severity: 'high',
      description: 'test',
      paths: const ['bin/fake.exe', 'readme.txt'],
      threshold: 100,
      isActive: true,
      updatedAt: DateTime.utc(2026),
    );

    final report = await ScannerService()
        .scan(root: tmp.path, signatures: [sig], maxDepth: 1);
    expect(report.findings.length, 1);
    expect(p.basename(report.findings.first.folderPath), 'FakeApp');
    expect(report.foldersScanned, 2);

    await tmp.delete(recursive: true);
  });
}
