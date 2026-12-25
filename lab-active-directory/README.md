# Lab Active Directory

Un domaine de test, `lab.local`, pour pratiquer les OU, les groupes, les partages et les GPO. Exercice de formation, données fictives.

| Version | Où | Statut |
|---------|----|--------|
| [Locale](#version-locale) | Docker, sur un PC ou un Mac : contrôleur de domaine **Samba AD** et serveur membre | lab guidé, à faire |
| [Azure](#version-azure) | Deux machines virtuelles **Windows Server** | à faire, scripts prêts, jamais déployés |

## Version locale

```mermaid
flowchart LR
    subgraph Réseau du lab 10.30.1.0/24
        SRV01[SRV01 · 10.30.1.5<br/>serveur membre, partage Compta]
        DC01[DC01 · 10.30.1.4<br/>annuaire, Kerberos, DNS, GPO]
        SRV01 -->|DNS, Kerberos, LDAP| DC01
    end
```

Il faut Docker avec Compose. Aucun port n'est ouvert vers l'extérieur.

```bash
cd local
./monter.sh          # domaine, OU, groupes, comptes, partage et GPO
./verifier.sh        # 9 contrôles, du DNS au verrouillage de compte
./panne.sh hasard    # provoque une panne à diagnostiquer
./panne.sh reparer
docker compose down  # ajouter -v pour effacer le domaine
```

| Étape | Ce qu'elle met en place |
|-------|-------------------------|
| [Démarrage](local/docker-compose.yml) | Domaine `lab.local`, SRV01 joint au domaine |
| [1. Structure](local/etapes/1-structure.sh) | OU, groupes de sécurité, verrouillage après 3 mauvais mots de passe |
| [2. Comptes](local/etapes/2-comptes.py) | Comptes créés depuis le [même CSV que le script PowerShell](../powershell-creation-comptes-ad/), désactivés par défaut |
| [3. Partage](local/etapes/3-partage.sh) | Partage `Compta`, réservé au groupe `GRP-Comptabilite` |
| [4. GPO](local/etapes/4-gpo.sh) | Verrouillage de la session après 10 minutes, liée à l'OU `Utilisateurs` |

**Test automatique :** à chaque modification, GitHub Actions monte le domaine sur processeurs x64 et ARM, lance les contrôles, puis vérifie que deux pannes (DNS et GPO) sont bien détectées.

**Limites :**
- Samba AD reprend les protocoles d'Active Directory (LDAP, Kerberos, DNS, SMB, GPO), mais ce n'est pas Windows Server : les commandes sont celles de `samba-tool`, pas du module PowerShell.
- SRV01 est sous Linux. La GPO est créée, liée et ciblée, mais son effet ne se voit que sur un poste Windows.
- Un seul contrôleur de domaine et un mot de passe de démo : acceptable pour un lab, pas en production.

## Version Azure

Les scripts sont écrits et leur syntaxe est vérifiée. Cette version n'a pas encore été montée.

| # | Étape | Où | Compétence | Statut |
|---|-------|----|------------|--------|
| 1 | [Créer DC01 et SRV01](1-Creer-VM.ps1), RDP limité à mon adresse IP | Cloud Shell | Réseau Azure | à faire |
| 2 | [Promouvoir DC01](2-Installer-Domaine.ps1) en contrôleur du domaine `lab.local` (AD DS + DNS) | DC01 | Installation AD | à faire |
| 3 | [OU, groupes de sécurité et DNS](3-Structure-Domaine.ps1) | DC01 | Organisation de l'annuaire | à faire |
| 4 | Comptes avec [le script CSV](../powershell-creation-comptes-ad/), d'abord en `-WhatIf` | DC01 | Automatisation | à faire |
| 5 | [Partage Compta et GPO de verrouillage](4-Partage-Gpo.ps1), puis GPO du lecteur `S:` à la main | DC01 | Droits et stratégies de groupe | à faire |
| 6 | Joindre SRV01 au domaine, se connecter avec un compte créé, vérifier avec `gpresult /r` | SRV01 | Vérification | à faire |
| 7 | Déplacer le lien de la GPO sur la mauvaise OU, retrouver la panne, corriger | DC01 / SRV01 | Diagnostic | à faire |

### Architecture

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

### Déroulé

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
