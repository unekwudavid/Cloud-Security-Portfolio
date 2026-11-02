<#
.SYNOPSIS
Backfills Employee IDs for existing Microsoft Entra users.

.DESCRIPTION
Matches HR records to Microsoft Entra users using
UserPrincipalName and populates missing EmployeeId values.

AUTHOR
David Adama

VERSION
2.0
#>

param(

    [switch]$Live,

    [int]$Limit = 999

)

# ============================================================
# Load Required Modules
# ============================================================

$ModuleRoot = Join-Path $PSScriptRoot "..\modules"

Import-Module "$ModuleRoot\MI.Logging.psm1" -Force
Import-Module "$ModuleRoot\MI.Provisioning.psm1" -Force
Import-Module "$ModuleRoot\MI.Reporting.psm1" -Force

# ============================================================
# Run Metadata
# ============================================================

$RunId = (New-Guid).Guid
$StartTime = Get-Date

# ============================================================
# Project Paths
# ============================================================

$ScriptDir = Split-Path -Parent $PSCommandPath
$ProjectRoot = Split-Path -Parent (Split-Path -Parent $ScriptDir)

$ConfigPath = Join-Path `
    $ProjectRoot `
    "automation\configuration\tenant-config.psd1"

$CsvPath = Join-Path `
    $ProjectRoot `
    "HR\source\pilot-employees.csv"

if (-not (Test-Path $ConfigPath)) {
    throw "Configuration file not found: $ConfigPath"
}

$Config = Import-PowerShellDataFile $ConfigPath
if ([string]::IsNullOrWhiteSpace($Config.TenantDomain)) {
    throw "TenantDomain is not defined in configuration: $ConfigPath"
}

if (!(Test-Path $CsvPath)) {

    throw "HR source file not found: $CsvPath"

}

$Employees = Import-Csv $CsvPath

$Results = [System.Collections.Generic.List[object]]::new()

# Verify Graph access for both preview reads and live updates.
try {
    $Context = Get-MgContext -ErrorAction Stop
    if (-not $Context -or -not $Context.Account -or -not $Context.TenantId) {
        throw "Microsoft Graph context is incomplete."
    }
}
catch {
    throw "Connect to Microsoft Graph before running Employee ID backfill: $($_.Exception.Message)"
}

# ============================================================
# Preview Mode
# ============================================================

