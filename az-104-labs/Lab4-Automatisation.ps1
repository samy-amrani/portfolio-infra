<#
.SYNOPSIS
    Exercice 4 (AZ-104) : créer, vérifier et supprimer un environnement par script.
.DESCRIPTION
    Exercice de formation. À lancer dans Azure Cloud Shell (PowerShell).
    Le script peut être relancé sans créer de doublon : il réutilise le compte déjà présent.
.EXAMPLE
    ./Lab4-Automatisation.ps1
.EXAMPLE
    ./Lab4-Automatisation.ps1 -Nettoyer
#>
[CmdletBinding()]
param([string] $Prefixe = 'lab4', [string] $Region = 'francecentral', [switch] $Nettoyer)
$ErrorActionPreference = 'Stop'
$rg = "rg-$Prefixe"

if ($Nettoyer) {
    Remove-AzResourceGroup -Name $rg -Force | Out-Null
    Write-Host "Groupe $rg supprimé." -ForegroundColor Yellow
    return
}
$tags = @{ projet = 'portfolio'; usage = 'formation' }
New-AzResourceGroup -Name $rg -Location $Region -Tag $tags -Force | Out-Null

$compte = Get-AzStorageAccount -ResourceGroupName $rg | Select-Object -First 1
if ($compte) {
    Write-Host "Compte déjà présent : $($compte.StorageAccountName)"
}
else {
    $nom = ("st$Prefixe" + (Get-Random -Minimum 100000 -Maximum 999999)).ToLower()
    $compte = New-AzStorageAccount -ResourceGroupName $rg -Name $nom -Location $Region -SkuName Standard_LRS -Kind StorageV2 `
        -MinimumTlsVersion TLS1_2 -AllowBlobPublicAccess $false -Tag $tags
}
if (-not (Get-AzStorageContainer -Context $compte.Context | Where-Object Name -eq 'documents')) {
    New-AzStorageContainer -Name 'documents' -Context $compte.Context | Out-Null
}

# Contrôle : le réglage de sécurité attendu est-il vraiment en place ?
$controle = Get-AzStorageAccount -ResourceGroupName $rg -Name $compte.StorageAccountName
if ($controle.AllowBlobPublicAccess -ne $false) { throw "L'accès public n'est pas désactivé sur $($compte.StorageAccountName)." }

Get-AzResource -ResourceGroupName $rg | Format-Table Name, ResourceType, Location
Write-Host "OK : $($compte.StorageAccountName) privé, TLS $($controle.MinimumTlsVersion)." -ForegroundColor Green
