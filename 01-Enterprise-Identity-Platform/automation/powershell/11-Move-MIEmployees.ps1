<#
.SYNOPSIS
Enterprise Identity Lifecycle - Mover Workflow

.DESCRIPTION
Processes employee transfers, promotions,
department changes and location changes.

AUTHOR
David Adama

VERSION
1.0
#>

param(

    [switch]$Live,

    [int]$Limit = 10

)
# ======================================================
# Load Modules
# ======================================================

$ModuleRoot = Join-Path $PSScriptRoot "..\modules"

# Project directory
$ProjectRoot = Resolve-Path (Join-Path $PSScriptRoot "..\..")
$ProjectRoot = $ProjectRoot.Path

$CsvPath = Join-Path $ProjectRoot "HR\source\mover-employees.csv"

Import-Module "$ModuleRoot\MI.Logging.psm1" -Force
Import-Module "$ModuleRoot\MI.Movers.psm1" -Force
Import-Module "$ModuleRoot\MI.Groups.psm1" -Force
Import-Module "$ModuleRoot\MI.AdministrativeUnits.psm1" -Force
Import-Module "$ModuleRoot\MI.Managers.psm1" -Force
Import-Module "$ModuleRoot\MI.Licensing.psm1" -Force
Import-Module "$ModuleRoot\MI.RBAC_Automation.psm1" -Force
Import-Module "$ModuleRoot\MI.Reporting.psm1" 

# load group mappings
$Mappings = Get-MIGroupMappings `
    -Path (Join-Path $PSScriptRoot "..\configuration\GroupMappings.json")

# load administrative unit mappings
$AUMappings = Get-MIAUMappings `
    -Path (Join-Path $PSScriptRoot "..\configuration\AdministrativeUnits.json")   
    
# load RBACMapping
$RBACMappings = Get-Content `
(
Join-Path $PSScriptRoot `
"..\configuration\RBACMappings.json"
) |
ConvertFrom-Json  
#load manager mappings
$ManagerMappings = Get-MIManagerMappings `
    -Path (Join-Path $PSScriptRoot "..\configuration\ManagerMappings.json")
#load license mappings
$LicenseMappings = Get-MILicenseMappings `
    -Path (Join-Path $PSScriptRoot "..\configuration\LicenseMappings.json")

$Employees = Import-Csv $CsvPath |
    Select-Object -First $Limit

# Store move results
$MoveResults = [System.Collections.Generic.List[object]]::new()    

Write-Host ""
Write-Host "========================================"
Write-Host " ENTERPRISE MOVER WORKFLOW"
Write-Host "========================================"

if(-not $Live)
{
    Write-Host ""
    Write-Host "========================================"
    Write-Host " PREVIEW MODE"
    Write-Host "========================================"
    Write-Host ""
    Write-Host "No changes will be applied."
    Write-Host "Run again with -Live."
    Write-Host ""
}
else
{
    Write-Host ""
    Write-Host "========================================"
    Write-Host " LIVE MODE"
    Write-Host "========================================"
    Write-Host ""
}

