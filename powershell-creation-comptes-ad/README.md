# Création de comptes Active Directory depuis un CSV (PowerShell)

Crée en une fois les comptes AD des nouveaux arrivants à partir d'un fichier CSV, les range dans la bonne OU et les ajoute à leurs groupes. Un rapport CSV indique, pour chaque ligne, si le compte a été créé, s'il existait déjà ou s'il y a eu une erreur.

Ce script est un prototype pour un domaine de test, `lab.local`. Les données sont fictives. Il n'a été testé qu'avec un Active Directory simulé ([tests automatiques](../tests/)), jamais sur un vrai domaine.

## Utilisation
```powershell
# 1. Simulation : affiche ce qui serait fait, sans rien créer
.\New-ComptesADDepuisCsv.ps1 -CsvUtilisateurs .\exemple_utilisateurs.csv -Domaine lab.local -WhatIf

# 2. Création réelle
.\New-ComptesADDepuisCsv.ps1 -CsvUtilisateurs .\exemple_utilisateurs.csv -Domaine lab.local
```

Format du CSV (séparateur `;`, groupes séparés par `|`) :

| Prenom | Nom | Service | Fonction | OU | Groupes |
|--------|-----|---------|----------|----|---------|
| Élodie | Le Gall | Comptabilité | Comptable | OU=Comptabilite,OU=Utilisateurs,DC=lab,DC=local | GRP-Comptabilite\|GRP-Imprimante-RDC |

Exemple de résultat :

```
Identifiant          Nom                           Statut                 Detail
-----------          ---                           ------                 ------
elodie.legall        Élodie Le Gall                Créé                   Groupes : GRP-Comptabilite, GRP-Imprimante-RDC
jean.exemple         Jean Exemple                  Existe déjà
marie-helene.dexempl Marie-Hélène D'Exemple-Fictif Erreur                 Introuvable dans l'AD : groupe GRP-Direction. Compte non créé.
                     Paul                          Erreur                 Champ manquant : Nom
```

## Choix de sécurité
- Les comptes sont créés **désactivés** : le technicien les active le jour de l'arrivée.
- Mot de passe **aléatoire** (générateur cryptographique), changement obligatoire à la première connexion. Aucun mot de passe n'est affiché ni écrit dans un fichier.
- Les droits sont donnés par des **groupes** (indiqués dans le CSV), pas directement sur l'utilisateur.
- Si l'identifiant ou l'UPN existe déjà, le compte n'est pas créé : un doublon se traite à la main.
- L'OU et les groupes sont vérifiés **avant** la création : si l'un manque, le compte n'est pas créé (pas de compte à moitié configuré).
- Mode simulation avec `-WhatIf` avant toute création.
- Identifiant limité à 20 caractères, la limite du `sAMAccountName`.
