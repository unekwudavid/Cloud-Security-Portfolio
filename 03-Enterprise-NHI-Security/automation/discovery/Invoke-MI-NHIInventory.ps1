# ------------------------------------------------------------
# MI Enterprise NHI Inventory Orchestrator
# ------------------------------------------------------------

[CmdletBinding()]
param(
    [string]$OutputPath = ".\reports\inventory"
)

$ErrorActionPreference = "Stop"

# Load reusable discovery and processing functions
. "$PSScriptRoot\Get-MI-NHIInventory.ps1"

# ------------------------------------------------------------
# NHI Inventory Collection Workflow
# ------------------------------------------------------------

function Invoke-MINHIInventoryCollection {

    Write-MILog "Starting NHI inventory collection workflow."

    # Discover application registrations
    $Applications = @(
        Get-MIApplicationInventory
    )

    # Discover service principals
    $ServicePrincipals = @(
        Get-MIServicePrincipalInventory
    )

    Write-MILog "Discovered $($Applications.Count) application registrations."
    Write-MILog "Discovered $($ServicePrincipals.Count) service principals."

    # Process application registrations
    $ProcessedApplications = Get-MIProcessedApplicationInventory `
        -Applications $Applications

    # Process service principals
    $ProcessedServicePrincipals = Get-MIProcessedServicePrincipalInventory `
        -ServicePrincipals $ServicePrincipals

    # Resolve declared and granted permissions
    $ResolvedPermissions = Get-MIResolvedPermissionInventory `
        -ApplicationPermissions $ProcessedApplications.Permissions `
        -GrantedApplicationPermissions $ProcessedServicePrincipals.GrantedApplicationPermissions `
        -DelegatedPermissionGrants $ProcessedServicePrincipals.DelegatedPermissionGrants `
        -ServicePrincipals $ServicePrincipals

    Write-MILog "NHI inventory collection workflow completed."

    return [PSCustomObject]@{

        GeneratedAt = Get-Date -Format "yyyy-MM-dd HH:mm:ss"

        Summary = [PSCustomObject]@{
            ApplicationRegistrationCount = $Applications.Count
            ServicePrincipalCount = $ServicePrincipals.Count
        }

        Applications = $ProcessedApplications
        ServicePrincipals = $ProcessedServicePrincipals
        ResolvedPermissions = $ResolvedPermissions
    }
}

# ------------------------------------------------------------
# NHI Inventory Report Generation
# ------------------------------------------------------------

function Export-MINHIInventoryReports {

    param(
        [Parameter(Mandatory)]
        [object]$Inventory,

        [Parameter(Mandatory)]
        [string]$ReportDirectory,

        [Parameter(Mandatory)]
        [string]$InventoryPrefix
    )

    Write-MILog "Starting NHI inventory report generation."

    # Export complete consolidated inventory
    $JsonPath = Join-Path `
        $ReportDirectory `
        "$InventoryPrefix.json"

    $Inventory |
        ConvertTo-Json -Depth 20 |
        Set-Content -Path $JsonPath -Encoding UTF8

    # Define individual CSV report datasets
    $Reports = @(
        @{
            Name = "application-registrations"
            Data = $Inventory.Applications.Applications
        }
        @{
            Name = "application-owners"
            Data = $Inventory.Applications.Owners
        }
        @{
            Name = "application-credentials"
            Data = $Inventory.Applications.Credentials
        }
        @{
            Name = "application-declared-permissions"
            Data = $Inventory.ResolvedPermissions.DeclaredPermissions
            }
            
        @{
            Name = "application-risk-indicators"
            Data = $Inventory.Applications.RiskFindings
        }
        @{
            Name = "service-principals"
            Data = $Inventory.ServicePrincipals.ServicePrincipals
        }
        @{
            Name = "service-principal-owners"
            Data = $Inventory.ServicePrincipals.Owners
        }
        @{
            Name = "service-principal-credentials"
            Data = $Inventory.ServicePrincipals.Credentials
        }
        @{
            Name = "granted-application-permissions"
            Data = $Inventory.ResolvedPermissions.GrantedApplicationPermissions
        }
        @{
            Name = "delegated-permissions"
            Data = $Inventory.ResolvedPermissions.DelegatedPermissions
        }
        @{
            Name = "service-principal-risk-indicators"
            Data = $Inventory.ServicePrincipals.RiskFindings
        }
    )

    foreach ($Report in $Reports) {

        $CsvPath = Join-Path `
            $ReportDirectory `
            "$InventoryPrefix-$($Report.Name).csv"

        $ReportData = @($Report.Data)

        if ($ReportData.Count -gt 0) {

            $ReportData |
                Export-Csv `
                    -Path $CsvPath `
                    -NoTypeInformation `
                    -Encoding UTF8
        }
        else {

            Write-MILog "No records available for $($Report.Name). CSV not generated." "WARNING"
        }
    }

    Write-MILog "NHI inventory JSON report generated: $JsonPath"
    Write-MILog "NHI inventory CSV report generation completed."

    return $JsonPath
}

# ------------------------------------------------------------
# Execute Inventory Workflow
# ------------------------------------------------------------

try {

    Initialize-MINHIDiscovery -OutputPath $OutputPath | Out-Null
   
    $Inventory = Invoke-MINHIInventoryCollection

    Write-MILog "Report directory: $script:ReportDirectory"
    Write-MILog "Inventory prefix: $script:InventoryPrefix"

    $JsonReport = Export-MINHIInventoryReports `
    -Inventory $Inventory `
    -ReportDirectory $script:ReportDirectory `
    -InventoryPrefix $script:InventoryPrefix

Write-MILog "Inventory JSON report: $JsonReport"

Write-MILog "NHI inventory orchestration completed successfully."

return $Inventory
  
}
catch {

    Write-MILog "NHI inventory orchestration failed: $($_.Exception.Message)" "ERROR"

    throw
}