foreach($Employee in $Employees)
{
    try
{
Write-Host ""
Write-Host ("Processing Employee: {0} ({1})" -f $Employee.EmployeeID, "$($Employee.FirstName) $($Employee.LastName)")
Write-Host "--------------------------------------------"

# ======================================================
# Retrieve Current State
# ======================================================

$CurrentState = Get-MICurrentUserState `
    -EmployeeId $Employee.EmployeeID


# ======================================================
# Build Desired State
# ======================================================

$DesiredState = Get-MIDesiredUserState `
    -Employee $Employee

$DesiredState.AdministrativeUnit = Get-MIAdministrativeUnit `
    -Employee $DesiredState `
    -Mappings $AUMappings

# Resolve mapped target values once so preview, execution, and reporting agree.
$CurrentDepartment = if ([string]::IsNullOrWhiteSpace($CurrentState.Department)) { $Employee.OldDepartment } else { $CurrentState.Department }
$CurrentJobTitle = if ([string]::IsNullOrWhiteSpace($CurrentState.JobTitle)) { $Employee.OldJobTitle } else { $CurrentState.JobTitle }
$CurrentCountry = if ([string]::IsNullOrWhiteSpace($CurrentState.Country)) { $Employee.OldCountry } else { $CurrentState.Country }

$DesiredManagerUPN = $null
$DesiredDepartment = ($DesiredState.Department -as [string]).Trim()
foreach ($key in $ManagerMappings.Departments.PSObject.Properties.Name) {
    if ((($key -as [string]).Trim()).ToLower() -eq $DesiredDepartment.ToLower()) {
        $DesiredManagerUPN = $ManagerMappings.Departments.$key
        break
    }
}

$DesiredLicense = Get-MIRequiredLicense `
    -Employee $DesiredState `
    -Mappings $LicenseMappings

$DesiredRole = Get-MIRequiredRBACRole `
    -Employee $DesiredState `
    -Mappings $RBACMappings

# ======================================================
# move result object
# ======================================================
$MoveResult = [PSCustomObject]@{

    RunId = (New-Guid).Guid

    EmployeeId = $CurrentState.EmployeeId

    DisplayName = $CurrentState.DisplayName

    Timestamp = Get-Date

    Duration = $null

    # BEFORE

    DepartmentBefore = $CurrentDepartment
    JobTitleBefore   = $CurrentJobTitle
    CountryBefore    = $CurrentCountry

    # AFTER

    DepartmentAfter = $DesiredState.Department
    JobTitleAfter   = $DesiredState.JobTitle
    CountryAfter    = $DesiredState.Country

    # Manager

    ManagerBefore = $CurrentState.Manager
    ManagerAfter  = $DesiredManagerUPN

    # Administrative Unit

    AUBefore = $CurrentState.AdministrativeUnit
    AUAfter  = $DesiredState.AdministrativeUnit

    # License

    LicenseBefore = $CurrentState.License
    LicenseAfter  = $DesiredLicense

    # RBAC

    RoleBefore = $CurrentState.Role
    RoleAfter  = $DesiredRole

    ActionsExecuted = @()

    Status = "Running"

}
# ======================================================
# Compare
# ======================================================

$Changes = Compare-MIUserState `
    -CurrentState $CurrentState `
    -DesiredState $DesiredState

# ======================================================
# Generate Move Plan
# ======================================================

$MovePlan = New-MIMovePlan `
    -Changes $Changes

Write-Host ""
Write-Host "========================================"
Write-Host " MOVE PLAN"
Write-Host "========================================"

Write-Host ""
Write-Host "Current vs Desired"
Write-Host "------------------"
Write-Host ("Department      : {0} -> {1}" -f $CurrentDepartment, $DesiredState.Department)
Write-Host ("Job Title       : {0} -> {1}" -f $CurrentJobTitle, $DesiredState.JobTitle)
Write-Host ("Country         : {0} -> {1}" -f $CurrentCountry, $DesiredState.Country)
Write-Host ("Admin Unit      : {0} -> {1}" -f $CurrentState.AdministrativeUnit, $DesiredState.AdministrativeUnit)
Write-Host ("Manager         : {0} -> {1}" -f $(if ($CurrentState.Manager) { $CurrentState.Manager } else { "Not reported by Graph" }), $(if ($DesiredManagerUPN) { $DesiredManagerUPN } else { "No department mapping" }))
Write-Host ("License         : {0} -> {1}" -f $(if ($CurrentState.License) { $CurrentState.License } else { "Not reported by Graph" }), $(if ($DesiredLicense) { $DesiredLicense } else { "No department mapping" }))
Write-Host ("RBAC Role       : {0} -> {1}" -f $(if ($CurrentState.Role) { $CurrentState.Role } else { "Not reported by Graph" }), $(if ($DesiredRole) { $DesiredRole } else { "No role mapping" }))
Write-Host ""

if ($MovePlan.Tasks.Count -gt 0) {
    $MovePlan.Tasks |
        Select-Object Priority, Action, Property, Reason |
        Format-Table -Wrap -AutoSize
}
else {
    Write-Host "No changes required."
}

if (-not $Live) {
    continue
}

# ======================================================
# Execute Move Plan
# ======================================================

Write-Host ""
Write-Host "========================================"
Write-Host " EXECUTING MOVE PLAN"
Write-Host "========================================"

$ObjectId = $CurrentState.ObjectId

if ($ObjectId -is [System.Collections.IEnumerable] -and -not ($ObjectId -is [string])) {
    $ObjectIds = @($ObjectId)
    if ($ObjectIds.Count -eq 1) {
        $ObjectId = [string]$ObjectIds[0]
    }
    else {
        throw "Multiple object IDs found for employee '$($Employee.EmployeeID)': $($ObjectIds -join ', ')"
    }
}
else {
    $ObjectId = [string]$ObjectId
}

$ObjectId = $ObjectId.Trim()

if ($ObjectId -match '\s') {
    throw "Invalid object ID value for employee '$($Employee.EmployeeID)': '$ObjectId'"
}

if ([string]::IsNullOrWhiteSpace($ObjectId)) {
    throw "Could not resolve an object ID for employee '$($Employee.EmployeeID)'."
}

if (-not [string]::IsNullOrWhiteSpace($ObjectId)) {
    foreach($Task in $MovePlan.Tasks)       
    {
      switch ($Task.Action)
    {

        "UpdateProfile" {

            if (
                $CurrentState.Department -eq $DesiredState.Department -and
                $CurrentState.JobTitle -eq $DesiredState.JobTitle -and
                $CurrentState.Country -eq $DesiredState.Country
            ) {
                $ActionResult = [PSCustomObject]@{ Status = 'No Change'; Reason = '' }
            }
            else {
                $ActionResult = Update-MIUserProfile `
                    -ObjectId $ObjectId `
                    -DesiredState $DesiredState
            }

            if (-not $ActionResult) {
                $ActionResult = [PSCustomObject]@{ Status = 'Failed'; Reason = 'Profile update returned no result.' }
            }

            $ReasonSuffix = if ($ActionResult.PSObject.Properties.Name -contains 'Reason' -and $ActionResult.Reason) {
                " : $($ActionResult.Reason)"
            }
            else {
                ""
            }

            $MoveResult.ActionsExecuted += (
                "Profile Updated - {0}{1}" -f $ActionResult.Status, $ReasonSuffix
            )

        }

    "UpdateGroups" {

        $DesiredGroups = Get-MIRequiredGroups `
            -Employee $DesiredState `
            -Mappings $Mappings

        $ManagedGroups = @($Mappings.Default)
        foreach ($DepartmentGroups in $Mappings.Departments.PSObject.Properties.Value) {
            $ManagedGroups += @($DepartmentGroups)
        }
        foreach ($RegionGroups in $Mappings.Regions.PSObject.Properties.Value) {
            $ManagedGroups += @($RegionGroups)
        }
        $ManagedGroups = @($ManagedGroups | Where-Object { -not [string]::IsNullOrWhiteSpace($_) } | Sort-Object -Unique)

        $ActionResult = Update-MIUserGroups `
            -ObjectId $ObjectId `
            -DesiredGroups $DesiredGroups `
            -ManagedGroups $ManagedGroups

        if (-not $ActionResult) {
            $ActionResult = [PSCustomObject]@{ Status = 'Failed'; Reason = 'Group reconciliation returned no result.' }
        }

        $GroupChanges = @()
        if ($ActionResult.Added.Count -gt 0) {
            $GroupChanges += "Added: $($ActionResult.Added -join ', ')"
        }
        if ($ActionResult.Removed.Count -gt 0) {
            $GroupChanges += "Removed: $($ActionResult.Removed -join ', ')"
        }
        if ($ActionResult.PSObject.Properties.Name -contains 'Reason' -and $ActionResult.Reason) {
            $GroupChanges += $ActionResult.Reason
        }
        $GroupChangeSuffix = if ($GroupChanges.Count -gt 0) {
            " : $($GroupChanges -join '; ')"
        }
        else {
            ""
        }

        $MoveResult.ActionsExecuted += (
            "Groups updated - {0}{1}" -f $ActionResult.Status, $GroupChangeSuffix
        )

    }

    "UpdateAdministrativeUnit" {

        $DesiredAU = $DesiredState.AdministrativeUnit
        if ([string]::IsNullOrWhiteSpace($DesiredAU)) {
            $ActionResult = [PSCustomObject]@{ Status = 'Skipped'; Reason = "No administrative unit mapping found for country '$($DesiredState.Country)'." }
        }
        else {
            $ActionResult = Update-MIAdministrativeUnit `
                -ObjectId $ObjectId `
                -DesiredAdministrativeUnit $DesiredAU
        }

        if (-not $ActionResult) {
            $ActionResult = [PSCustomObject]@{ Status = 'Failed'; Reason = 'Administrative Unit reconciliation returned no result.' }
        }

        $ReasonSuffix = if ($ActionResult.PSObject.Properties.Name -contains 'Reason' -and $ActionResult.Reason) {
            " : $($ActionResult.Reason)"
        }
        else {
            ""
        }

        $MoveResult.ActionsExecuted += (
            "Administrative Unit updated - {0}{1}" -f $ActionResult.Status, $ReasonSuffix
        )

    }

    "UpdateManager" {

        if ([string]::IsNullOrWhiteSpace($DesiredManagerUPN)) {
            $ActionResult = [PSCustomObject]@{ Status = 'Skipped'; Reason = "No manager mapping found for department '$DesiredDepartment'." }
            $MoveResult.ActionsExecuted += ("Manager update - {0} : {1}" -f $ActionResult.Status, $ActionResult.Reason)
            continue
        }

        $ActionResult = Update-MIUserManager `
            -ObjectId $ObjectId `
            -ManagerUPN $DesiredManagerUPN

        if (-not $ActionResult) {
            $ActionResult = [PSCustomObject]@{ Status = 'Failed'; Reason = 'Manager reconciliation returned no result.' }
        }

        $ReasonSuffix = if ($ActionResult.PSObject.Properties.Name -contains 'Reason' -and $ActionResult.Reason) {
            " : $($ActionResult.Reason)"
        }
        else {
            ""
        }

        $MoveResult.ActionsExecuted += (
            "Manager updated - {0}{1}" -f $ActionResult.Status, $ReasonSuffix
        )

    }

    "UpdateLicense" {

        if ([string]::IsNullOrWhiteSpace($DesiredLicense)) {
            $ActionResult = [PSCustomObject]@{ Status = 'Skipped'; Reason = "No license mapping found for department '$DesiredDepartment'." }
        }
        else {
            $ActionResult = Update-MIUserLicense `
                -ObjectId $ObjectId `
                -SkuPartNumber $DesiredLicense
        }

        if (-not $ActionResult) {
            $ActionResult = [PSCustomObject]@{ Status = 'Failed'; Reason = 'License reconciliation returned no result.' }
        }

        $ReasonSuffix = if ($ActionResult.PSObject.Properties.Name -contains 'Reason' -and $ActionResult.Reason) {
            " : $($ActionResult.Reason)"
        }
        else {
            ""
        }

        $MoveResult.ActionsExecuted += (
            "License updated - {0}{1}" -f $ActionResult.Status, $ReasonSuffix
        )

    }

    "UpdateRBAC" {

        if ($CurrentState.Role -eq $DesiredRole) {
            $ActionResult = [PSCustomObject]@{ Status = 'No Change'; Reason = '' }
        }
        else {
            $ActionResult = Update-MIUserRBAC `
                -ObjectId $ObjectId `
                -RoleName $DesiredRole
        }

        if (-not $ActionResult) {
            $ActionResult = [PSCustomObject]@{ Status = 'Failed'; Reason = 'RBAC reconciliation returned no result.' }
        }

        $ReasonSuffix = if ($ActionResult.PSObject.Properties.Name -contains 'Reason' -and $ActionResult.Reason) {
            " : $($ActionResult.Reason)"
        }
        else {
            ""
        }

        $MoveResult.ActionsExecuted += (
            "RBAC updated - {0}{1}" -f $ActionResult.Status, $ReasonSuffix
        )

    }
        }
    }
}
$MoveResult.Status = if (@($MoveResult.ActionsExecuted | Where-Object { $_ -match ' - Failed(?:\s|$)' }).Count -gt 0) {
    "Failed"
}
else {
    "Completed"
}

