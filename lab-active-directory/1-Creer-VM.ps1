<#
.SYNOPSIS
    Lab AD, étape 1 : crée DC01 et SRV01 dans Azure.
.DESCRIPTION
    Exercice de formation. À lancer dans Azure Cloud Shell (PowerShell).
    RDP ouvert vers DC01 seulement, et seulement depuis -MonIp. SRV01 n'a pas d'adresse publique :
    on s'y connecte en RDP depuis DC01.
.EXAMPLE
    ./1-Creer-VM.ps1 -MonIp 203.0.113.10
.EXAMPLE
    ./1-Creer-VM.ps1 -Pause       # arrête la facturation du calcul entre deux séances
.EXAMPLE
    ./1-Creer-VM.ps1 -Reprendre
.EXAMPLE
    ./1-Creer-VM.ps1 -Nettoyer
#>
[CmdletBinding(DefaultParameterSetName = 'Creer')]
param(
    [Parameter(Mandatory, ParameterSetName = 'Creer')]
    [ValidatePattern('^\d{1,3}(\.\d{1,3}){3}$')] [string] $MonIp,
    [Parameter(ParameterSetName = 'Creer')] [string] $Region = 'francecentral',
    [Parameter(ParameterSetName = 'Creer')] [string] $Taille,
    [Parameter(Mandatory, ParameterSetName = 'Pause')] [switch] $Pause,
    [Parameter(Mandatory, ParameterSetName = 'Reprendre')] [switch] $Reprendre,
    [Parameter(Mandatory, ParameterSetName = 'Nettoyer')] [switch] $Nettoyer
)
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot '../az-104-labs/Outils-Lab.ps1')
$rg = 'rg-labad'

if ($Pause) {
    'SRV01', 'DC01' | ForEach-Object { Stop-AzVM -ResourceGroupName $rg -Name $_ -Force | Out-Null }
    Write-Host 'VM arrêtées et désallouées (seuls les disques et l''adresse IP restent facturés).' -ForegroundColor Yellow
    return
}
if ($Reprendre) {
    'DC01', 'SRV01' | ForEach-Object { Start-AzVM -ResourceGroupName $rg -Name $_ | Out-Null }
    Write-Host 'VM démarrées.' -ForegroundColor Green
    return
}
if ($Nettoyer) {
    Remove-AzResourceGroup -Name $rg -Force | Out-Null
    Write-Host "$rg supprimé." -ForegroundColor Yellow
    return
}

if (-not $Taille) { $Taille = Get-TailleDisponible -Region $Region -NombreVm 2 }
$admin = Get-Credential -Message 'Compte administrateur des deux VM, par exemple adminlab (mot de passe de 12 caractères min.)'

New-AzResourceGroup -Name $rg -Location $Region -Tag @{ projet = 'portfolio'; usage = 'formation' } -Force | Out-Null

$regle = New-AzNetworkSecurityRuleConfig -Name 'Autoriser-RDP-maison' -Priority 100 -Direction Inbound -Access Allow -Protocol Tcp `
    -SourceAddressPrefix "$MonIp/32" -SourcePortRange '*' -DestinationAddressPrefix '10.30.1.4' -DestinationPortRange 3389
$nsg = New-AzNetworkSecurityGroup -Name 'nsg-labad' -ResourceGroupName $rg -Location $Region -SecurityRules $regle
$sousReseau = New-AzVirtualNetworkSubnetConfig -Name 'snet-labad' -AddressPrefix '10.30.1.0/24' -NetworkSecurityGroup $nsg
$vnet = New-AzVirtualNetwork -Name 'vnet-labad' -ResourceGroupName $rg -Location $Region -AddressPrefix '10.30.0.0/16' -Subnet $sousReseau
$ip = New-AzPublicIpAddress -Name 'pip-dc01' -ResourceGroupName $rg -Location $Region -Sku Standard -AllocationMethod Static

$commun = @{ Groupe = $rg; Region = $Region; Taille = $Taille; Compte = $admin; SousReseauId = $vnet.Subnets[0].Id }
New-VmWindows @commun -Nom 'DC01' -IpPrivee '10.30.1.4' -IpPubliqueId $ip.Id
New-VmWindows @commun -Nom 'SRV01' -IpPrivee '10.30.1.5' -Dns '10.30.1.4'   # SRV01 interroge le DNS de DC01

Write-Host "Prêt. RDP vers DC01 : $($ip.IpAddress)" -ForegroundColor Green
