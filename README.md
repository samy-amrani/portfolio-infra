# Samy Amrani · Portfolio infra / cloud

[![Tests](https://github.com/samy-amrani/portfolio-infra/actions/workflows/tests.yml/badge.svg?branch=main)](https://github.com/samy-amrani/portfolio-infra/actions/workflows/tests.yml)

Technicien N2, j'administre Active Directory, Entra ID et Microsoft 365 chez un client d'environ 950 collaborateurs. Je recherche une alternance en administration systèmes, réseaux et cloud en Île-de-France à partir de septembre 2027 (Licence pro Cybersécurité et DevOps, Université d'Évry Paris-Saclay).

## En bref
- Dans Active Directory : gestion des comptes, des groupes et des GPO
- Plus de 300 postes Windows 10/11 déployés avec Autopilot et SCCM
- Technicien N1/N2 depuis décembre 2024 chez des clients grands comptes
- Avant : BTS SIO option SISR et stage de 3 mois en supervision (Nagios, Cacti, OpenNMS, SNMP sur des équipements Cisco)

## Projets

Les données des projets sont fictives.

| Projet | Contenu | Statut |
|--------|---------|--------|
| [Création de comptes AD depuis un CSV](powershell-creation-comptes-ad/) | Script PowerShell : comptes désactivés par défaut, mot de passe aléatoire, `-WhatIf`, rapport | testé avec un AD simulé |
| [Procédures d'administration et de diagnostic](procedures/) | Arrivée et départ d'un collaborateur, compte AD verrouillé, partage inaccessible, poste sans réseau | terminé |
| [Schéma réseau d'une petite entreprise](schema-reseau/) | VLAN, SVI, ACL, Wi-Fi interne et invités, plan d'adressage | terminé |
| [PV de remise de matériel](powershell-pv-remise-materiel/) | Script PowerShell : à partir d'un CSV, crée un PV HTML et tient un journal (version de démo) | terminé |
| [Tests automatiques](tests/) | Les deux scripts PowerShell sont testés avec GitHub Actions à chaque modification | en place |

## Labs à faire

Ce sont des exercices guidés que je n'ai pas encore faits.

| Lab | Contenu |
|-----|---------|
| [Supervision](lab-supervision/) | Docker, Ansible, Prometheus et Grafana : deux serveurs Linux, une alerte en cas de panne |
| [Active Directory](lab-active-directory/) | Domaine de test en local (Samba AD sous Docker) : OU, groupes, comptes, partage, GPO |
| [Azure AZ-104](az-104-labs/) | RBAC, réseau virtuel et NSG, stockage, PowerShell, Bicep |

## Contact
[LinkedIn](https://www.linkedin.com/in/samy-amrani)
