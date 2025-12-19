<#
.SYNOPSIS
Enterprise Azure Automation Runbook to start or stop Azure VMs based on tags.

.DESCRIPTION
This runbook uses Managed Identity and RBAC to automatically start or stop
Azure Virtual Machines based on a tag (AutoSchedule=true).

.PARAMETER Action
Start or Stop virtual machines.

.AUTHOR
WELLARS

#>


param(
    [Parameter(Mandatory=$true)]
    [ValidateSet("Start","Stop")]
    [string]$Action,

    [Parameter(Mandatory=$false)]
    [string]$ResourceGroup = "",

    [Parameter(Mandatory=$false)]
    [string]$TagName = "AutoSchedule",
    
    [Parameter(Mandatory=$false)]
    [string]$TagValue = "true"
)

# Connexion via Managed Identity du Automation Account
Write-Output "Connexion avec Managed Identity..."
Connect-AzAccount -Identity

# IMPORTANT : définir explicitement la subscription
$context = Get-AzContext
if (-not $context.Subscription.Id) {
    throw "Aucune subscription détectée pour la Managed Identity"
}
Set-AzContext -SubscriptionId $context.Subscription.Id
Write-Output "Subscription utilisée : $($context.Subscription.Name)"

# Sélection des VMs : par ResourceGroup si renseigné, sinon par tag
if ($ResourceGroup -ne "") {
    Write-Output "Recherche des VMs dans le Resource Group : $ResourceGroup"
    $vms = Get-AzVM -ResourceGroupName $ResourceGroup -Status
} else {
    Write-Output "Recherche des VMs taggées $TagName=$TagValue"
    $vms = Get-AzVM -Status | Where-Object {
        $_.Tags.ContainsKey($TagName) -and $_.Tags[$TagName] -eq $TagValue
    }
}

if (-not $vms -or $vms.Count -eq 0) {
    Write-Output "Aucune VM trouvée."
    return
}

foreach ($vm in $vms) {

    $rg = $vm.ResourceGroupName
    $name = $vm.Name
    $powerState = ($vm.Statuses | Where-Object { $_.Code -like "PowerState/*" }).DisplayStatus

    Write-Output "VM: $name | RG: $rg | État: $powerState | Action: $Action"

    try {
        if ($Action -eq "Stop") {
            if ($powerState -notlike "*deallocated*" -and $powerState -notlike "*stopped*") {
                Write-Output " Arrêt (deallocate) de $name..."
                Stop-AzVM -ResourceGroupName $rg -Name $name -Force -ErrorAction Stop
                Write-Output " Stop demandé pour $name"
            } else {
                Write-Output " $name est déjà arrêtée."
            }
        }
        elseif ($Action -eq "Start") {
            if ($powerState -notlike "*running*") {
                Write-Output " Démarrage de $name..."
                Start-AzVM -ResourceGroupName $rg -Name $name -ErrorAction Stop
                Write-Output " Start demandé pour $name"
            } else {
                Write-Output " $name est déjà démarrée."
            }
        }
    }
    catch {
        Write-Error " Erreur sur la VM $name : $_"
    }
}
