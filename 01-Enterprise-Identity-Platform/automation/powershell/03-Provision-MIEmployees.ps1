<#
.SYNOPSIS
Creates pilot users for the Mustard Innovations Enterprise Cloud IAM project.

.DESCRIPTION
Imports validated HR data, generates identity attributes,
and provisions users into Microsoft Entra ID.

AUTHOR
David Adama

VERSION
1.0
#>

# ============================================
# Load Configuration
# ============================================

#Execution mode.
param(

    [switch]$Live,

    [int]$Limit = 1

)

#Run metadata
$RunId = (New-Guid).Guid

$StartTime = Get-Date

#Script dir
$ScriptDir = Split-Path -Parent $PSCommandPath
$ProjectRoot = Split-Path -Parent (Split-Path -Parent $ScriptDir)
$RepoRoot = Split-Path -Parent $ProjectRoot
$ConfigPath = Join-Path $ProjectRoot "automation\configuration\tenant-config.psd1"
$CsvPath    = Join-Path $ProjectRoot "HR\source\pilot-employees.csv"
$ReportDir  = Join-Path $ProjectRoot "automation\reports"
if (-not (Test-Path $ConfigPath)) {
    Write-Host "ERROR: Config file not found at $ConfigPath" -ForegroundColor Red
    exit 1
}

if (-not (Test-Path $CsvPath)) {
    Write-Host "ERROR: HR CSV file not found at $CsvPath" -ForegroundColor Red
    exit 1
}

$Config = Import-PowerShellDataFile $ConfigPath
$Employees = Import-Csv $CsvPath

if (-not $Config) {
    Write-Host "ERROR: Configuration failed to load from $ConfigPath" -ForegroundColor Red
    exit 1
}

if (-not $Config.TenantDomain) {
    Write-Host "ERROR: TenantDomain is not defined in configuration." -ForegroundColor Red
    exit 1
}

if (-not $Config.Countries) {
    Write-Host "ERROR: Countries mapping is missing from configuration." -ForegroundColor Red
    exit 1
}

# ============================================
# Load Required Modules
# ============================================

$ModuleRoot = Join-Path $PSScriptRoot "..\modules"

Import-Module "$ModuleRoot\MI.Logging.psm1" -Force
Import-Module "$ModuleRoot\MI.Provisioning.psm1" -Force
Import-Module "$ModuleRoot\MI.Groups.psm1" -Force
Import-Module "$ModuleRoot\MI.AdministrativeUnits.psm1" -Force
Import-Module "$ModuleRoot\MI.Managers.psm1" -Force
Import-Module "$ModuleRoot\MI.Licensing.psm1" -Force
Import-Module "$ModuleRoot\MI.Reporting.psm1" -Force
Import-Module "$ModuleRoot\MI.RBAC_Automation.psm1" -Force

# Source provisioning status constants into global scope so module functions can access them
. "$PSScriptRoot\..\constants\ProvisioningStatus.ps1"
$global:ProvisioningStatus = $ProvisioningStatus

# Create a list to store provisioning results
$Results = [System.Collections.Generic.List[object]]::new()

#check if connected to Microsoft Graph
try {
    $Context = Get-MgContext -ErrorAction Stop

    if (-not $Context -or -not $Context.TenantId -or -not $Context.Account) {
        Write-Host "ERROR: Microsoft Graph context is incomplete. Run Connect-MgGraph -TenantId <tenant-id> and sign in again." -ForegroundColor Red
        exit 1
    }

    Write-Host "Connected to Microsoft Graph as $($Context.Account) in tenant $($Context.TenantId)" -ForegroundColor Green
}
catch {
    Write-Host "ERROR: Not connected to Microsoft Graph. Run Connect-MgGraph first." -ForegroundColor Red
    exit 1
}

# Load assignment mappings for both preview and live execution.
$Mappings = Get-MIGroupMappings `
    -Path (Join-Path $PSScriptRoot "..\configuration\GroupMappings.json")

$ManagerMappings = Get-MIManagerMappings `
    -Path (Join-Path $PSScriptRoot "..\configuration\ManagerMappings.json")

$AUMappings = Get-MIAUMappings `
    -Path (Join-Path $PSScriptRoot "..\configuration\AdministrativeUnits.json")

$LicenseMappings = Get-MILicenseMappings `
    -Path (Join-Path $PSScriptRoot "..\configuration\LicenseMappings.json")

