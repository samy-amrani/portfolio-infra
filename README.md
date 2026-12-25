# Samy Amrani · Portfolio infra / cloud

[![Tests](https://github.com/samy-amrani/portfolio-infra/actions/workflows/tests.yml/badge.svg?branch=main)](https://github.com/samy-amrani/portfolio-infra/actions/workflows/tests.yml)

Technicien informatique N2, je recherche une alternance en administration systèmes, réseaux et cloud à partir de septembre 2027 (Licence pro Cybersécurité et DevOps, Université d'Évry Paris-Saclay, Île-de-France).

## En bref
- Technicien N1/N2 depuis décembre 2024 chez des clients grands comptes, dont un d'environ 950 collaborateurs
- En poste, je gère notamment les comptes et groupes Active Directory, les GPO, Entra ID et Microsoft 365 ; environ 90 incidents N2 par mois en autonomie
- Plus de 300 postes Windows 10/11 déployés chez mon client actuel ; classé n°1 de l'équipe de support chaque mois de mars à juillet 2025, chez mon client précédent
- Avant : BTS SIO option SISR et stage de 3 mois en supervision (Nagios, Cacti, OpenNMS, SNMP sur des équipements Cisco)

## Projets

Les données des projets sont fictives.

| Projet | Contenu | Statut |
|--------|---------|--------|
| [Fiches de procédure N2](procedures/) | Poste sans réseau, compte AD verrouillé, partage inaccessible | terminé |
| [PV de remise de matériel](powershell-pv-remise-materiel/) | Script PowerShell : à partir d'un CSV, crée un PV HTML et tient un journal (version de démo) | terminé |
| [Schéma réseau d'une petite entreprise](schema-reseau/) | VLAN, SVI, ACL, Wi-Fi interne et invités, plan d'adressage | terminé |
| [Création de comptes AD depuis un CSV](powershell-creation-comptes-ad/) | Script PowerShell : comptes désactivés par défaut, mot de passe aléatoire, `-WhatIf`, rapport | testé avec un AD simulé |
| [Tests automatiques](tests/) | Les deux scripts ci-dessus sont testés avec GitHub Actions à chaque modification | en place |

## Labs à faire

Ce sont des exercices guidés que je n'ai pas encore faits.

| Lab | Contenu |
|-----|---------|
| [Supervision](lab-supervision/) | Docker, Ansible, Prometheus et Grafana : deux serveurs Linux, une alerte en cas de panne |
| [Active Directory](lab-active-directory/) | Domaine de test en local (Samba AD sous Docker) : OU, groupes, comptes, partage, GPO |
| [Azure AZ-104](az-104-labs/) | RBAC, réseau virtuel et NSG, stockage, PowerShell, Bicep |

## Contact
[LinkedIn](https://www.linkedin.com/in/samy-amrani)
