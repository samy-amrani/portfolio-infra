# Lance tous les tests du dépôt : ./tests/Lancer-Tests.ps1
$ErrorActionPreference = 'Stop'
foreach ($module in @{ Name = 'Pester'; Version = '5.0' }, @{ Name = 'PSScriptAnalyzer'; Version = '1.20' }) {
    $present = Get-Module $module.Name -ListAvailable | Where-Object Version -ge $module.Version
    if (-not $present) {
        [Net.ServicePointManager]::SecurityProtocol = 'Tls12'
        Install-Module $module.Name -MinimumVersion $module.Version -Scope CurrentUser -Force -SkipPublisherCheck
    }
    Import-Module $module.Name -MinimumVersion $module.Version
}
Write-Host "PowerShell $($PSVersionTable.PSVersion)"
$config = New-PesterConfiguration
$config.Run.Path = $PSScriptRoot
$config.Run.Exit = $true
$config.Output.Verbosity = 'Detailed'
Invoke-Pester -Configuration $config
