# Exercices AZ-104 (formation)

Exercices pratiques de ma préparation à la certification Microsoft Azure Administrator (AZ-104).
**Ce sont des exercices de formation**, prévus sur un abonnement Azure personnel, pas une expérience en entreprise.

**État actuel :** les scripts sont écrits et leur syntaxe est vérifiée. Aucun n'a encore été lancé sur Azure.

| # | Exercice | Compétence | Le script prépare | Je fais à la main | Statut |
|---|----------|------------|-------------------|-------------------|--------|
| 1 | [Rôles Azure (RBAC)](Lab1-Rbac.ps1) | Identités et accès | Groupe de ressources, 2 utilisateurs, 1 groupe | Donner le rôle Lecteur au groupe, vérifier l'accès | 📋 prévu |
| 2 | [Réseau virtuel, VM et NSG](Lab2-ReseauVm.ps1) | Réseau et calcul | Réseau, NSG fermé, VM Windows Server 2022 | Ouvrir RDP pour mon adresse IP seulement, tester, refermer | 📋 prévu |
| 3 | [Stockage privé](Lab3-Stockage.ps1) | Protection des données | Compte privé, conteneur, fichier fictif | Accès temporaire (SAS), suppression, restauration | 📋 prévu |
| 4 | [Automatisation PowerShell](Lab4-Automatisation.ps1) | Automatisation | Tout, avec un contrôle de sécurité à la fin | Relancer pour vérifier qu'il n'y a pas de doublon | 📋 prévu |
| 5 | [Infrastructure as Code (Bicep)](environnement.bicep) | Déploiement déclaratif | Réseau, NSG et stockage décrits dans un fichier | Prévisualiser (`-WhatIf`), déployer, modifier, redéployer | 📋 prévu |

Quand un exercice est fait, son compte rendu ([modèle](MODELE_COMPTE_RENDU.md)) est ajouté ici avec les captures.

## Lancer un exercice

Dans [Azure Cloud Shell](https://shell.azure.com) (PowerShell), rien à installer :

```powershell
git clone https://github.com/samy-amrani/portfolio-infra
cd portfolio-infra/az-104-labs

# Une seule fois, sur un abonnement neuf
'Microsoft.Compute', 'Microsoft.Network', 'Microsoft.Storage' | ForEach-Object { Register-AzResourceProvider -ProviderNamespace $_ }

./Lab1-Rbac.ps1             # prépare l'exercice
./Lab1-Rbac.ps1 -Nettoyer   # supprime tout à la fin
```

L'exercice 5 se déploie avec le modèle Bicep :

```powershell
New-AzResourceGroup -Name rg-lab5 -Location francecentral
New-AzResourceGroupDeployment -ResourceGroupName rg-lab5 -TemplateFile ./environnement.bicep -WhatIf   # prévisualiser
New-AzResourceGroupDeployment -ResourceGroupName rg-lab5 -TemplateFile ./environnement.bicep
Remove-AzResourceGroup -Name rg-lab5                                                                   # nettoyer
```

## Choix de sécurité et de coût
- **Tout est fermé au départ :** aucun port ouvert depuis internet, stockage sans accès public, TLS 1.2 minimum.
- **Droits donnés à un groupe**, jamais directement à une personne, et limités au nécessaire.
- **Un groupe de ressources par exercice**, étiqueté, supprimé en une commande : pas de ressource oubliée qui coûte.
- **Aucun mot de passe dans les scripts :** ils sont demandés au lancement.
- Le script choisit une taille de VM ouverte à l'abonnement : les anciennes tailles B (comme B2s) sont fermées aux nouveaux abonnements depuis juillet 2026 ([source](https://learn.microsoft.com/en-us/azure/virtual-machines/migration/sizes/previous-gen-series-capacity-limitations)).