$RBACMappings = Get-Content `
    (Join-Path $PSScriptRoot "..\configuration\RBACMappings.json") -Raw |
    ConvertFrom-Json

#preview mode
if (-not $Live) {

    Write-Host ""
    Write-Host "==============================================" -ForegroundColor Yellow
    Write-Host " PREVIEW MODE" -ForegroundColor Yellow
    Write-Host "==============================================" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "No users will be created."
    Write-Host ""

    $PreviewResults = [System.Collections.Generic.List[object]]::new()

    foreach ($Employee in ($Employees | Select-Object -First $Limit)) {

        $Identity = New-MIUserBody -Employee $Employee -Config $Config
        $UserByUPN = @()
        $UsersByEmployeeId = @()
        $LookupFailed = $false

        try {
            $UserByUPN = @(
                Get-MgUser `
                    -Filter "userPrincipalName eq '$($Identity.UPN)'" `
                    -Property Id,DisplayName,UserPrincipalName,EmployeeId,Department,JobTitle,Country,AccountEnabled `
                    -ErrorAction Stop
            )

            if (-not [string]::IsNullOrWhiteSpace($Employee.EmployeeID)) {
                $UsersByEmployeeId = @(
                    Get-MgUser `
                        -Filter "employeeId eq '$($Employee.EmployeeID)'" `
                        -Property Id,DisplayName,UserPrincipalName,EmployeeId `
                        -ErrorAction Stop
                )
            }
        }
        catch {
            $LookupFailed = $true
            $LookupError = $_.Exception.Message
        }

        $RequiredGroups = @(Get-MIRequiredGroups -Employee $Employee -Mappings $Mappings)
        $AdministrativeUnit = Get-MIAdministrativeUnit -Employee $Employee -Mappings $AUMappings
        $ManagerUPN = $ManagerMappings.Departments.$($Employee.Department)
        $RequiredLicense = Get-MIRequiredLicense -Employee $Employee -Mappings $LicenseMappings
        $RequiredRole = Get-MIRequiredRBACRole -Employee $Employee -Mappings $RBACMappings

        Write-Host ""
        Write-Host "Employee: $($Identity.DisplayName) ($($Employee.EmployeeID))" -ForegroundColor Cyan
        Write-Host "Target UPN       : $($Identity.UPN)"
        Write-Host "Department/Title : $($Employee.Department) / $($Employee.JobTitle)"
        Write-Host "Country          : $($Employee.Country)"

        if ($LookupFailed) {
            $PreviewStatus = "Lookup Failed"
            Write-Host "Directory lookup : FAILED - $LookupError" -ForegroundColor Red
            Write-Host "Planned outcome  : Cannot determine whether the account exists; no changes made." -ForegroundColor Red
        }
        else {
            foreach ($ExistingUser in $UserByUPN) {
                Write-Host ""
                Write-Host "Existing account match (UPN)" -ForegroundColor Yellow
                Write-Host "  Display name   : $($ExistingUser.DisplayName)"
                Write-Host "  UPN            : $($ExistingUser.UserPrincipalName)"
                Write-Host "  Object ID      : $($ExistingUser.Id)"
                Write-Host "  Employee ID    : $(if ($ExistingUser.EmployeeId) { $ExistingUser.EmployeeId } else { '<blank>' })"
                Write-Host "  Department     : $($ExistingUser.Department)"
                Write-Host "  Job title      : $($ExistingUser.JobTitle)"
                Write-Host "  Country        : $($ExistingUser.Country)"
                Write-Host "  Account enabled: $($ExistingUser.AccountEnabled)"
            }

            foreach ($IdMatch in $UsersByEmployeeId | Where-Object { $_.Id -notin $UserByUPN.Id }) {
                Write-Host ""
                Write-Host "Employee ID conflict on another account" -ForegroundColor Red
                Write-Host "  Employee ID    : $($IdMatch.EmployeeId)"
                Write-Host "  Account        : $($IdMatch.DisplayName) <$($IdMatch.UserPrincipalName)>"
                Write-Host "  Object ID      : $($IdMatch.Id)"
            }

            if ($UserByUPN.Count -gt 1 -or @($UsersByEmployeeId | Where-Object { $_.Id -notin $UserByUPN.Id }).Count -gt 0) {
                $PreviewStatus = "Conflict"
                Write-Host "Planned outcome  : Resolve the identity conflict before provisioning." -ForegroundColor Red
            }
            elseif ($UserByUPN.Count -eq 1) {
                $PreviewStatus = "Already Exists"
                Write-Host "Planned outcome  : User creation will be skipped because this UPN already exists." -ForegroundColor Yellow
                if ($UserByUPN[0].EmployeeId -eq $Employee.EmployeeID) {
                    Write-Host "Employee ID check: Already assigned and matches the HR record."
                }
                elseif ([string]::IsNullOrWhiteSpace($UserByUPN[0].EmployeeId)) {
                    Write-Host "Employee ID check: Not assigned; Stage 3 can backfill $($Employee.EmployeeID)."
                }
                else {
                    Write-Host "Employee ID check: MISMATCH - account has '$($UserByUPN[0].EmployeeId)', HR record has '$($Employee.EmployeeID)'." -ForegroundColor Red
                }
            }
            else {
                $PreviewStatus = "Would Create"
                Write-Host "Planned outcome  : Create a new account." -ForegroundColor Green
            }
        }

        Write-Host "Target assignments (only applied to newly created accounts by this workflow):"
        Write-Host "  Groups         : $(if ($RequiredGroups.Count) { $RequiredGroups -join ', ' } else { '<none mapped>' })"
        Write-Host "  Admin unit     : $(if ($AdministrativeUnit) { $AdministrativeUnit } else { '<none mapped>' })"
        Write-Host "  Manager        : $(if ($ManagerUPN) { $ManagerUPN } else { '<none mapped>' })"
        Write-Host "  License        : $(if ($RequiredLicense) { $RequiredLicense } else { '<none mapped>' })"
        Write-Host "  RBAC role      : $(if ($RequiredRole) { $RequiredRole } else { '<none mapped>' })"

        $PreviewResults.Add([PSCustomObject]@{
            EmployeeID = $Employee.EmployeeID
            DisplayName = $Identity.DisplayName
            UserPrincipalName = $Identity.UPN
            Status = $PreviewStatus
            ExistingEmployeeId = if ($UserByUPN.Count -eq 1) { $UserByUPN[0].EmployeeId } else { $null }
        })
    }

    Write-Host ""
    Write-Host "Preview outcome summary"
    Write-Host "-----------------------"
    $PreviewResults | Format-Table EmployeeID, DisplayName, UserPrincipalName, Status, ExistingEmployeeId -AutoSize
    Write-Host "Preview only: no users or assignments were changed."
    Write-Host "Run the script with -Live to execute."
    return

}

foreach ($Employee in ($Employees | Select-Object -First $Limit)) {

    $Result = New-MIUser `
        -Employee $Employee `
        -Config $Config

    if ($Result.Status -eq $ProvisioningStatus.Created) {

        Write-Host ""
        Write-Host "========================================"
        Write-Host " GROUP ASSIGNMENT"
        Write-Host "========================================"

        $RequiredGroups = Get-MIRequiredGroups `
            -Employee $Employee `
            -Mappings $Mappings

        Write-Host "User ObjectId : $($Result.ObjectId)"
        Write-Host "Groups:"

        foreach($Group in $RequiredGroups){
            Write-Host " - $Group"
        }

        #add user to required groups
        Add-MIUserToGroups `
    -UserId $Result.ObjectId `
    -Groups $RequiredGroups

# Get the administrative unit for the employee based on the mappings
$AdministrativeUnit = Get-MIAdministrativeUnit `
    -Employee $Employee `
    -Mappings $AUMappings

    #if administrative unit is defined, add user to administrative unit
if ($AdministrativeUnit) {
 
    #add user to administrative unit
    Add-MIUserToAdministrativeUnit `
        -UserId $Result.ObjectId `
        -AdministrativeUnit $AdministrativeUnit

    $Result.AdministrativeUnit = $AdministrativeUnit
    $Result.AUAssigned = $true
}

# Assign manager
$ManagerAssigned = Set-MIUserManager `
    -UserId $Result.ObjectId `
    -Employee $Employee `
    -Mappings $ManagerMappings

$Result.ManagerAssigned = $ManagerAssigned

if ($ManagerAssigned) {
    $Result.Manager = $ManagerMappings.Departments.$($Employee.Department)
}

# ========================================
# LICENSE ASSIGNMENT
# ========================================

$RequiredLicense = Get-MIRequiredLicense `
    -Employee $Employee `
    -Mappings $LicenseMappings

if ($RequiredLicense) {

    Write-Host ""
    Write-Host "========================================"
    Write-Host " LICENSE ASSIGNMENT"
    Write-Host "========================================"

    Write-Host "Employee : $($Employee.FirstName) $($Employee.LastName)"
    Write-Host "License  : $RequiredLicense"

    $LicenseResult = Set-MIUserLicense `
        -UserId $Result.ObjectId `
        -SkuPartNumber $RequiredLicense

    $Result.License = $RequiredLicense
    $Result.LicenseAssigned = $LicenseResult.Success
    $Result.LicenseStatus = $LicenseResult.Status

}

# ========================================
# RBAC ASSIGNMENT
# ========================================

$RequiredRole = Get-MIRequiredRBACRole `
    -Employee $Employee `
    -Mappings $RBACMappings

if ($RequiredRole) {

    Write-Host ""
    Write-Host "========================================"
    Write-Host " RBAC ASSIGNMENT"
    Write-Host "========================================"

    Write-Host "Employee : $($Employee.FirstName) $($Employee.LastName)"
    Write-Host "Role     : $RequiredRole"

    $RBACResult = Update-MIUserRBAC `
    -ObjectId $Result.ObjectId `
    -RoleName $RequiredRole

    $Result.Role = $RequiredRole
    $Result.RoleAssigned = $RBACResult.Success

}

        # Populate report fields
        $Result.DepartmentGroup = ($RequiredGroups | Where-Object {$_ -ne "All Company"}) -join ", "
        $Result.CompanyGroup = "All Company"

    }

    $Results.Add($Result)

}