if (-not $Live)
{

    Write-Host ""
    Write-Host "========================================"
    Write-Host " PREVIEW MODE"
    Write-Host "========================================"
    Write-Host ""
    Write-Host "No Employee IDs will be updated."
    Write-Host ""

    foreach ($Employee in ($Employees | Select-Object -First $Limit)) {
        $UPN = "$($Employee.FirstName).$($Employee.LastName)".ToLower() +
            "@$($Config.TenantDomain)"
        $User = $null
        $UsersWithEmployeeId = @()

        Write-Host ""
        Write-Host "Employee: $($Employee.FirstName) $($Employee.LastName) ($($Employee.EmployeeID))" -ForegroundColor Cyan
        Write-Host "Target UPN: $UPN"

        try {
            $UsersByUPN = @(
                Get-MgUser `
                    -Filter "userPrincipalName eq '$UPN'" `
                    -Property Id,DisplayName,UserPrincipalName,EmployeeId,Department,JobTitle `
                    -ErrorAction Stop
            )

            $UsersWithEmployeeId = @(
                Get-MgUser `
                    -Filter "employeeId eq '$($Employee.EmployeeID)'" `
                    -Property Id,DisplayName,UserPrincipalName,EmployeeId `
                    -ErrorAction Stop
            )
        }
        catch {
            $Status = "Lookup Failed"
            $Reason = $_.Exception.Message
            Write-Host "Directory lookup: FAILED - $Reason" -ForegroundColor Red
            Write-Host "Planned outcome : Cannot determine whether backfill is safe."
            $Results.Add([PSCustomObject]@{
                EmployeeID = $Employee.EmployeeID
                UserPrincipalName = $UPN
                ExistingEmployeeID = $null
                Status = $Status
                Reason = $Reason
            })
            continue
        }

        $User = $UsersByUPN | Select-Object -First 1
        if ($UsersByUPN.Count -gt 1) {
            $Status = "UPN Conflict"
            Write-Host "UPN conflict: $($UsersByUPN.Count) accounts matched." -ForegroundColor Red
        }
        elseif ($UsersWithEmployeeId.Count -gt 0 -and @($UsersWithEmployeeId | Where-Object { $_.Id -ne $User.Id }).Count -gt 0) {
            $Status = "Employee ID Conflict"
            Write-Host "Employee ID '$($Employee.EmployeeID)' is already assigned to another account:" -ForegroundColor Red
            $UsersWithEmployeeId |
                Where-Object { $_.Id -ne $User.Id } |
                ForEach-Object { Write-Host "  $($_.DisplayName) <$($_.UserPrincipalName)> [$($_.Id)]" }
        }
        elseif (-not $User) {
            $Status = "User Not Found"
            Write-Host "No account matched the target UPN."
            if ($UsersWithEmployeeId.Count -gt 0) {
                $Status = "Employee ID Conflict"
                Write-Host "The Employee ID is already assigned to:" -ForegroundColor Red
                $UsersWithEmployeeId |
                    ForEach-Object { Write-Host "  $($_.DisplayName) <$($_.UserPrincipalName)> [$($_.Id)]" }
            }
        }
        elseif ([string]::IsNullOrWhiteSpace($User.EmployeeId)) {
            $Status = "Would Backfill"
            Write-Host "Matched account : $($User.DisplayName) <$($User.UserPrincipalName)>"
            Write-Host "Object ID       : $($User.Id)"
            Write-Host "Current Employee ID: <blank>"
            Write-Host "Planned Employee ID: $($Employee.EmployeeID)"
            Write-Host "Planned outcome : Backfill Employee ID (no write performed)." -ForegroundColor Yellow
        }
        elseif ($User.EmployeeId -eq $Employee.EmployeeID) {
            $Status = "Already Assigned"
            Write-Host "Matched account : $($User.DisplayName) <$($User.UserPrincipalName)>"
            Write-Host "Object ID       : $($User.Id)"
            Write-Host "Current Employee ID: $($User.EmployeeId)"
            Write-Host "Assignment check: Already assigned and matches the HR record." -ForegroundColor Green
            Write-Host "Planned outcome : No change."
        }
        else {
            $Status = "Employee ID Mismatch"
            Write-Host "Matched account : $($User.DisplayName) <$($User.UserPrincipalName)>"
            Write-Host "Object ID       : $($User.Id)"
            Write-Host "Current Employee ID: $($User.EmployeeId)"
            Write-Host "HR Employee ID     : $($Employee.EmployeeID)"
            Write-Host "Planned outcome : Do not overwrite an existing Employee ID; investigate the mismatch." -ForegroundColor Red
        }

        if ($User) {
            Write-Host "Department      : $($User.Department)"
            Write-Host "Job title       : $($User.JobTitle)"
        }

        $Results.Add([PSCustomObject]@{
            EmployeeID = $Employee.EmployeeID
            UserPrincipalName = $UPN
            ExistingEmployeeID = if ($User) { $User.EmployeeId } else { $null }
            Status = $Status
            Reason = $null
        })
    }

    Write-Host ""
    Write-Host "Preview outcome summary"
    Write-Host "-----------------------"
    $PreviewSummary = $Results |
        Format-Table EmployeeID, UserPrincipalName, ExistingEmployeeID, Status -AutoSize |
        Out-String -Width 200
    Write-Host $PreviewSummary
    Write-Host "Preview only: no Employee IDs were changed."
    Write-Host "Run with -Live to execute."
    return

}

# ============================================================
# Begin Processing
# ============================================================

