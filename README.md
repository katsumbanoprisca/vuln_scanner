# Scanner de logiciels vulnerables (Flutter desktop + Supabase, MVVM)

Application desktop (Windows / Linux) qui scanne un dossier d'installation et
detecte les logiciels vulnerables en comparant la **structure de leurs
dossiers** a des **signatures** stockees dans Supabase (copie locale mise a jour
automatiquement).

## Architecture MVVM

```
lib/
  models/       Signature, Finding, LocalSnapshot   (donnees)
  services/     scanner_service, remote_signature_service (Supabase),
                local_signature_store (JSON local), signature_repository (synchro)
  viewmodels/   scan_viewmodel, signature_viewmodel (ChangeNotifier)
  views/        home_page, scan_page, signatures_page (widgets, sans logique metier)
  config/       supabase_config.dart
```

## Installation

1. Creer les dossiers de plateforme (une seule fois) :
   ```
   flutter create --platforms=windows,linux .
   flutter pub get
   ```
2. Supabase :
   - creer un projet sur https://supabase.com
   - SQL Editor : coller et executer `supabase/schema.sql` (table, trigger, RLS, donnees de test)
   - Project Settings > API : copier l'URL et la cle `anon`
   - les coller dans `lib/config/supabase_config.dart`
3. Lancer : `flutter run -d windows` (ou `-d linux`)
4. Onglet **Signatures** > "Mettre a jour" (fait aussi automatiquement au demarrage).
5. Onglet **Scan** > Parcourir > choisir le dossier `test_samples` > "Lancer le scan".

Resultat attendu : Apache 2.4.49, OpenSSL 1.0.1f et Log4j 2.14.1 detectes ;
`Log4j_partiel_66pct` detecte (seuil 66 %) ; `Apache_2.4.58_corrige` et les
logiciels sains non detectes.

Test unitaire du scanner : `flutter test`

## Mise a jour des signatures
Synchronisation **incrementale** : le client demande uniquement les lignes dont
`updated_at` est plus recent que sa derniere synchro. Un trigger SQL met a jour
`updated_at` a chaque modification ; une signature retiree est mise a
`is_active = false` et supprimee de la copie locale.

## Creer une signature
```
dart run tools/generate_signature.dart test_samples/Apache_2.4.49_VULNERABLE ^
  --name "Apache HTTP Server" --version 2.4.49 --cve CVE-2021-41773 ^
  --severity critical --desc "RCE" --max 20
```
(`^` = continuation PowerShell/cmd ; utilisez `\` sous Linux.) Collez le SQL
produit dans l'editeur SQL de Supabase.

## Remise
- Lien GitHub du projet (ce depot)
- Rapport redige par vous : ERD (`docs/ERD.md` comme base), maquettes, cheminement.
