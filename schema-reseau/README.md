# Schéma réseau d'une petite entreprise

Réseau type d'une PME d'environ 50 personnes, inspiré de mes projets de BTS SIO (réseau complet d'une startup ; lab sécurisé avec VLAN, interfaces SVI et pare-feu). Schéma de principe (conceptuel), adresses fictives.

![Schéma réseau](schema-reseau.svg)

## Plan d'adressage

| VLAN | Nom | Réseau | Passerelle (SVI) | Usage |
|------|-----|--------|------------------|-------|
| 10 | Postes | 192.168.10.0/24 | 192.168.10.1 | PC filaires, imprimantes |
| 20 | Serveurs | 192.168.20.0/24 | 192.168.20.1 | AD DS + DNS + NPS/RADIUS (.10), DHCP (.11), fichiers (.20) |
| 30 | Wi-Fi interne | 192.168.30.0/24 | 192.168.30.1 | Portables de l'entreprise (WPA2/WPA3 Entreprise) |
| 40 | Wi-Fi invités | 192.168.40.0/24 | 192.168.40.1 | Visiteurs, internet seulement |

## Règles de filtrage (ACL entre VLAN)

Principe : **tout est interdit par défaut**, on autorise seulement le nécessaire.

| Source | Destination | Autorisé | Pourquoi |
|--------|-------------|----------|----------|
| VLAN 10 et 30 | Contrôleur de domaine (.10) | DNS TCP/UDP 53, Kerberos TCP/UDP 88 et 464, LDAP TCP/UDP 389, LDAPS 636, catalogue global 3268, RPC 135 + ports dynamiques 49152-65535, NTP UDP 123, SMB 445 (SYSVOL, GPO) | Ouverture de session, GPO, heure, DNS interne |
| VLAN 10 et 30 | Serveur de fichiers (.20) | SMB TCP 445 | Partages |
| VLAN 30 | Imprimantes du VLAN 10 | IPP TCP 631, TCP 9100 | Impression depuis le Wi-Fi interne |
| SVI des VLAN 10, 30, 40 | DHCP (.11) | UDP 67/68 (relais DHCP) | Attribution des adresses |
| Borne Wi-Fi | NPS (.10) | RADIUS UDP 1812/1813 | Authentification Wi-Fi interne |
| VLAN 10 et 30 | Internet | HTTP 80, HTTPS 443 (via le DNS interne) | Navigation |
| Contrôleur de domaine (.10) | Internet | DNS TCP/UDP 53, NTP UDP 123 | Résolution des noms externes et heure de référence |
| VLAN 20 (serveurs) | Internet | HTTPS 443, HTTP 80 vers les sites de mise à jour | Mises à jour |
| VLAN 40 (invités) | Internet | HTTP 80, HTTPS 443, DNS vers un serveur public | Visiteurs |
| VLAN 40 (invités) | VLAN 10, 20, 30 | **Rien** | Isoler les appareils inconnus |
| Internet | Réseau interne | **Rien** (sauf réponses aux connexions sortantes) | Aucune exposition directe |

Le tableau indique qui ouvre la connexion. Sur un switch de niveau 3, les ACL ne suivent pas les connexions : il faut aussi autoriser les réponses.

## Points clés
- **Segmentation :** grâce aux règles de filtrage, un poste infecté ne peut joindre les autres VLAN que sur les ports autorisés.
- **Relais DHCP :** le serveur DHCP est dans le VLAN 20 ; les SVI relaient les demandes des autres VLAN (`ip helper-address 192.168.20.11`).
- **Wi-Fi :** deux réseaux séparés. L'interne utilise WPA2/WPA3 Entreprise : la borne interroge le serveur NPS (RADIUS), qui vérifie le compte dans l'AD. L'invité est isolé.
