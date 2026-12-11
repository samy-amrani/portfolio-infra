# Schéma réseau d'une petite entreprise

Réseau type d'une PME d'environ 50 personnes, inspiré de mes projets de BTS SIO (réseau complet d'une startup ; lab sécurisé avec VLAN, interfaces SVI et pare-feu). Adresses fictives.

![Schéma réseau](schema-reseau.svg)

## Plan d'adressage

| VLAN | Nom | Réseau | Passerelle (SVI) | Usage |
|------|-----|--------|------------------|-------|
| 10 | Postes | 192.168.10.0/24 | 192.168.10.1 | PC filaires, imprimantes |
| 20 | Serveurs | 192.168.20.0/24 | 192.168.20.1 | AD DS + DNS (.10), DHCP (.11), fichiers (.20) |
| 30 | Wi-Fi interne | 192.168.30.0/24 | 192.168.30.1 | Portables de l'entreprise (WPA2/WPA3 Entreprise) |
| 40 | Wi-Fi invités | 192.168.40.0/24 | 192.168.40.1 | Visiteurs, internet seulement |

## Règles de filtrage (ACL entre VLAN)

Principe : **tout est interdit par défaut**, on autorise seulement le nécessaire.

| Source | Destination | Autorisé | Pourquoi |
|--------|-------------|----------|----------|
| VLAN 10 et 30 | Serveurs (VLAN 20) | DNS 53, Kerberos 88, LDAP 389, SMB 445, DHCP | Ouverture de session, GPO, partages |
| VLAN 10 et 30 | Internet | HTTP 80, HTTPS 443 | Navigation |
| VLAN 40 (invités) | Internet | HTTP 80, HTTPS 443, DNS public | Visiteurs |
| VLAN 40 (invités) | VLAN 10, 20, 30 | **Rien** | Isoler les appareils inconnus |
| Internet | Réseau interne | **Rien** (sauf réponses aux connexions sortantes) | Aucune exposition directe |

## Points clés
- **Segmentation :** une panne ou une attaque sur un VLAN ne touche pas directement les autres.
- **Relais DHCP :** le serveur DHCP est dans le VLAN 20 ; les SVI relaient les demandes des autres VLAN (`ip helper-address 192.168.20.11`).
- **Wi-Fi :** deux réseaux séparés. L'interne s'authentifie avec les comptes AD (WPA2/WPA3 Entreprise), l'invité est isolé.
