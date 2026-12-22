# Contrôles communs à tous les scripts du dépôt.
BeforeDiscovery {
    $scripts = Get-ChildItem (Join-Path $PSScriptRoot '..') -Recurse -Filter *.ps1 |
        Where-Object Name -NotLike '*.Tests.ps1' | ForEach-Object { @{ Nom = $_.Name; Chemin = $_.FullName } }
}

Describe '<Nom>' -ForEach $scripts {
    It 'se lit sans erreur de syntaxe' {
        $erreurs = $null
        [void][Management.Automation.Language.Parser]::ParseFile($Chemin, [ref]$null, [ref]$erreurs)
        $erreurs | Should -BeNullOrEmpty
    }
    It 'est enregistré en UTF-8 avec BOM (accents sous Windows PowerShell 5.1)' {
        [IO.File]::ReadAllBytes($Chemin)[0..2] | Should -Be @(0xEF, 0xBB, 0xBF)
    }
    It 'respecte les règles PSScriptAnalyzer' {
        $regles = Join-Path $PSScriptRoot 'PSScriptAnalyzerSettings.psd1'
        Invoke-ScriptAnalyzer -Path $Chemin -Settings $regles |
            ForEach-Object { "$($_.RuleName) ligne $($_.Line) : $($_.Message)" } | Should -BeNullOrEmpty
    }
    It 'utilise des paramètres qui existent (modules Windows installés)' {
        $ast = [Management.Automation.Language.Parser]::ParseFile($Chemin, [ref]$null, [ref]$null)
        $appels = $ast.FindAll({ $args[0] -is [Management.Automation.Language.CommandAst] }, $true)
        $inconnus = foreach ($appel in $appels) {
            if (-not $appel.GetCommandName()) { continue }   # appel par variable ou expression
            $commande = Get-Command $appel.GetCommandName() -CommandType Cmdlet, Function -ErrorAction SilentlyContinue | Select-Object -First 1
            if (-not $commande.Module) { continue }
            $connus = @($commande.Parameters.Keys) + @($commande.Parameters.Values.Aliases)
            foreach ($p in $appel.CommandElements | Where-Object { $_ -is [Management.Automation.Language.CommandParameterAst] }) {
                if (-not ($connus -like "$($p.ParameterName)*")) { "$($commande.Name) -$($p.ParameterName)" }
            }
        }
        $inconnus | Should -BeNullOrEmpty
    }
}
