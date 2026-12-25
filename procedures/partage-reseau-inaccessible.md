# Procédure N2 : partage réseau inaccessible

**Objectif :** savoir vite si le problème vient du réseau, du lecteur ou des droits, et donner l'accès proprement.
**Niveau :** N2 · **Outils :** PowerShell, Utilisateurs et ordinateurs AD.

## 1. Qualifier
- [ ] Un seul utilisateur ou tout le service ? **Tout le service = serveur ou réseau : escalader.**
- [ ] Message exact : « accès refusé » (droits) ou « chemin réseau introuvable » (réseau, DNS, serveur) ?
- [ ] L'accès marchait-il avant ? Changement de service récent ?

## 2. « Chemin réseau introuvable »
```powershell
Resolve-DnsName srv-fichiers
Test-NetConnection srv-fichiers -Port 445
```
| Résultat | Piste |
|----------|-------|
| Le nom ne se résout pas | DNS ou VPN : voir [poste sans accès réseau](poste-sans-acces-reseau.md) |
| Le nom se résout, port 445 fermé | Pare-feu, VPN ou serveur : escalader N3 |
| Les deux marchent | Tester `\\srv-fichiers\partage` directement, puis recréer le lecteur (étape 4) |

## 3. « Accès refusé »
```powershell
Get-ADPrincipalGroupMembership <identifiant> | Sort-Object Name | Select-Object Name
```
Cette commande ne montre que les groupes directs, pas les groupes imbriqués. Pour tout voir : `whoami /groups` dans la session de l'utilisateur.

- [ ] Trouver le groupe qui donne accès au dossier (documentation, ou onglet Sécurité du dossier).
- [ ] L'utilisateur n'y est pas : **obtenir l'accord du responsable du dossier**, puis l'ajouter au groupe. Jamais de droit direct à une personne.
- [ ] Faire **fermer puis rouvrir la session** : le nouveau groupe n'est pris en compte qu'à l'ouverture de session (`whoami /groups` pour vérifier).
- [ ] Toujours refusé : comparer les droits du partage et les droits NTFS. Le plus restrictif des deux s'applique.

## 4. Lecteur absent ou en erreur
```cmd
net use
net use S: /delete
gpupdate /force
gpresult /r
```
- [ ] Lecteur monté par GPO : vérifier que la GPO apparaît dans `gpresult /r`, sinon contrôler l'OU et le groupe de l'utilisateur.

## 5. Clôturer ou escalader
- **Résolu :** noter le groupe ajouté et **qui a donné l'accord**.
- **Escalade N3 :** joindre le message exact, le chemin complet, le résultat des tests et la liste des groupes.
