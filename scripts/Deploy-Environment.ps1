[CmdletBinding(SupportsShouldProcess)]
param(
    [Parameter(Mandatory = $true)]
    [ValidateSet('test', 'prod')]
    [string]$Environment,

    [string]$ContactEmails = ''
)

$ErrorActionPreference = 'Stop'

if ($Environment -eq 'test' -and [string]::IsNullOrWhiteSpace($ContactEmails)) {
    throw 'ContactEmails is required for test.'
}

$TemplateFile = Join-Path $PSScriptRoot '../bicep/01-grundlage/main.bicep'

$ParameterFile = Join-Path $PSScriptRoot "../bicep/01-grundlage/$Environment.bicepparam"

New-AzSubscriptionDeployment `
    -Location germanywestcentral `
    -TemplateFile $TemplateFile `
    -TemplateParameterFile $ParameterFile `
    -contactEmails $ContactEmails `
    -WhatIf:$WhatIfPreference