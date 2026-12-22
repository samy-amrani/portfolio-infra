<#
.SYNOPSIS
    Exercice 3 (AZ-104) : compte de stockage privé avec suppression réversible.
.DESCRIPTION
    Exercice de formation. À lancer dans Azure Cloud Shell (PowerShell).
    Crée le compte, le conteneur privé « documents » et y dépose un fichier fictif.
    L'accès SAS, la suppression et la restauration se font ensuite à la main. C'est l'exercice.
.EXAMPLE
    ./Lab3-Stockage.ps1
.EXAMPLE
    ./Lab3-Stockage.ps1 -Nettoyer
#>
[CmdletBinding()]
param([string] $Region = 'francecentral', [switch] $Nettoyer)
$ErrorActionPreference = 'Stop'
$rg = 'rg-lab3'

if ($Nettoyer) {
    Remove-AzResourceGroup -Name $rg -Force | Out-Null
    Write-Host "$rg supprimé." -ForegroundColor Yellow
    return
}
$tags = @{ projet = 'portfolio'; usage = 'formation' }
New-AzResourceGroup -Name $rg -Location $Region -Tag $tags -Force | Out-Null

# Nom unique dans tout Azure : minuscules et chiffres seulement
$nom = 'stlab3' + (Get-Random -Minimum 100000 -Maximum 999999)
$compte = New-AzStorageAccount -ResourceGroupName $rg -Name $nom -Location $Region -SkuName Standard_LRS -Kind StorageV2 `
    -MinimumTlsVersion TLS1_2 -AllowBlobPublicAccess $false -Tag $tags

Enable-AzStorageBlobDeleteRetentionPolicy -ResourceGroupName $rg -StorageAccountName $nom -RetentionDays 7 | Out-Null

New-AzStorageContainer -Name 'documents' -Context $compte.Context | Out-Null
$fichier = Join-Path ([IO.Path]::GetTempPath()) 'procedure-demo.txt'
Set-Content -Path $fichier -Value 'Document fictif pour un exercice de formation.' -Encoding utf8
Set-AzStorageBlobContent -File $fichier -Container 'documents' -Blob 'procedure-demo.txt' -Context $compte.Context `
    -Properties @{ ContentType = 'text/plain; charset=utf-8' } | Out-Null

Write-Host "Prêt : $nom / documents / procedure-demo.txt" -ForegroundColor Green
Write-Host "URL sans droit (doit être refusée) : $($compte.PrimaryEndpoints.Blob)documents/procedure-demo.txt"