foreach($Employee in ($Employees | Select-Object -First $Limit))
{

    $UPN = "$($Employee.FirstName).$($Employee.LastName)".ToLower() +
           "@$($Config.TenantDomain)"

    Write-MILog "Processing $UPN" "INFO"

    try {

        $User = Get-MgUser `
            -Filter "userPrincipalName eq '$UPN'" `
            -Property Id,DisplayName,EmployeeId `
            -ErrorAction Stop

    }
    catch {

        Write-MILog $_.Exception.Message "ERROR"

        continue

    }

    if(!$User)
    {

        Write-MILog "User not found." "WARN"

        $Results.Add([PSCustomObject]@{

            EmployeeID = $Employee.EmployeeID
            UserPrincipalName = $UPN
            Status = "User Not Found"

        })

        continue

    }

    $UsersWithEmployeeId = @(
        Get-MgUser `
            -Filter "employeeId eq '$($Employee.EmployeeID)'" `
            -Property Id,DisplayName,UserPrincipalName,EmployeeId `
            -ErrorAction Stop
    )
    $EmployeeIdOwner = $UsersWithEmployeeId |
        Where-Object { $_.Id -ne $User.Id } |
        Select-Object -First 1

    if ($EmployeeIdOwner) {
        Write-MILog "Employee ID '$($Employee.EmployeeID)' is already assigned to another user: $($EmployeeIdOwner.UserPrincipalName)" "ERROR"
        $Results.Add([PSCustomObject]@{
            EmployeeID = $Employee.EmployeeID
            UserPrincipalName = $UPN
            ExistingEmployeeID = $User.EmployeeId
            Status = "Employee ID Conflict"
        })
        continue
    }

    if($User.EmployeeId)
    {

        $Status = if ($User.EmployeeId -eq $Employee.EmployeeID) {
            "Already Assigned"
        }
        else {
            "Employee ID Mismatch"
        }

        Write-MILog "EmployeeId already assigned to '$($User.EmployeeId)'; expected '$($Employee.EmployeeID)'." "WARN"

        $Results.Add([PSCustomObject]@{

            EmployeeID = $Employee.EmployeeID
            UserPrincipalName = $UPN
            ExistingEmployeeID = $User.EmployeeId
            Status = $Status

        })

        continue

    }

    try {

        Update-MgUser `
            -UserId $User.Id `
            -EmployeeId $Employee.EmployeeID `
            -ErrorAction Stop

        Write-MILog "EmployeeId assigned successfully." "SUCCESS"

        $Results.Add([PSCustomObject]@{

            EmployeeID = $Employee.EmployeeID
            UserPrincipalName = $UPN
            Status = "Updated"

        })

    }
    catch {

        Write-MILog $_.Exception.Message "ERROR"

        $Results.Add([PSCustomObject]@{

            EmployeeID = $Employee.EmployeeID
            UserPrincipalName = $UPN
            Status = "Failed"

        })

    }

}

# ============================================================
# Summary
# ============================================================

$EndTime = Get-Date
$Duration = [math]::Round(($EndTime-$StartTime).TotalSeconds,2)

$Updated = ($Results | Where-Object Status -eq "Updated").Count
$Already = ($Results | Where-Object Status -eq "Already Assigned").Count
$Mismatched = ($Results | Where-Object Status -eq "Employee ID Mismatch").Count
$Conflicts = ($Results | Where-Object Status -eq "Employee ID Conflict").Count
$Missing = ($Results | Where-Object Status -eq "User Not Found").Count
$Failed = ($Results | Where-Object Status -eq "Failed").Count

Write-Host ""
Write-Host "========================================"
Write-Host " EMPLOYEE ID BACKFILL SUMMARY"
Write-Host "========================================"
Write-Host "Run ID............... $RunId"
Write-Host "Updated.............. $Updated"
Write-Host "Already Assigned..... $Already"
Write-Host "ID Mismatches........ $Mismatched"
Write-Host "ID Conflicts......... $Conflicts"
Write-Host "User Not Found....... $Missing"
Write-Host "Failed............... $Failed"
Write-Host "Duration............. $Duration sec"
Write-Host "========================================"

$Results |
Sort-Object EmployeeID |
Format-Table -AutoSize

# ============================================================
# Export Report
# ============================================================

$TimeStamp = Get-Date -Format "yyyyMMdd-HHmmss"

$ReportDir = Join-Path `
    $ProjectRoot `
    "automation\reports"

if(!(Test-Path $ReportDir))
{

    New-Item `
        -ItemType Directory `
        -Path $ReportDir `
        -Force | Out-Null

}

$ReportPath = Join-Path `
    $ReportDir `
    "EmployeeIdBackfill-$TimeStamp.csv"

$Results | Export-Csv `
    $ReportPath `
    -NoTypeInformation

Write-Host ""
Write-Host "========================================"
Write-Host " Report Generated"
Write-Host "========================================"
Write-Host $ReportPath -ForegroundColor Green
Write-Host "========================================"