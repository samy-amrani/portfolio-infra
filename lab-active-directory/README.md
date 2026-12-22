# Lab Active Directory

Monter un petit domaine de test de A à Z, puis l'administrer comme en entreprise.
**Exercice de formation**, sur deux machines virtuelles Azure personnelles, sans aucune donnée réelle.

**État actuel :** les scripts sont écrits et leur syntaxe est vérifiée. Le lab n'a pas encore été monté.

| # | Étape | Où | Compétence | Statut |
|---|-------|----|------------|--------|
| 1 | [Créer DC01 et SRV01](1-Creer-VM.ps1), RDP limité à mon adresse IP | Cloud Shell | Réseau Azure | 📋 prévu |
| 2 | [Promouvoir DC01](2-Installer-Domaine.ps1) en contrôleur du domaine `lab.local` (AD DS + DNS) | DC01 | Installation AD | 📋 prévu |
| 3 | [OU, groupes de sécurité et DNS](3-Structure-Domaine.ps1) | DC01 | Organisation de l'annuaire | 📋 prévu |
| 4 | Comptes avec [mon script CSV](../powershell-creation-comptes-ad/), d'abord en `-WhatIf` | DC01 | Automatisation | 📋 prévu |
| 5 | [Partage Compta et GPO de verrouillage](4-Partage-Gpo.ps1), puis GPO du lecteur `S:` à la main | DC01 | Droits et stratégies de groupe | 📋 prévu |
| 6 | Joindre SRV01 au domaine, se connecter avec un compte créé, vérifier avec `gpresult /r` | SRV01 | Vérification | 📋 prévu |
| 7 | Déplacer le lien de la GPO sur la mauvaise OU, retrouver la panne, corriger | DC01 / SRV01 | Diagnostic | 📋 prévu |

## Architecture

```mermaid
flowchart LR
    PC[Mon poste] -->|RDP, mon IP seulement| DC01
    subgraph vnet-labad 10.30.1.0/24
        DC01[DC01 · 10.30.1.4<br/>AD DS, DNS, partage Compta]
        SRV01[SRV01 · 10.30.1.5<br/>serveur membre, sans IP publique]
        SRV01 -->|DNS, Kerberos, GPO| DC01
        DC01 -->|RDP interne| SRV01
    end
```

```
lab.local
├── Utilisateurs
│   ├── Comptabilite
│   ├── Direction
│   └── Support
└── Groupes
    ├── GRP-Comptabilite
    ├── GRP-Direction
    ├── GRP-Support-N2
    └── GRP-Imprimante-RDC
```

## Déroulé

**Étape 1, dans [Cloud Shell](https://shell.azure.com)** (dépôt déjà cloné, voir les [exercices Azure](../az-104-labs/)) :

```powershell
cd ~/portfolio-infra/lab-active-directory
./1-Creer-VM.ps1 -MonIp <mon adresse IPv4>
./1-Creer-VM.ps1 -Pause       # entre deux séances
./1-Creer-VM.ps1 -Reprendre
./1-Creer-VM.ps1 -Nettoyer    # à la fin
```

**Étapes 2 à 5, sur DC01**, dans PowerShell en administrateur :

```powershell
Invoke-WebRequest https://github.com/samy-amrani/portfolio-infra/archive/refs/heads/main.zip -OutFile C:\lab.zip -UseBasicParsing
Expand-Archive C:\lab.zip C:\ ; Get-ChildItem C:\portfolio-infra-main -Recurse | Unblock-File
cd C:\portfolio-infra-main\lab-active-directory

.\2-Installer-Domaine.ps1     # redémarre le serveur
.\3-Structure-Domaine.ps1

cd ..\powershell-creation-comptes-ad
.\New-ComptesADDepuisCsv.ps1 -CsvUtilisateurs .\exemple_utilisateurs.csv -Domaine lab.local -WhatIf
.\New-ComptesADDepuisCsv.ps1 -CsvUtilisateurs .\exemple_utilisateurs.csv -Domaine lab.local

cd ..\lab-active-directory
.\4-Partage-Gpo.ps1
```

GPO du lecteur réseau, dans la console **Gestion des stratégies de groupe** (`gpmc.msc`) : nouvelle GPO `GPO-Lecteur-Compta` liée à l'OU `Comptabilite`, puis Configuration utilisateur > Préférences > Paramètres Windows > Mappages de lecteurs > `S:` vers `\\DC01\Compta`.

**Étape 6, sur SRV01**, en RDP depuis DC01 (`mstsc /v:10.30.1.5`) :

```powershell
Add-Computer -DomainName lab.local -Credential LAB\adminlab -Restart

# Après le redémarrage : autoriser le groupe à ouvrir une session RDP (S-1-5-32-555 = Utilisateurs du Bureau à distance)
Add-LocalGroupMember -SID S-1-5-32-555 -Member 'LAB\GRP-Comptabilite'
```

Les comptes sont créés désactivés, avec un mot de passe inconnu à changer. Sur DC01, réinitialiser celui d'`elodie.legall` **sans** cocher « L'utilisateur doit changer le mot de passe » (sinon la connexion RDP est refusée), puis activer le compte. Ouvrir ensuite une session sur SRV01 et vérifier :

```powershell
gpresult /r            # GPO-Lecteur-Compta et GPO-Verrouillage-10min dans les paramètres utilisateur
net use                # S: vers \\DC01\Compta
```

Quand une étape est faite, son compte rendu ([modèle](../az-104-labs/MODELE_COMPTE_RENDU.md)) est ajouté ici avec les captures.
