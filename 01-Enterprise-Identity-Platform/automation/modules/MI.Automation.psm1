<#
.SYNOPSIS
MI.Automation - wrapper module for the MI identity automation stack.
.DESCRIPTION
This module serves as the central import point for the broader MI automation library.
It loads the individual Graph-powered helper modules used for provisioning, role mapping,
management assignments, licensing, and lifecycle workflows.

NOTES
Use this wrapper when scripts need a single module import instead of importing each
MI.* helper independently.
#>

$moduleRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$moduleFiles = @(
    'MI.Logging.psm1',
    'MI.Provisioning.psm1',
    'MI.Movers.psm1',
    'MI.Groups.psm1',
    'MI.AdministrativeUnits.psm1',
    'MI.Managers.psm1',
    'MI.RBAC_Automation.psm1',
    'MI.Licensing.psm1',
    'MI.Reporting.psm1'
)

foreach ($file in $moduleFiles) {
    $path = Join-Path $moduleRoot $file
    if (-not (Test-Path $path)) {
        throw "Required MI automation module not found: $path"
    }
    Import-Module -Name $path -Force
}
