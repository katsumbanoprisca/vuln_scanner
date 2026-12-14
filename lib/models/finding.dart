import 'signature.dart';

/// Une detection : un dossier du disque qui correspond a une signature.
class Finding {
  final String folderPath;
  final Signature signature;
  final int score; // % de chemins retrouves
  final int foundCount;

  const Finding({
    required this.folderPath,
    required this.signature,
    required this.score,
    required this.foundCount,
  });
}
