# Procédure N2 : poste Windows sans accès réseau

**Objectif :** trouver pourquoi un poste n'a plus accès au réseau ou à internet, puis réparer ou escalader.
**Niveau :** N2 · **Outils :** invite de commandes, prise en main à distance si possible.

## 1. Qualifier (2 min)
- [ ] Un seul utilisateur ou plusieurs ? **Plusieurs = incident réseau probable : prévenir l'équipe et escalader tout de suite.**
- [ ] Filaire ou Wi-Fi ? Au bureau, en télétravail, en VPN ?
- [ ] Depuis quand ? Un changement récent (déménagement, mise à jour, nouveau câble) ?

## 2. Couche physique
- [ ] Câble branché, voyant de la prise allumé ; essayer une autre prise ou un autre câble.
- [ ] Wi-Fi : bon réseau, mode avion désactivé, oublier puis reconnecter le réseau.

## 3. Adresse IP
```cmd
ipconfig /all
```
| Résultat | Cause probable | Action |
|----------|----------------|--------|
| Adresse correcte du réseau | Le problème est plus haut | Étape 4 |
| `169.254.x.x` | Pas de réponse du serveur DHCP | `ipconfig /release` puis `ipconfig /renew` ; si échec : vérifier le port du switch / le VLAN, escalader N3 réseau |
| Adresse d'un autre réseau | Mauvais VLAN ou mauvais Wi-Fi | Vérifier la prise / le SSID |
| Pas d'adresse du tout | Carte désactivée ou pilote | Gestionnaire de périphériques |

## 4. Connectivité
```cmd
ping <passerelle>
ping 8.8.8.8
```
- Le ping est un indice, pas une preuve : certains réseaux bloquent ICMP. Confirmer toujours avec un vrai service (ouvrir un site, un partage, une application).
- La passerelle ne répond pas : piste locale (câble, port, VLAN, pare-feu du poste).
- La passerelle répond mais pas l'extérieur, et aucun site ne s'ouvre : piste après le réseau local (proxy, pare-feu, lien internet) : escalader N3 réseau.
- Internet marche mais pas les services internes (partages, intranet) : tester le nom et le port du service, par exemple `Test-NetConnection srv-fichiers -Port 445` en PowerShell.

## 5. DNS
```cmd
nslookup intranet.exemple.local
ipconfig /flushdns
```
- Le ping par adresse IP marche mais pas par nom : problème DNS. Vérifier les serveurs DNS dans `ipconfig /all`, vider le cache.

## 6. Le reste
- [ ] VPN : client à jour, bon profil, identifiants valides.
- [ ] Proxy : paramètres du navigateur / `netsh winhttp show proxy`.
- [ ] Réinitialiser la pile réseau (dernier recours, redémarrage nécessaire) : `netsh int ip reset` et `netsh winsock reset`. La première commande peut effacer une configuration IP fixe : noter avant l'adresse, le masque, la passerelle et les DNS.

## 7. Clôturer ou escalader
- **Résolu :** noter la cause et la solution dans le ticket.
- **Escalade N3 :** joindre le résultat de `ipconfig /all`, les tests de ping et de DNS, l'emplacement exact du poste (prise, étage), et l'heure du début du problème.
