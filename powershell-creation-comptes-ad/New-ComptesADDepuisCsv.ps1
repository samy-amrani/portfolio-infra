<#
.SYNOPSIS
    Crée des comptes Active Directory à partir d'un fichier CSV.

.DESCRIPTION
    Prototype de portfolio, écrit pour un domaine de test. Toutes les données sont fictives.
    Il n'a pas encore été validé sur un vrai domaine : à tester d'abord dans un lab.

    Pour chaque ligne du CSV, le script :
      1. vérifie les champs obligatoires (Prenom, Nom, OU) ;
      2. construit l'identifiant prenom.nom (minuscules, sans accents, 20 caractères max) ;
      3. ignore le compte si l'identifiant ou l'UPN existe déjà (à traiter à la main) ;
      4. crée le compte DÉSACTIVÉ, avec un mot de passe aléatoire et le changement
         obligatoire à la première connexion (le technicien l'active le jour de l'arrivée) ;
      5. ajoute le compte à ses groupes ;
      6. écrit un rapport CSV : créé, déjà existant ou erreur.

    Aucun mot de passe n'est affiché ni enregistré.

.EXAMPLE
    # Simulation : montre ce qui serait fait, sans rien créer
    .\New-ComptesADDepuisCsv.ps1 -CsvUtilisateurs .\exemple_utilisateurs.csv -Domaine lab.local -WhatIf

.EXAMPLE
    .\New-ComptesADDepuisCsv.ps1 -CsvUtilisateurs .\exemple_utilisateurs.csv -Domaine lab.local
#>
[CmdletBinding(SupportsShouldProcess)]
param(
    [Parameter(Mandatory)] [string] $CsvUtilisateurs,
    [Parameter(Mandatory)] [string] $Domaine,
    [string] $Rapport = (Join-Path $PSScriptRoot ('rapport_{0:yyyyMMdd-HHmmss}.csv' -f (Get-Date)))
)

$ErrorActionPreference = 'Stop'
if (-not (Get-Command New-ADUser -ErrorAction SilentlyContinue)) {
    Import-Module ActiveDirectory
}

function ConvertTo-Identifiant {
    # "Élodie", "Le Gall" -> "elodie.legall"
    param([string] $Prenom, [string] $Nom)
    $texte = "$Prenom.$Nom".ToLowerInvariant().Normalize([Text.NormalizationForm]::FormD)
    $sansAccents = -join ($texte.ToCharArray() | Where-Object {
        [Globalization.CharUnicodeInfo]::GetUnicodeCategory($_) -ne 'NonSpacingMark'
    })
    return ($sansAccents -replace '[^a-z0-9.\-]', '')
}

function New-MotDePasseAleatoire {
    # 24 caractères aléatoires + un caractère de chaque type (règles de complexité AD)
    $octets = [byte[]]::new(18)
    $rng = [Security.Cryptography.RandomNumberGenerator]::Create()
    $rng.GetBytes($octets)
    $rng.Dispose()
    $texte = [Convert]::ToBase64String($octets) + 'aA1!'
    return (ConvertTo-SecureString $texte -AsPlainText -Force)
}

function New-Resultat {
    param($Identifiant, $NomComplet, $Statut, $Detail = '')
    [pscustomobject]@{
        Identifiant = $Identifiant
        Nom         = $NomComplet
        Statut      = $Statut
        Detail      = $Detail
    }
}

# 1. Lecture du fichier
if (-not (Test-Path $CsvUtilisateurs)) { throw "Fichier introuvable : $CsvUtilisateurs" }
$lignes = Import-Csv -Path $CsvUtilisateurs -Delimiter ';' -Encoding UTF8
if (-not $lignes) { throw "Aucun utilisateur dans $CsvUtilisateurs" }

$obligatoires = 'Prenom', 'Nom', 'OU'

# 2. Traitement ligne par ligne
$resultats = foreach ($ligne in $lignes) {
    $nomComplet = "$($ligne.Prenom) $($ligne.Nom)".Trim()

    $manquants = $obligatoires | Where-Object { [string]::IsNullOrWhiteSpace($ligne.$_) }
    if ($manquants) {
        New-Resultat '' $nomComplet 'Erreur' "Champ manquant : $($manquants -join ', ')"
        continue
    }

    $identifiant = ConvertTo-Identifiant $ligne.Prenom $ligne.Nom
    $sam = if ($identifiant.Length -gt 20) { $identifiant.Substring(0, 20) } else { $identifiant }

    $upn = "$identifiant@$Domaine"
    try {
        $existant = Get-ADUser -Filter "SamAccountName -eq '$sam' -or UserPrincipalName -eq '$upn'"
    }
    catch {
        New-Resultat $sam $nomComplet 'Erreur' "Lecture AD impossible : $($_.Exception.Message)"
        continue
    }
    if ($existant) {
        New-Resultat $sam $nomComplet 'Existe déjà' 'Identifiant ou UPN déjà utilisé : à vérifier à la main'
        continue
    }

    $parametres = @{
        Name                  = $nomComplet
        GivenName             = $ligne.Prenom
        Surname               = $ligne.Nom
        DisplayName           = $nomComplet
        SamAccountName        = $sam
        UserPrincipalName     = $upn
        Department            = $ligne.Service
        Title                 = $ligne.Fonction
        Path                  = $ligne.OU
        AccountPassword       = New-MotDePasseAleatoire
        ChangePasswordAtLogon = $true
        Enabled               = $false
    }

    try {
        if ($PSCmdlet.ShouldProcess("$sam ($($ligne.OU))", 'Créer le compte AD')) {
            New-ADUser @parametres
            $groupes = $ligne.Groupes -split '\|' | ForEach-Object { $_.Trim() } | Where-Object { $_ }
            $erreursGroupes = foreach ($groupe in $groupes) {
                try { Add-ADGroupMember -Identity $groupe -Members $sam }
                catch { "$groupe ($($_.Exception.Message))" }
            }
            if ($erreursGroupes) {
                New-Resultat $sam $nomComplet 'Créé, groupe en erreur' "À vérifier : $($erreursGroupes -join ', ')"
            }
            else {
                New-Resultat $sam $nomComplet 'Créé' "Groupes : $($groupes -join ', ')"
            }
        }
        else {
            New-Resultat $sam $nomComplet 'Simulation'
        }
    }
    catch {
        New-Resultat $sam $nomComplet 'Erreur' $_.Exception.Message
    }
}

# 3. Rapport
$resultats | Export-Csv -Path $Rapport -Delimiter ';' -NoTypeInformation -Encoding UTF8 -WhatIf:$false
$resultats | Format-Table -AutoSize | Out-String | Write-Host
Write-Host "Rapport : $Rapport" -ForegroundColor Green
