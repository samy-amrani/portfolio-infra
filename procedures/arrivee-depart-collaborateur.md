# Procédure : arrivée et départ d'un collaborateur

**Objectif :** donner les bons accès le jour de l'arrivée, et tous les couper au départ sans perdre les données.
**Niveau :** N2 · **Outils :** Active Directory, Entra ID, Microsoft 365, PowerShell (modules ActiveDirectory, Microsoft.Graph et ExchangeOnlineManagement).
**Contexte :** comptes créés dans l'AD, synchronisés vers Entra ID, boîtes aux lettres dans Exchange Online.

## Arrivée

### 1. Avant l'arrivée
- [ ] Demande validée par les RH ou le responsable : nom, service, date, matériel, accès.
- [ ] Créer le compte **désactivé**, dans l'OU du service. Pour plusieurs comptes : [script CSV](../powershell-creation-comptes-ad/).
- [ ] Ajouter les groupes prévus pour sa fonction. Ne pas copier les groupes d'un collègue : on copie aussi ses anciens droits.
- [ ] Attribuer la licence Microsoft 365, de préférence par un groupe.

### 2. Le jour de l'arrivée
- [ ] Activer le compte. Mot de passe temporaire remis en main propre, à changer à la première connexion.
- [ ] Enregistrer la double authentification avec l'utilisateur.
- [ ] Tester avec lui : session, messagerie, partage du service, imprimante, VPN.

## Départ

### 1. Vérifier la demande
- [ ] Demande écrite des RH, avec la date **et l'heure** de la coupure.
- [ ] Départ conflictuel ou compte à privilèges : prévenir l'équipe sécurité avant d'agir.

### 2. Couper les accès
Exporter d'abord la liste des groupes, utile en cas d'erreur ou si la personne revient :
```powershell
Get-ADPrincipalGroupMembership <identifiant> | Select-Object Name | Export-Csv .\groupes_<identifiant>.csv -NoTypeInformation
Disable-ADAccount <identifiant>
Set-ADAccountPassword <identifiant> -Reset -NewPassword (Read-Host 'Mot de passe aléatoire' -AsSecureString)
```
La synchronisation vers Entra ID se fait toutes les 30 minutes par défaut. En cas d'urgence, bloquer aussi la connexion dans le centre d'administration Entra. Une fois le compte bloqué dans Entra ID, fermer les sessions ouvertes :
```powershell
Connect-MgGraph -Scopes 'User.RevokeSessions.All'
Revoke-MgUserSignInSession -UserId <adresse>
```
Une application déjà ouverte peut encore répondre pendant environ une heure, le temps que son jeton expire.

### 3. Garder les données
- [ ] Boîte aux lettres : la convertir en boîte partagée **avant** de retirer la licence, puis donner l'accès à la personne désignée par le responsable.
```powershell
Connect-ExchangeOnline
Set-Mailbox <adresse> -Type Shared
Add-MailboxPermission <adresse> -User <remplaçant> -AccessRights FullAccess
```
- [ ] Boîte de plus de 50 Go ou soumise à une conservation légale : garder une licence et voir avec le N3.
- [ ] OneDrive : donner l'accès au responsable et faire copier les fichiers utiles **avant** de retirer la licence.
- [ ] Ne pas supprimer le compte : la boîte partagée en dépend.

### 4. Matériel et clôture
- [ ] Récupérer le PC, le téléphone et le badge, puis les noter dans l'inventaire.
- [ ] Téléphone personnel : effacer seulement les données de l'entreprise (Intune).
- [ ] Déplacer le compte dans l'OU des comptes désactivés, après avoir vérifié qu'elle est **synchronisée vers Entra ID**. Sinon, le compte est supprimé côté Entra ID, et la boîte partagée avec lui (restauration possible pendant 30 jours).
- [ ] Retirer ses groupes, sauf celui de la licence si elle est conservée.
- [ ] Noter dans le ticket l'heure de la coupure, qui l'a demandée et qui a reçu les accès aux données.

## Escalader
- **Sécurité, tout de suite :** connexion après la coupure, ou transfert de messagerie vers une adresse externe.
- **N3 :** le compte reste actif dans Entra ID plus d'une heure après sa désactivation dans l'AD, soit deux synchronisations.
