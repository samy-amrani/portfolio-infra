<#
.SYNOPSIS
    Exercice 1 (AZ-104) : prépare le décor pour les rôles Azure (RBAC).
.DESCRIPTION
    Exercice de formation. À lancer dans Azure Cloud Shell (PowerShell).
    Crée le groupe de ressources rg-lab1, deux utilisateurs fictifs et le groupe GRP-Support-N2.
    L'attribution du rôle Lecteur se fait ensuite à la main dans le portail : c'est l'exercice.
.EXAMPLE
    ./Lab1-Rbac.ps1
.EXAMPLE
    ./Lab1-Rbac.ps1 -Nettoyer
#>
[CmdletBinding()]
param(
    [string] $Region = 'francecentral',
    [string] $Domaine,      # domaine Entra ID ; trouvé tout seul si vide
    [switch] $Nettoyer
)
$ErrorActionPreference = 'Stop'
$rg = 'rg-lab1'
$nomGroupe = 'GRP-Support-N2'
$comptes = 'tech.demo', 'stagiaire.demo'

if (-not $Domaine) { $Domaine = (Get-AzTenant -TenantId (Get-AzContext).Tenant.Id).DefaultDomain }
if (-not $Domaine) { throw 'Domaine introuvable : relancez avec -Domaine xxx.onmicrosoft.com (visible dans Entra ID).' }

if ($Nettoyer) {
    if (Get-AzResourceGroup -Name $rg -ErrorAction SilentlyContinue) { Remove-AzResourceGroup -Name $rg -Force | Out-Null }
    Get-AzADGroup -Filter "displayName eq '$nomGroupe'" | ForEach-Object { Remove-AzADGroup -ObjectId $_.Id }
    foreach ($compte in $comptes) {
        $u = Get-AzADUser -Filter "userPrincipalName eq '$compte@$Domaine'"
        if ($u) { Remove-AzADUser -ObjectId $u.Id }
    }
    Write-Host 'Exercice 1 nettoyé.' -ForegroundColor Yellow
    return
}

$motDePasse = Read-Host -AsSecureString 'Mot de passe pour les deux comptes de test (12 caractères min.)'

New-AzResourceGroup -Name $rg -Location $Region -Tag @{ projet = 'portfolio'; usage = 'formation' } -Force | Out-Null

$utilisateurs = @{}
foreach ($compte in $comptes) {
    $upn = "$compte@$Domaine"
    $u = Get-AzADUser -Filter "userPrincipalName eq '$upn'"
    if (-not $u) {
        $u = New-AzADUser -DisplayName $compte -UserPrincipalName $upn -MailNickname $compte.Replace('.', '') `
            -Password $motDePasse -AccountEnabled $true
    }
    $utilisateurs[$compte] = $u
}

$groupe = Get-AzADGroup -Filter "displayName eq '$nomGroupe'"
if (-not $groupe) {
    $groupe = New-AzADGroup -DisplayName $nomGroupe -MailNickname 'grpsupportn2' -SecurityEnabled
    Add-AzADGroupMember -TargetGroupObjectId $groupe.Id -MemberObjectId $utilisateurs['tech.demo'].Id
}

Write-Host "Prêt : $rg, $nomGroupe (membre : tech.demo) et stagiaire.demo sans groupe." -ForegroundColor Green
Write-Host "À toi : portail > $rg > Contrôle d'accès (IAM) > rôle Lecteur pour $nomGroupe."
