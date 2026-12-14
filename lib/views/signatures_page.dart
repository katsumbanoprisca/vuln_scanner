import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../viewmodels/signature_viewmodel.dart';
import 'severity_style.dart';

class SignaturesPage extends StatelessWidget {
  const SignaturesPage({super.key});

  String _fmt(DateTime? d) {
    if (d == null) return 'jamais';
    final l = d.toLocal();
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(l.day)}/${two(l.month)}/${l.year} ${two(l.hour)}:${two(l.minute)}';
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<SignatureViewModel>();
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('Base de signatures',
                  style: Theme.of(context).textTheme.headlineSmall),
              const Spacer(),
              FilledButton.icon(
                onPressed: vm.isUpdating ? null : vm.update,
                icon: vm.isUpdating
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.sync),
                label: const Text('Mettre a jour'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text('${vm.signatures.length} signature(s) en local - '
              'derniere verification : ${_fmt(vm.checkedAt)}'),
          if (vm.message != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                vm.message!,
                style: TextStyle(
                    color: vm.messageIsError
                        ? Theme.of(context).colorScheme.error
                        : Colors.green[800]),
              ),
            ),
          const SizedBox(height: 12),
          Expanded(
            child: vm.signatures.isEmpty
                ? const Center(
                    child: Text(
                        'Aucune signature locale. Cliquez sur "Mettre a jour".'))
                : ListView.builder(
                    itemCount: vm.signatures.length,
                    itemBuilder: (_, i) {
                      final s = vm.signatures[i];
                      return Card(
                        child: ExpansionTile(
                          title: Row(children: [
                            Text('${s.softwareName} ${s.version}'),
                            const SizedBox(width: 10),
                            SeverityChip(s.severity),
                          ]),
                          subtitle: Text('${s.cveId} - ${s.description}'),
                          children: [
                            Padding(
                              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                              child: Align(
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  'Seuil : ${s.threshold}%\nElements attendus :\n'
                                  '${s.paths.map((e) => "  - $e").join("\n")}',
                                ),
                              ),
                            ),
                          ],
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
