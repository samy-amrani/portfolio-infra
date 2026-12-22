# Lab Active Directory

Monter un petit domaine de test de A à Z, puis l'administrer comme en entreprise.
**Exercice de formation**, sur une machine virtuelle personnelle, sans aucune donnée réelle.

| # | Étape | Compétence | Statut |
|---|-------|------------|--------|
| 1 | Windows Server 2022 promu contrôleur de domaine `lab.local` (AD DS + DNS) | Installation AD | à faire |
| 2 | Arborescence d'OU par service, groupes de sécurité | Organisation de l'annuaire | à faire |
| 3 | Création de comptes avec [mon script CSV](../powershell-creation-comptes-ad/) | Automatisation | à faire |
| 4 | Dossier partagé avec droits par groupe (NTFS + partage) | Gestion des accès | à faire |
| 5 | GPO : lecteur réseau, fond d'écran, verrouillage de session après 10 min | Stratégies de groupe | à faire |
| 6 | Vérification avec `gpresult /r` et dépannage d'une GPO volontairement mal liée | Diagnostic | à faire |

Pour chaque étape terminée, j'ajouterai : ce que j'ai fait, une capture d'écran, et ce que j'ai appris.

## Arborescence prévue
```
lab.local
└── Utilisateurs
    ├── Comptabilite   (GRP-Comptabilite)
    ├── Direction      (GRP-Direction)
    └── Support        (GRP-Support-N2)
```
