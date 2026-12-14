import 'package:flutter_test/flutter_test.dart';
import 'package:vuln_scanner/main.dart';

void main() {
  testWidgets('Vuln Scanner application starts correctly',
      (WidgetTester tester) async {

    // Construire et lancer l'application
    await tester.pumpWidget(const VulnScannerApp());

    // Vérifier que l'application est bien démarrée
    expect(find.byType(VulnScannerApp), findsOneWidget);
  });
}