# L'Active Directory est simulé : ces tests vérifient la logique du script, pas un vrai domaine.
BeforeAll {
    $dossier = Join-Path $PSScriptRoot '../powershell-creation-comptes-ad'
    $script = Join-Path $dossier 'New-ComptesADDepuisCsv.ps1'
    $csvExemple = Join-Path $dossier 'exemple_utilisateurs.csv'

    function global:Get-ADUser { param($Filter) if ($Filter -match $global:SimuExistant) { 'existe' } }
    function global:Get-ADOrganizationalUnit { param($Identity) $Identity }
    function global:Get-ADGroup { param($Identity) if ($Identity -eq $global:SimuGroupeAbsent) { throw 'introuvable' }; $Identity }
    function global:Add-ADGroupMember { param($Identity, $Members) $global:SimuMembres += "$Members>$Identity" }
    function global:New-ADUser {
        param($Name, $GivenName, $Surname, $DisplayName, $SamAccountName, $UserPrincipalName, $Department,
            $Title, $Path, $AccountPassword, $ChangePasswordAtLogon, $Enabled)
        $global:SimuCrees += [pscustomobject]$PSBoundParameters
    }
    function Invoke-Comptes([switch] $Simulation) {
        $rapport = Join-Path $TestDrive "$([guid]::NewGuid()).csv"
        & $script -CsvUtilisateurs $csvExemple -Domaine 'lab.local' -Rapport $rapport -WhatIf:$Simulation 6>$null | Out-Null
        @(Import-Csv $rapport -Delimiter ';' -Encoding UTF8)
    }
}
AfterAll {
    'Get-ADUser', 'Get-ADOrganizationalUnit', 'Get-ADGroup', 'Add-ADGroupMember', 'New-ADUser' |
        ForEach-Object { Remove-Item "function:global:$_" -ErrorAction SilentlyContinue }
    Remove-Variable Simu* -Scope Global -ErrorAction SilentlyContinue
}

Describe 'Création de comptes AD depuis un CSV' {
    BeforeEach {
        $global:SimuCrees = @(); $global:SimuMembres = @()
        $global:SimuExistant = 'personne-ne-correspond'; $global:SimuGroupeAbsent = ''
    }
    It 'crée les comptes valides et signale la ligne incomplète' {
        $r = Invoke-Comptes
        @($r | Where-Object Statut -eq 'Créé').Count | Should -Be 3
        ($r | Where-Object Nom -eq 'Paul').Detail | Should -Match 'Champ manquant : Nom'
    }
    It 'crée les comptes désactivés, mot de passe à changer' {
        Invoke-Comptes | Out-Null
        $global:SimuCrees.Enabled | Should -Not -Contain $true
        $global:SimuCrees.ChangePasswordAtLogon | Should -Not -Contain $false
    }
    It 'retire les accents et limite l''identifiant à 20 caractères' {
        Invoke-Comptes | Out-Null
        $global:SimuCrees.SamAccountName | Should -Contain 'elodie.legall'
        $global:SimuCrees.SamAccountName | Should -Contain 'marie-helene.dexempl'
    }
    It 'ne crée rien avec -WhatIf' {
        $r = Invoke-Comptes -Simulation
        $global:SimuCrees.Count | Should -Be 0
        @($r | Where-Object Statut -eq 'Simulation').Count | Should -Be 3
    }
    It 'ne touche pas à un compte qui existe déjà' {
        $global:SimuExistant = 'jean\.exemple'
        (Invoke-Comptes | Where-Object Identifiant -eq 'jean.exemple').Statut | Should -Be 'Existe déjà'
        $global:SimuCrees.SamAccountName | Should -Not -Contain 'jean.exemple'
    }
    It 'ne crée pas le compte si un groupe est introuvable' {
        $global:SimuGroupeAbsent = 'GRP-Direction'
        Invoke-Comptes | Out-Null
        $global:SimuCrees.SamAccountName | Should -Not -Contain 'marie-helene.dexempl'
    }
    It 'ajoute chaque compte à ses groupes' {
        Invoke-Comptes | Out-Null
        $global:SimuMembres | Should -Contain 'elodie.legall>GRP-Imprimante-RDC'
    }
}
