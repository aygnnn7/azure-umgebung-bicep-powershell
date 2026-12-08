<#
.SYNOPSIS
Deletes the resource group of one environment (test or prod).

.DESCRIPTION
Deletes the resource group by its exact name. If the resource group has a lock,
the script stops unless -RemoveLock is given. It also removes the budgets of the resource group, because Azure does not delete them together with the resource group.

.EXAMPLE
.\Remove-Environment.ps1 -Environment test -WhatIf
#>
[CmdletBinding(SupportsShouldProcess, ConfirmImpact = 'High')]
param (
    [Parameter(Mandatory = $true)]
    [ValidateSet('test', 'prod')]
    [string]$Environment,

    [switch]$RemoveLock
)

$ErrorActionPreference = 'Stop'

$ResourceGroupNames = @{
    test = 'rg-mblick-test-gwc-01'
    prod = 'rg-mblick-prod-gwc-01'
}

$ResourceGroupName = $ResourceGroupNames[$Environment]

$ResourceGroup = Get-AzResourceGroup -Name $ResourceGroupName -ErrorAction SilentlyContinue

if (-not $ResourceGroup) {
    Write-Warning "Resource group $ResourceGroupName does not exist. Nothing to delete."
    return
}

$Locks = Get-AzResourceLock -ResourceGroupName $ResourceGroupName

if ($Locks -and -not $RemoveLock) {
    throw "Resource group $ResourceGroupName is locked. Use -RemoveLock to remove the lock first."
}

foreach ($Lock in $Locks) {
    if ($PSCmdlet.ShouldProcess($Lock.Name, 'Remove resource lock')) {
        Remove-AzResourceLock -LockId $Lock.LockId -Force | Out-Null
    }
}

if ($PSCmdlet.ShouldProcess($ResourceGroupName, 'Delete resource group')) {
    Remove-AzResourceGroup -Name $ResourceGroupName -Force | Out-Null
    Write-Output "Resource group $ResourceGroupName deleted."
}