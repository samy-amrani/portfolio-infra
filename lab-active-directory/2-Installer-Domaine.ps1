<#
.SYNOPSIS
    Lab AD, étape 2 : promeut DC01 en contrôleur du domaine lab.local (AD DS + DNS).
.DESCRIPTION
    Exercice de formation. À lancer sur DC01, dans PowerShell en administrateur. Le serveur redémarre à la fin.
#>
[CmdletBinding()]
param([string] $Domaine = 'lab.local', [string] $NetBios = 'LAB')
$ErrorActionPreference = 'Stop'
if ($env:COMPUTERNAME -ne 'DC01') { throw 'À lancer sur DC01 seulement.' }

Install-WindowsFeature -Name AD-Domain-Services, DNS, GPMC -IncludeManagementTools | Out-Null

$dsrm = Read-Host -AsSecureString 'Mot de passe de restauration (DSRM)'
Install-ADDSForest -DomainName $Domaine -DomainNetbiosName $NetBios -InstallDns -SafeModeAdministratorPassword $dsrm -Force
