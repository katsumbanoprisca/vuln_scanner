import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'config/supabase_config.dart';
import 'services/scanner_service.dart';
import 'services/signature_repository.dart';
import 'viewmodels/scan_viewmodel.dart';
import 'viewmodels/signature_viewmodel.dart';
import 'views/home_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (SupabaseConfig.isConfigured) {
    await Supabase.initialize(
      url: SupabaseConfig.url,
      // ignore: deprecated_member_use
      anonKey: SupabaseConfig.anonKey,
    );
  }

  runApp(const VulnScannerApp());
}

class VulnScannerApp extends StatelessWidget {
  const VulnScannerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => SignatureViewModel(SignatureRepository())..init(),
        ),
        ChangeNotifierProvider(create: (_) => ScanViewModel(ScannerService())),
      ],
      child: MaterialApp(
        title: 'Scanner de vulnerabilites',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
          useMaterial3: true,
        ),
        home: const HomePage(),
        
      ),
    );
  }
}
