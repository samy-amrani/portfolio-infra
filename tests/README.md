# Tests automatiques

À chaque modification, [GitHub Actions](../.github/workflows/tests.yml) lance ces contrôles sous **Windows PowerShell 5.1** et **PowerShell 7** :

| Fichier | Ce qui est vérifié |
|---------|--------------------|
| [Scripts.Tests.ps1](Scripts.Tests.ps1) | Tous les scripts : syntaxe, encodage, règles PSScriptAnalyzer, paramètres existants |
| [New-PVRemiseMateriel.Tests.ps1](New-PVRemiseMateriel.Tests.ps1) | Contenu du PV, accents, champs manquants, annulation si le journal échoue |
| [New-ComptesADDepuisCsv.Tests.ps1](New-ComptesADDepuisCsv.Tests.ps1) | Comptes désactivés, identifiants, doublons, groupe absent, `-WhatIf` |

Un deuxième contrôle compile le [modèle Bicep](../az-104-labs/environnement.bicep). Un troisième démarre le [lab de supervision](../lab-supervision/), le configure avec Ansible et vérifie qu'une panne déclenche bien l'alerte. Un quatrième monte le [lab Active Directory local](../lab-active-directory/) et contrôle le domaine.

**Limite :** pour les scripts PowerShell, l'Active Directory est simulé et rien n'est déployé sur Azure. Ces tests vérifient la logique des scripts, pas leur résultat sur un vrai environnement.

```powershell
./tests/Lancer-Tests.ps1
```
