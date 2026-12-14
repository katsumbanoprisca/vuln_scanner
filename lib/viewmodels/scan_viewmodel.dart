import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';

import '../models/finding.dart';
import '../models/signature.dart';
import '../services/scanner_service.dart';

/// ViewModel du scan : etat de l'ecran + logique de pilotage du scanner.
class ScanViewModel extends ChangeNotifier {
  ScanViewModel(this._scanner);

  final ScannerService _scanner;

  String? folder;
  int depth = 1;
  bool isScanning = false;
  bool _cancel = false;

  String currentPath = '';
  int done = 0;
  int total = 0;

  bool hasScanned = false;
  bool wasCancelled = false;
  int foldersScanned = 0;
  List<Finding> findings = [];
  String? error;

  double? get progress => total == 0 ? null : done / total;

  Future<void> pickFolder() async {
    final path = await FilePicker.platform.getDirectoryPath(
      dialogTitle: 'Choisir le dossier d\'installation a scanner',
    );
    if (path != null) {
      folder = path;
      notifyListeners();
    }
  }

  void setDepth(int d) {
    depth = d;
    notifyListeners();
  }

  void cancel() => _cancel = true;

  Future<void> startScan(List<Signature> signatures) async {
    if (folder == null || isScanning) return;
    if (signatures.isEmpty) {
      error = 'La base de signatures locale est vide : faites d\'abord une mise a jour.';
      notifyListeners();
      return;
    }
    isScanning = true;
    _cancel = false;
    error = null;
    findings = [];
    done = 0;
    total = 0;
    hasScanned = false;
    notifyListeners();

    try {
      final report = await _scanner.scan(
        root: folder!,
        signatures: signatures,
        maxDepth: depth,
        isCancelled: () => _cancel,
        onProgress: (cur, d, t) {
          currentPath = cur;
          done = d;
          total = t;
          notifyListeners();
        },
      );
      findings = report.findings;
      foldersScanned = report.foldersScanned;
      wasCancelled = report.cancelled;
      hasScanned = true;
    } catch (e) {
      error = 'Erreur pendant le scan : $e';
    } finally {
      isScanning = false;
      notifyListeners();
    }
  }
}
