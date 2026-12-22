<#
.SYNOPSIS
    Lab AD, étape 3 : DNS, unités d'organisation et groupes de sécurité.
.DESCRIPTION
    Exercice de formation. À lancer sur DC01 après le redémarrage. Peut être relancé sans créer de doublon.
#>
[CmdletBinding()]
param()
$ErrorActionPreference = 'Stop'
Import-Module ActiveDirectory
$racine = (Get-ADDomain).DistinguishedName

# DC01 s'interroge lui-même ; les noms externes passent par le DNS d'Azure
$carte = Get-NetAdapter | Where-Object Status -eq 'Up' | Select-Object -First 1
Set-DnsClientServerAddress -InterfaceIndex $carte.ifIndex -ServerAddresses '127.0.0.1'
Set-DnsServerForwarder -IPAddress '168.63.129.16'

function Add-OuSiAbsente([string] $Nom, [string] $Chemin) {
    if (-not (Get-ADOrganizationalUnit -Filter "Name -eq '$Nom'" -SearchBase $Chemin -SearchScope OneLevel)) {
        New-ADOrganizationalUnit -Name $Nom -Path $Chemin
    }
}
Add-OuSiAbsente 'Utilisateurs' $racine
'Comptabilite', 'Direction', 'Support' | ForEach-Object { Add-OuSiAbsente $_ "OU=Utilisateurs,$racine" }
Add-OuSiAbsente 'Groupes' $racine

'GRP-Comptabilite', 'GRP-Direction', 'GRP-Support-N2', 'GRP-Imprimante-RDC' | ForEach-Object {
    if (-not (Get-ADGroup -Filter "Name -eq '$_'")) {
        New-ADGroup -Name $_ -GroupScope Global -GroupCategory Security -Path "OU=Groupes,$racine"
    }
}

Get-ADOrganizationalUnit -Filter * | Select-Object Name, DistinguishedName | Format-Table -AutoSize
Get-ADGroup -Filter "Name -like 'GRP-*'" | Select-Object Name, GroupScope | Format-Table -AutoSize
