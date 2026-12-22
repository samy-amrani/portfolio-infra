# Procédure N2 : compte Active Directory verrouillé

**Objectif :** redonner l'accès à l'utilisateur, puis trouver ce qui verrouille le compte s'il se rebloque.
**Niveau :** N2 · **Outils :** Utilisateurs et ordinateurs AD, PowerShell (module ActiveDirectory).

## 1. Vérifier l'identité
- [ ] Contrôler l'identité selon la règle de l'entreprise (rappel sur un numéro connu, question prévue). **Pas de vérification, pas de déblocage.**
- [ ] Demander le message exact affiché, et si le mot de passe a été changé récemment.

## 2. Lire l'état du compte
```powershell
Get-ADUser <identifiant> -Properties LockedOut, Enabled, PasswordExpired, AccountExpirationDate, LastBadPasswordAttempt |
    Format-List LockedOut, Enabled, PasswordExpired, AccountExpirationDate, LastBadPasswordAttempt
```
| Résultat | Action |
|----------|--------|
| `LockedOut : True` | Étape 3 |
| `PasswordExpired : True` | Réinitialiser le mot de passe, changement obligatoire à la connexion |
| `Enabled : False` | **Ne pas réactiver sans accord :** départ ou suspension possible, vérifier avec le responsable ou les RH |
| `AccountExpirationDate` dépassée | Fin de contrat probable : demander une prolongation validée |

## 3. Déverrouiller
```powershell
Unlock-ADAccount <identifiant>
```
- [ ] Faire tester la connexion pendant l'appel.
- [ ] Mot de passe oublié : réinitialiser, avec changement obligatoire à la prochaine connexion. Ne jamais envoyer le mot de passe par mail.

## 4. Le compte se rebloque : chercher la source
Un ancien mot de passe est souvent resté enregistré quelque part.

- [ ] Téléphone (messagerie, Wi-Fi d'entreprise)
- [ ] Gestionnaire d'identification Windows (`control keymgr.dll`)
- [ ] Lecteur réseau connecté avec d'autres identifiants (`net use`)
- [ ] Session restée ouverte ou déconnectée sur un autre poste ou serveur
- [ ] Tâche planifiée ou service lancé avec ce compte

L'événement **4740** du journal Sécurité, sur le contrôleur de domaine qui a le rôle d'émulateur PDC, donne le nom du poste d'origine (droits de lecture nécessaires, sinon passer par le N3) :
```powershell
Get-WinEvent -ComputerName (Get-ADDomain).PDCEmulator -FilterHashtable @{ LogName = 'Security'; Id = 4740 } -MaxEvents 50 |
    Where-Object { $_.Properties[0].Value -eq '<identifiant>' } |
    Select-Object TimeCreated, @{ n = 'Poste'; e = { $_.Properties[1].Value } }
```

## 5. Clôturer ou escalader
- **Résolu :** noter la cause (pas seulement « compte débloqué ») et l'appareil en cause dans le ticket.
- **Escalade sécurité tout de suite** si plusieurs comptes se verrouillent en même temps ou si le poste d'origine est inconnu : attaque par essais de mots de passe possible.
