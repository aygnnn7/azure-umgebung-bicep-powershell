[CmdletBinding(SupportsShouldProcess)]
param(
    [Parameter(Mandatory = $true)]
    [ValidateSet('test', 'prod')]
    [string]$Environment
)

$ErrorActionPreference = 'Stop'

$TemplateFile = Join-Path $PSScriptRoot '../bicep/01-grundlage/main.bicep'

$ParameterFile = Join-Path $PSScriptRoot "../bicep/01-grundlage/$Environment.bicepparam"

New-AzSubscriptionDeployment `
    -Location germanywestcentral `
    -TemplateFile $TemplateFile `
    -TemplateParameterFile $ParameterFile `
    -WhatIf:$WhatIfPreference

