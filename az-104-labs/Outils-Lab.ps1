# Fonctions communes aux scripts de lab Azure (exercices de formation).

function Get-TailleDisponible {
    # Première petite taille proposée à l'abonnement dans la région, avec assez de quota
    # (les anciennes tailles B, comme B2s, sont fermées aux nouveaux abonnements depuis juillet 2026)
    param([string] $Region, [int] $NombreVm = 1)
    $candidates = 'Standard_B2s_v2', 'Standard_B2as_v2', 'Standard_D2as_v5', 'Standard_D2s_v5', 'Standard_D2as_v6', 'Standard_D2s_v6'
    $skus = Get-AzComputeResourceSku -Location $Region | Where-Object { $_.ResourceType -eq 'virtualMachines' }
    $quotas = Get-AzVMUsage -Location $Region
    foreach ($taille in $candidates) {
        $sku = $skus | Where-Object { $_.Name -eq $taille -and -not $_.Restrictions } | Select-Object -First 1
        if (-not $sku) { continue }
        $quota = $quotas | Where-Object { $_.Name.Value -eq $sku.Family } | Select-Object -First 1
        if ($quota -and ($quota.Limit - $quota.CurrentValue) -lt (2 * $NombreVm)) { continue }
        return $taille
    }
    throw "Aucune petite taille de VM disponible dans $Region. Essayez une autre région (-Region westeurope) ou demandez du quota."
}

function New-VmWindows {
    # VM Windows Server 2022, démarrage sécurisé, disque supprimé avec la VM
    param(
        [string] $Nom, [string] $Groupe, [string] $Region, [string] $Taille, [pscredential] $Compte,
        [string] $SousReseauId, [string] $IpPubliqueId, [string] $IpPrivee, [string[]] $Dns
    )
    $reseau = @{ Name = "nic-$Nom"; ResourceGroupName = $Groupe; Location = $Region; SubnetId = $SousReseauId }
    if ($IpPubliqueId) { $reseau.PublicIpAddressId = $IpPubliqueId }
    if ($IpPrivee) { $reseau.PrivateIpAddress = $IpPrivee }
    if ($Dns) { $reseau.DnsServer = $Dns }
    $nic = New-AzNetworkInterface @reseau

    $vm = New-AzVMConfig -VMName $Nom -VMSize $Taille -SecurityType TrustedLaunch
    $vm = Set-AzVMUefi -VM $vm -EnableVtpm $true -EnableSecureBoot $true
    $vm = Set-AzVMOperatingSystem -VM $vm -Windows -ComputerName $Nom -Credential $Compte -ProvisionVMAgent
    $vm = Set-AzVMSourceImage -VM $vm -PublisherName MicrosoftWindowsServer -Offer WindowsServer -Skus '2022-datacenter-g2' -Version latest
    $vm = Set-AzVMOSDisk -VM $vm -CreateOption FromImage -StorageAccountType StandardSSD_LRS -DeleteOption Delete
    $vm = Add-AzVMNetworkInterface -VM $vm -Id $nic.Id
    $vm = Set-AzVMBootDiagnostic -VM $vm -Disable
    New-AzVM -ResourceGroupName $Groupe -Location $Region -VM $vm | Out-Null
}
