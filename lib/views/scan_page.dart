import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../viewmodels/scan_viewmodel.dart';
import '../viewmodels/signature_viewmodel.dart';
import 'severity_style.dart';

class ScanPage extends StatelessWidget {
  const ScanPage({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ScanViewModel>();
    final sigs = context.watch<SignatureViewModel>();

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Scan des logiciels installes',
            style: Theme.of(context).textTheme.headlineSmall,
          ),

          const SizedBox(height: 16),

          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // SELECTION DU DOSSIER
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          vm.folder ?? 'Aucun dossier selectionne',
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontStyle: vm.folder == null
                                ? FontStyle.italic
                                : FontStyle.normal,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      OutlinedButton.icon(
                        onPressed: vm.isScanning ? null : vm.pickFolder,
                        icon: const Icon(Icons.folder_open),
                        label: const Text('Parcourir...'),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // PARAMETRES ET BOUTON DE SCAN
                  Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      const Text('Profondeur :'),

                      DropdownButton<int>(
                        value: vm.depth,
                        items: const [
                          DropdownMenuItem(
                            value: 1,
                            child: Text('1 niveau'),
                          ),
                          DropdownMenuItem(
                            value: 2,
                            child: Text('2 niveaux'),
                          ),
                          DropdownMenuItem(
                            value: 3,
                            child: Text('3 niveaux'),
                          ),
                        ],
                        onChanged: vm.isScanning
                            ? null
                            : (v) => vm.setDepth(v ?? 1),
                      ),

                      Text(
                        '${sigs.signatures.length} signature(s) locale(s)',
                      ),

                      if (!vm.isScanning)
                        FilledButton.icon(
                          onPressed: vm.folder == null
                              ? null
                              : () => vm.startScan(sigs.signatures),
                          icon: const Icon(Icons.search),
                          label: const Text('Lancer le scan'),
                        )
                      else
                        FilledButton.tonalIcon(
                          onPressed: vm.cancel,
                          icon: const Icon(Icons.stop),
                          label: const Text('Annuler'),
                        ),
                    ],
                  ),

                  // PROGRESSION DU SCAN
                  if (vm.isScanning) ...[
                    const SizedBox(height: 16),

                    LinearProgressIndicator(
                      value: vm.progress,
                    ),

                    const SizedBox(height: 6),

                    Text(
                      '${vm.done}/${vm.total}  ${vm.currentPath}',
                      overflow: TextOverflow.ellipsis,
                      maxLines: 2,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ],
              ),
            ),
          ),

          // MESSAGE D'ERREUR
          if (vm.error != null)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(
                vm.error!,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.error,
                ),
              ),
            ),

          const SizedBox(height: 16),

          // RESUME DU SCAN
          if (vm.hasScanned) _Summary(vm: vm),

          const SizedBox(height: 8),

          // LISTE DES RESULTATS
          Expanded(
            child: vm.hasScanned && vm.findings.isEmpty
                ? const Center(
                    child: Text(
                      'Aucun logiciel vulnerable detecte.',
                      style: TextStyle(fontSize: 16),
                    ),
                  )
                : ListView.builder(
                    itemCount: vm.findings.length,
                    itemBuilder: (_, i) {
                      final f = vm.findings[i];
                      final s = f.signature;

                      return Card(
                        child: ListTile(
                          leading: Icon(
                            Icons.warning_amber_rounded,
                            color: severityColor(s.severity),
                            size: 32,
                          ),

                          title: Wrap(
                            crossAxisAlignment: WrapCrossAlignment.center,
                            spacing: 10,
                            runSpacing: 8,
                            children: [
                              Text(
                                '${s.softwareName} ${s.version}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              SeverityChip(s.severity),
                              Text(s.cveId),
                            ],
                          ),

                          subtitle: Text(
                            '${f.folderPath}\n'
                            '${s.description}\n'
                            'Correspondance : ${f.score}% '
                            '(${f.foundCount}/${s.paths.length} elements)',
                            maxLines: 5,
                            overflow: TextOverflow.ellipsis,
                          ),

                          isThreeLine: true,
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

// RESUME DES RESULTATS
class _Summary extends StatelessWidget {
  const _Summary({required this.vm});

  final ScanViewModel vm;

  @override
  Widget build(BuildContext context) {
    final n = vm.findings.length;

    return Text(
      '${vm.wasCancelled ? "Scan annule - " : ""}'
      '${vm.foldersScanned} dossier(s) analyse(s), '
      '$n vulnerabilite(s) detectee(s).',
      style: Theme.of(context).textTheme.titleMedium?.copyWith(
            color: n > 0
                ? const Color(0xFFB71C1C)
                : Colors.green[800],
          ),
    );
  }
}