<#
.SYNOPSIS
    Exercice 2 (AZ-104) : réseau virtuel, NSG et VM Windows Server, tout fermé au départ.
.DESCRIPTION
    Exercice de formation. À lancer dans Azure Cloud Shell (PowerShell).
    Aucun port n'est ouvert depuis internet : la règle RDP limitée à son adresse IP
    s'ajoute ensuite à la main dans le portail. C'est l'exercice.
    La VM coûte de l'argent tant qu'elle existe : nettoyer le jour même.
.EXAMPLE
    ./Lab2-ReseauVm.ps1
.EXAMPLE
    ./Lab2-ReseauVm.ps1 -Nettoyer
#>
[CmdletBinding()]
param(
    [string] $Region = 'francecentral',
    [string] $Taille,       # taille de VM ; choisie toute seule si vide
    [switch] $Nettoyer
)
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'Outils-Lab.ps1')
$rg = 'rg-lab2'

if ($Nettoyer) {
    Remove-AzResourceGroup -Name $rg -Force | Out-Null
    Write-Host "$rg supprimé (VM, disque, IP et réseau)." -ForegroundColor Yellow
    return
}
if (-not $Taille) { $Taille = Get-TailleDisponible -Region $Region }
$admin = Get-Credential -Message 'Compte administrateur de la VM (pas « admin » ; mot de passe de 12 caractères min.)'

$tags = @{ projet = 'portfolio'; usage = 'formation' }
New-AzResourceGroup -Name $rg -Location $Region -Tag $tags -Force | Out-Null

$nsg = New-AzNetworkSecurityGroup -Name 'nsg-serveurs' -ResourceGroupName $rg -Location $Region
$sousReseau = New-AzVirtualNetworkSubnetConfig -Name 'snet-serveurs' -AddressPrefix '10.20.1.0/24' -NetworkSecurityGroup $nsg
$vnet = New-AzVirtualNetwork -Name 'vnet-lab2' -ResourceGroupName $rg -Location $Region -AddressPrefix '10.20.0.0/16' -Subnet $sousReseau
$ip = New-AzPublicIpAddress -Name 'pip-vm-lab2' -ResourceGroupName $rg -Location $Region -Sku Standard -AllocationMethod Static

New-VmWindows -Nom 'vm-lab2' -Groupe $rg -Region $Region -Taille $Taille -Compte $admin `
    -SousReseauId $vnet.Subnets[0].Id -IpPubliqueId $ip.Id

Write-Host "VM vm-lab2 créée ($Taille). Adresse publique : $($ip.IpAddress)" -ForegroundColor Green
Write-Host 'RDP fermé. À toi : nsg-serveurs > Règles de sécurité de trafic entrant > port 3389, source « My IP address ».'
