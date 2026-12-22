<#
.SYNOPSIS
    Lab AD, étapes 4 et 5 : partage Compta (droits par groupe) et GPO de verrouillage de session.
.DESCRIPTION
    Exercice de formation. À lancer sur DC01. Dans une vraie entreprise, le partage serait sur un
    serveur de fichiers, pas sur le contrôleur de domaine.
    La GPO du lecteur réseau S: se crée ensuite à la main dans la console GPMC. C'est l'exercice.
#>
[CmdletBinding()]
param([string] $Dossier = 'C:\Partages\Compta')
$ErrorActionPreference = 'Stop'
$domaine = Get-ADDomain
$groupe = "$($domaine.NetBIOSName)\GRP-Comptabilite"

# 1. Dossier et droits NTFS : héritage coupé, puis SYSTEM et Administrateurs (SID, donc valable
#    quelle que soit la langue de Windows) en contrôle total, le groupe en modification
New-Item -ItemType Directory -Path $Dossier -Force | Out-Null
icacls $Dossier /inheritance:r /grant:r '*S-1-5-18:(OI)(CI)F' '*S-1-5-32-544:(OI)(CI)F' "${groupe}:(OI)(CI)M" | Out-Null
if ($LASTEXITCODE -ne 0) { throw "icacls a échoué sur $Dossier." }

# 2. Partage : même groupe
if (-not (Get-SmbShare -Name 'Compta' -ErrorAction SilentlyContinue)) {
    New-SmbShare -Name 'Compta' -Path $Dossier -ChangeAccess $groupe -FolderEnumerationMode AccessBased | Out-Null
}

# 3. GPO : verrouillage de la session après 10 minutes sans activité
$gpo = 'GPO-Verrouillage-10min'
if (-not (Get-GPO -Name $gpo -ErrorAction SilentlyContinue)) {
    New-GPO -Name $gpo -Comment 'Lab : verrouillage de session après 10 min' | Out-Null
    New-GPLink -Name $gpo -Target "OU=Utilisateurs,$($domaine.DistinguishedName)" | Out-Null
}
$cle = 'HKCU\Software\Policies\Microsoft\Windows\Control Panel\Desktop'
$reglages = [ordered]@{ ScreenSaveActive = '1'; ScreenSaverIsSecure = '1'; ScreenSaveTimeOut = '600'; 'SCRNSAVE.EXE' = 'scrnsave.scr' }
foreach ($r in $reglages.GetEnumerator()) {
    Set-GPRegistryValue -Name $gpo -Key $cle -ValueName $r.Key -Type String -Value $r.Value | Out-Null
}

Get-SmbShareAccess -Name 'Compta' | Format-Table AccountName, AccessControlType, AccessRight
icacls $Dossier
Write-Host 'Prêt. À toi : GPMC > nouvelle GPO « GPO-Lecteur-Compta » liée à l''OU Comptabilite (lecteur S:).' -ForegroundColor Green
