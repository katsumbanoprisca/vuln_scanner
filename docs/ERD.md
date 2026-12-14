# Modele de donnees (ERD)

Ce schema est fourni comme base : a vous de le **redessiner dans votre rapport**
(draw.io, dbdiagram.io...) et de l'expliquer avec vos mots.

```mermaid
erDiagram
    SIGNATURES {
        uuid        id PK
        text        software_name
        text        version
        text        cve_id
        text        severity "low|medium|high|critical"
        text        description
        jsonb       paths "liste des chemins relatifs"
        int         match_threshold "1..100 (%)"
        boolean     is_active "suppression logique"
        timestamptz created_at
        timestamptz updated_at "mis a jour par trigger"
    }
```

## Copie locale (fichier `signatures.json`)

```
{
  "last_sync":  "<plus grand updated_at recu>",
  "checked_at": "<derniere verification reussie>",
  "signatures": [ { ...memes champs que la table... } ]
}
```

## Pistes d'amelioration pour le rapport (normalisation)

- Table `softwares (id, name, vendor)` liee a `signatures` (N-1).
- Table `signature_paths (id, signature_id FK, rel_path, is_dir)` a la place de la colonne jsonb.
- Table `scan_history` en local pour garder l'historique des scans.

## Maquettes a reproduire dans le rapport

1. **Ecran Scan** : champ dossier + bouton "Parcourir", liste deroulante de profondeur,
   bouton "Lancer le scan", barre de progression, liste des vulnerabilites (nom, version,
   CVE, gravite coloree, chemin, % de correspondance).
2. **Ecran Signatures** : bouton "Mettre a jour", date de derniere verification,
   message de resultat, liste extensible des signatures avec leurs chemins.
