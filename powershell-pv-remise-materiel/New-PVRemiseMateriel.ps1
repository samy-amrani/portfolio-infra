<#
.SYNOPSIS
    Génère un PV (procès-verbal) de remise de matériel informatique.

.DESCRIPTION
    Version de démonstration pour portfolio, réécrite de zéro.
    Elle ne contient aucun code ni aucune donnée d'un employeur ou d'un client :
    tous les noms, numéros de série et adresses sont des exemples fictifs.

    Le script :
      1. lit la liste du matériel à remettre dans un fichier CSV ;
      2. vérifie les champs obligatoires ;
      3. produit un PV en HTML (imprimable en PDF depuis le navigateur),
         avec une zone de signature pour le technicien et pour l'utilisateur ;
      4. ajoute une ligne par équipement dans un journal CSV pour garder une trace
         (si le journal ne peut pas être écrit, le PV est supprimé pour rester cohérent).

.EXAMPLE
    .\New-PVRemiseMateriel.ps1 -Utilisateur "Jean Exemple" -Service "Comptabilité" `
        -CsvMateriel .\exemple_materiel.csv -Technicien "Technicien Demo"

.EXAMPLE
    .\New-PVRemiseMateriel.ps1 -Utilisateur "Jean Exemple" -Service "Comptabilité" `
        -CsvMateriel .\exemple_materiel.csv -Technicien "Technicien Demo" `
        -Reserves "Rayure sur le capot du portable"
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory)] [string] $Utilisateur,
    [Parameter(Mandatory)] [string] $Service,
    [Parameter(Mandatory)] [string] $CsvMateriel,
    [Parameter(Mandatory)] [string] $Technicien,
    [string] $Reserves = '',
    [string] $DossierSortie = (Join-Path $PSScriptRoot 'PV'),
    [string] $Journal = (Join-Path $PSScriptRoot 'journal_remises.csv')
)

$ErrorActionPreference = 'Stop'

# 1. Lecture et contrôle du matériel
if (-not (Test-Path $CsvMateriel)) { throw "Fichier introuvable : $CsvMateriel" }
$materiel = Import-Csv -Path $CsvMateriel -Delimiter ';' -Encoding UTF8
if (-not $materiel) { throw "Aucun matériel dans $CsvMateriel" }

$colonnes = 'Type', 'Modele', 'NumeroSerie'
foreach ($ligne in $materiel) {
    foreach ($col in $colonnes) {
        if ([string]::IsNullOrWhiteSpace($ligne.$col)) {
            throw "Champ '$col' manquant pour une ligne du fichier."
        }
    }
}

# 2. Construction du PV
$date      = Get-Date
$numeroPV  = 'PV-{0:yyyyMMdd-HHmmss-fff}' -f $date
$enc       = { param($t) [System.Net.WebUtility]::HtmlEncode([string]$t) }
$texteReserves = if ([string]::IsNullOrWhiteSpace($Reserves)) { 'Aucune' } else { $Reserves }

$lignesHtml = ($materiel | ForEach-Object {
    "<tr><td>$(& $enc $_.Type)</td><td>$(& $enc $_.Modele)</td><td>$(& $enc $_.NumeroSerie)</td><td>$(& $enc $_.Etat)</td></tr>"
}) -join "`n"

$html = @"
<!DOCTYPE html>
<html lang="fr"><head><meta charset="utf-8"><title>$numeroPV</title>
<style>
 body{font-family:Segoe UI,Arial,sans-serif;margin:40px;color:#222}
 table{border-collapse:collapse;width:100%;margin:20px 0}
 th,td{border:1px solid #999;padding:6px 10px;text-align:left}
 th{background:#eee}
 .sign{display:flex;gap:40px;margin-top:50px}
 .sign div{flex:1;border-top:1px solid #333;padding-top:6px}
</style></head><body>
<h1>Procès-verbal de remise de matériel</h1>
<p><b>N° :</b> $numeroPV<br>
<b>Date :</b> $($date.ToString('dd/MM/yyyy HH:mm'))<br>
<b>Utilisateur :</b> $(& $enc $Utilisateur) ($(& $enc $Service))<br>
<b>Technicien :</b> $(& $enc $Technicien)</p>
<table><tr><th>Type</th><th>Modèle</th><th>N° de série</th><th>État</th></tr>
$lignesHtml
</table>
<p><b>Réserves :</b> $(& $enc $texteReserves)</p>
<p>L'utilisateur reconnaît avoir reçu le matériel ci-dessus, dans l'état indiqué et sous les
réserves éventuelles mentionnées, et s'engage à le restituer à la fin de sa mission.</p>
<div class="sign"><div>Signature du technicien</div><div>Signature de l'utilisateur</div></div>
</body></html>
"@

# 3. Écriture du PV
New-Item -ItemType Directory -Path $DossierSortie -Force | Out-Null
$fichier = Join-Path $DossierSortie "$numeroPV.html"
if (Test-Path $fichier) { throw "Le PV $fichier existe déjà : relancez le script." }
Set-Content -Path $fichier -Value $html -Encoding UTF8

# 4. Journal des remises (si l'écriture échoue, on supprime le PV pour rester cohérent)
$lignesJournal = $materiel | ForEach-Object {
    [pscustomobject]@{
        NumeroPV    = $numeroPV
        Date        = $date.ToString('yyyy-MM-dd HH:mm')
        Utilisateur = $Utilisateur
        Service     = $Service
        Type        = $_.Type
        NumeroSerie = $_.NumeroSerie
        Technicien  = $Technicien
        Reserves    = $texteReserves
    }
}
try {
    $lignesJournal | Export-Csv -Path $Journal -Delimiter ';' -NoTypeInformation -Append -Encoding UTF8
}
catch {
    Remove-Item -Path $fichier -ErrorAction SilentlyContinue
    throw "Journal impossible à écrire ($Journal) : PV annulé. Détail : $($_.Exception.Message)"
}

Write-Host "PV créé : $fichier" -ForegroundColor Green
