BeforeAll {
    $dossier = Join-Path $PSScriptRoot '../powershell-pv-remise-materiel'
    $script = Join-Path $dossier 'New-PVRemiseMateriel.ps1'
    $csvExemple = Join-Path $dossier 'exemple_materiel.csv'

    function Invoke-Pv([string] $Csv = $csvExemple, [hashtable] $Autres = @{}) {
        $sortie = Join-Path $TestDrive ([guid]::NewGuid())
        $journal = "$sortie.csv"
        & $script -Utilisateur 'Jean Exemple' -Service 'Comptabilité' -Technicien 'Technicien Demo' `
            -CsvMateriel $Csv -DossierSortie $sortie -Journal $journal @Autres 6>$null
        [pscustomobject]@{
            Html    = Get-Content (Join-Path $sortie '*.html') -Raw -Encoding UTF8
            Journal = @(Import-Csv $journal -Delimiter ';' -Encoding UTF8)
        }
    }
}

Describe 'PV de remise de matériel' {
    It 'crée un PV et une ligne de journal par équipement' {
        $r = Invoke-Pv
        $r.Html | Should -Match 'SN-DEMO-0001'
        $r.Journal.Count | Should -Be 3
    }
    It 'garde les accents (Windows PowerShell 5.1 et PowerShell 7)' {
        (Invoke-Pv).Html | Should -Match 'Procès-verbal de remise de matériel'
    }
    It 'écrit « Aucune » sans réserve, sinon la réserve saisie' {
        (Invoke-Pv).Html | Should -Match 'Réserves :</b> Aucune'
        (Invoke-Pv -Autres @{ Reserves = 'Rayure' }).Html | Should -Match 'Réserves :</b> Rayure'
    }
    It 'neutralise le HTML saisi dans les champs' {
        (Invoke-Pv -Autres @{ Reserves = '<script>x</script>' }).Html | Should -Not -Match '<script>'
    }
    It 'refuse un équipement sans numéro de série' {
        $csv = Join-Path $TestDrive 'incomplet.csv'
        "Type;Modele;NumeroSerie;Etat`nCasque;Modele X;;Neuf" | Set-Content $csv -Encoding UTF8
        { Invoke-Pv -Csv $csv } | Should -Throw '*NumeroSerie*'
    }
    It 'supprime le PV si le journal ne peut pas être écrit' {
        $sortie = Join-Path $TestDrive 'annule'
        { & $script -Utilisateur 'Jean' -Service 'S' -Technicien 'T' -CsvMateriel $csvExemple `
                -DossierSortie $sortie -Journal (Join-Path $TestDrive 'absent/journal.csv') } | Should -Throw '*PV annulé*'
        @(Get-ChildItem $sortie -Filter *.html).Count | Should -Be 0
    }
}