#move duration
$MoveResult.Duration =
(
Get-Date
) -
$MoveResult.Timestamp


#save move result
$MoveResults.Add($MoveResult)

    }
    catch
    {
        Write-MILog $_.Exception.Message "ERROR"

        $MoveResults.Add(
            [PSCustomObject]@{
                RunId             = (New-Guid).Guid
                EmployeeId        = $Employee.EmployeeID
                DisplayName       = "$($Employee.FirstName) $($Employee.LastName)"
                DepartmentBefore  = ""
                DepartmentAfter   = $Employee.Department
                JobTitleBefore    = ""
                JobTitleAfter     = $Employee.JobTitle
                CountryBefore     = ""
                CountryAfter      = $Employee.Country
                ManagerBefore     = ""
                ManagerAfter      = ""
                AUBefore          = ""
                AUAfter           = ""
                LicenseBefore     = ""
                LicenseAfter      = ""
                RoleBefore        = ""
                RoleAfter         = ""
                Status            = "Failed"
                Duration          = $null
                Timestamp         = Get-Date
                ActionsExecuted   = @("Workflow failed before action results were produced: $($_.Exception.Message)")
            }
        )
    }
}


if (-not $Live) {
    return
}

# ==========================================
# Export Move Report
# ==========================================

$ReportFolder = Join-Path $ProjectRoot "automation\reports\Moves"

