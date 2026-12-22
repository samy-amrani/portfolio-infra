# PV de remise de matériel (PowerShell)

Génère un procès-verbal de remise de matériel informatique (HTML imprimable en PDF) à partir d'un fichier CSV, et garde un journal des remises.

**Contexte :** en poste de technicien N2, j'ai écrit un script PowerShell pour produire les PV de remise de matériel. Ce dossier en est une **version de démonstration réécrite**, sans code ni données d'entreprise. Toutes les données sont fictives.

## Utilisation
```powershell
.\New-PVRemiseMateriel.ps1 -Utilisateur "Jean Exemple" -Service "Comptabilité" `
    -CsvMateriel .\exemple_materiel.csv -Technicien "Technicien Demo"
```
Option : `-Reserves "Rayure sur le capot"` pour noter un défaut constaté à la remise (sinon « Aucune »).

![Exemple de PV généré](exemple_pv.png)

Résultat : `PV\PV-AAAAMMJJ-HHMMSS-mmm.html` et une ligne par équipement dans `journal_remises.csv`. Si le journal ne peut pas être écrit, le PV est supprimé et le script s'arrête avec un message clair.

## Ce que montre ce script
- Paramètres obligatoires et contrôle des données d'entrée
- Lecture / écriture CSV (`Import-Csv`, `Export-Csv`)
- Génération d'un document HTML (avec échappement des caractères)
- Gestion d'erreurs (`$ErrorActionPreference = 'Stop'`, `try` / `catch`, `throw`) et annulation du PV si le journal échoue