# Provisioning Summary
$EndTime = Get-Date
$Duration = [math]::Round(($EndTime - $StartTime).TotalSeconds, 2)

$Created = ($Results | Where-Object Status -eq $ProvisioningStatus.Created).Count
$Skipped = ($Results | Where-Object Status -eq $ProvisioningStatus.Skipped).Count
$Failed = ($Results | Where-Object Status -eq $ProvisioningStatus.Failed).Count
$Total = $Results.Count


# Enterprise provisioning treats both Created and Skipped
# as successful processing outcomes.
#

$Successful = $Created + $Skipped

$SuccessRate = if ($Total -gt 0) {

    [math]::Round(($Successful / $Total) * 100,2)

}
else {

    0

}

Write-Host ""
Write-Host "========================================"
Write-Host " Provisioning Summary"
Write-Host "========================================"
Write-Host "Run ID.................. $RunId"
Write-Host "Total Records........... $Total"
Write-Host "Created................ $Created"
Write-Host "Skipped................ $Skipped"
Write-Host "Failed................. $Failed"
Write-Host "Duration............... $Duration sec"
Write-Host "Success Rate........... $SuccessRate%"
Write-Host "========================================"


# Format table for console output
$Results | Format-List *

$Results |
Sort-Object EmployeeID |
Format-Table `
EmployeeID,
DisplayName,
Department,
Status,
DepartmentGroup,
CompanyGroup,
AdministrativeUnit,
Manager,
License,
LicenseStatus,
Role,
RoleAssigned,
TemporaryPassword -AutoSize

$TimeStamp = Get-Date -Format "yyyyMMdd-HHmmss"
$ReportDir = Join-Path $RepoRoot "01-Enterprise-Identity-Platform\automation\reports"

if (-not (Test-Path $ReportDir)) {
    New-Item -ItemType Directory -Path $ReportDir -Force | Out-Null
}

$ReportPath = Join-Path $ReportDir "Provisioning-$TimeStamp.csv"

$Results | Export-Csv $ReportPath -NoTypeInformation

Write-Host ""
Write-Host "========================================"
Write-Host " Report Generated"
Write-Host "========================================"
Write-Host $ReportPath -ForegroundColor Green
Write-Host "========================================"