if (Test-Path $ReportFolder)
{
    $reportItem = Get-Item $ReportFolder
    if (-not $reportItem.PSIsContainer)
    {
        Throw "Cannot create report directory '$ReportFolder' because a file already exists at that path. Rename or remove the file and rerun the script."
    }
}
else
{
    New-Item `
        -ItemType Directory `
        -Path $ReportFolder `
        -Force | Out-Null
}

$TimeStamp = Get-Date -Format "yyyyMMdd-HHmmss"

$ReportFile = Join-Path $ReportFolder "Move-$TimeStamp.csv"

Write-Host ""
Write-Host "ProjectRoot : $ProjectRoot"
Write-Host "ReportFolder: $ReportFolder"
Write-Host "ReportFile  : $ReportFile"
Write-Host ""

$MoveResults |
Select-Object `
RunId,
EmployeeId,
DisplayName,
DepartmentBefore,
DepartmentAfter,
JobTitleBefore,
JobTitleAfter,
CountryBefore,
CountryAfter,
ManagerBefore,
ManagerAfter,
AUBefore,
AUAfter,
LicenseBefore,
LicenseAfter,
RoleBefore,
RoleAfter,
Status,
Duration,
Timestamp,
@{
    Name = "ActionsExecuted"
    Expression = { $_.ActionsExecuted -join "; " }
} |
Export-Csv `
$ReportFile `
-NoTypeInformation

if ($MoveResults.Count -eq 1)
{
    $MoveResult = $MoveResults[0]

    Write-Host ""
    Write-Host "=========================================================" -ForegroundColor Cyan
    Write-Host "           ENTERPRISE MOVER EXECUTION COMPLETE" -ForegroundColor Cyan
    Write-Host "=========================================================" -ForegroundColor Cyan

    Write-Host ""
    Write-Host "Employee        : $($MoveResult.DisplayName)"
    Write-Host "Employee ID     : $($MoveResult.EmployeeId)"

    Write-Host ""
    Write-Host "Identity Changes"
    Write-Host "---------------------------------------------------------"

    Write-Host ("Department      : {0}  ->  {1}" -f `
        $MoveResult.DepartmentBefore,
        $MoveResult.DepartmentAfter)

    Write-Host ("Job Title       : {0}  ->  {1}" -f `
        $MoveResult.JobTitleBefore,
        $MoveResult.JobTitleAfter)

    Write-Host ("Country         : {0}  ->  {1}" -f `
        $MoveResult.CountryBefore,
        $MoveResult.CountryAfter)

    Write-Host ("Manager         : {0}  ->  {1}" -f `
        $MoveResult.ManagerBefore,
        $MoveResult.ManagerAfter)

    Write-Host ("Admin Unit      : {0}  ->  {1}" -f `
        $MoveResult.AUBefore,
        $MoveResult.AUAfter)

    Write-Host ("License         : {0}  ->  {1}" -f `
        $MoveResult.LicenseBefore,
        $MoveResult.LicenseAfter)

    Write-Host ("RBAC Role       : {0}  ->  {1}" -f `
        $MoveResult.RoleBefore,
        $MoveResult.RoleAfter)

    Write-Host ""
    Write-Host "Actions Executed"
    Write-Host "---------------------------------------------------------"

    foreach($Action in $MoveResult.ActionsExecuted)
    {
        Write-Host "✔ $Action" -ForegroundColor Green
    }

    Write-Host ""
    Write-Host ("Status          : {0}" -f $MoveResult.Status)
    Write-Host ("Duration        : {0}" -f $MoveResult.Duration)
    Write-Host ("Report          : {0}" -f $ReportFile)

    Write-Host ""
    Write-Host "=========================================================" -ForegroundColor Cyan
}
else
{
    Write-Host ""
    Write-Host "=========================================================" -ForegroundColor Cyan
    Write-Host "           ENTERPRISE MOVER EXECUTION COMPLETE" -ForegroundColor Cyan
    Write-Host "=========================================================" -ForegroundColor Cyan

    $MoveResults |
    Select-Object `
        EmployeeId,
        DisplayName,
        DepartmentBefore,
        DepartmentAfter,
        JobTitleBefore,
        JobTitleAfter,
        Status |
    Format-Table -AutoSize

    foreach ($MoveResult in $MoveResults) {
        Write-Host ""
        Write-Host ("Actions for {0} ({1})" -f $MoveResult.DisplayName, $MoveResult.EmployeeId)
        Write-Host "---------------------------------------------------------"
        foreach ($Action in $MoveResult.ActionsExecuted) {
            Write-Host " - $Action"
        }
    }

    Write-Host ""
    Write-Host "Report : $ReportFile" -ForegroundColor Green
}