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
          Text('Scan des logiciels installes',
              style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          vm.folder ?? 'Aucun dossier selectionne',
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                              fontStyle: vm.folder == null
                                  ? FontStyle.italic
                                  : FontStyle.normal),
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
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      const Text('Profondeur :'),
                      const SizedBox(width: 8),
                      DropdownButton<int>(
                        value: vm.depth,
                        items: const [
                          DropdownMenuItem(value: 1, child: Text('1 niveau')),
                          DropdownMenuItem(value: 2, child: Text('2 niveaux')),
                          DropdownMenuItem(value: 3, child: Text('3 niveaux')),
                        ],
                        onChanged: vm.isScanning
                            ? null
                            : (v) => vm.setDepth(v ?? 1),
                      ),
                      const Spacer(),
                      Text('${sigs.signatures.length} signature(s) locale(s)'),
                      const SizedBox(width: 16),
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
                  if (vm.isScanning) ...[
                    const SizedBox(height: 16),
                    LinearProgressIndicator(value: vm.progress),
                    const SizedBox(height: 6),
                    Text(
                      '${vm.done}/${vm.total}  ${vm.currentPath}',
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ],
              ),
            ),
          ),
          if (vm.error != null)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(vm.error!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error)),
            ),
          const SizedBox(height: 16),
          if (vm.hasScanned) _Summary(vm: vm),
          const SizedBox(height: 8),
          Expanded(
            child: vm.hasScanned && vm.findings.isEmpty
                ? const Center(
                    child: Text('Aucun logiciel vulnerable detecte.',
                        style: TextStyle(fontSize: 16)))
                : ListView.builder(
                    itemCount: vm.findings.length,
                    itemBuilder: (_, i) {
                      final f = vm.findings[i];
                      final s = f.signature;
                      return Card(
                        child: ListTile(
                          leading: Icon(Icons.warning_amber_rounded,
                              color: severityColor(s.severity), size: 32),
                          title: Row(
                            children: [
                              Text('${s.softwareName} ${s.version}',
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold)),
                              const SizedBox(width: 10),
                              SeverityChip(s.severity),
                              const SizedBox(width: 10),
                              Text(s.cveId),
                            ],
                          ),
                          subtitle: Text(
                              '${f.folderPath}\n${s.description}\nCorrespondance : ${f.score}% (${f.foundCount}/${s.paths.length} elements)'),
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
      style: Theme.of(context)
          .textTheme
          .titleMedium
          ?.copyWith(color: n > 0 ? const Color(0xFFB71C1C) : Colors.green[800]),
    );
  }
}
