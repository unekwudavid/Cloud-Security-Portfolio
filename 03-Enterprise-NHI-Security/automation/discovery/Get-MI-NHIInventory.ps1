
# ------------------------------------------------------------
# NHI Discovery Initialization
# ------------------------------------------------------------

$script:DiscoveryScriptRoot = $PSScriptRoot

function Write-MILog {

    param(
        [string]$Message,
        [string]$Level = "INFO"
    )

    $LogEntry = "[$((Get-Date).ToString('yyyy-MM-dd HH:mm:ss'))] [$Level] $Message"

    Write-Host $LogEntry

    if ($script:LogFile) {
        Add-Content -Path $script:LogFile -Value $LogEntry
    }
}

function Initialize-MINHIDiscovery {

    param(
        [string]$OutputPath = ".\reports\inventory"
    )

    $ErrorActionPreference = "Stop"

    try {

        $script:ProjectRoot = (
            Resolve-Path (
                Join-Path $script:DiscoveryScriptRoot "..\.."
            )
        ).Path

        if ([System.IO.Path]::IsPathRooted($OutputPath)) {
            $script:ReportDirectory = $OutputPath
        }
        else {
            $script:ReportDirectory = Join-Path $script:ProjectRoot $OutputPath
        }

        if (-not (Test-Path $script:ReportDirectory)) {

            New-Item `
                -ItemType Directory `
                -Path $script:ReportDirectory `
                -Force | Out-Null
        }

        $script:RunTimestamp = Get-Date -Format "yyyyMMdd-HHmmss"

        $script:ReadableTimestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"

        $script:InventoryPrefix = "MI-NHI-Inventory-$script:RunTimestamp"

        $script:LogFile = Join-Path `
            $script:ReportDirectory `
            "$script:InventoryPrefix.log"

        Write-MILog "Starting NHI discovery initialization."

        $Context = Get-MgContext

        if (-not $Context) {
            throw "No Microsoft Graph authentication context found."
        }

        if ($Context.TenantId -ne "64a45ec0-a795-47d4-aa98-c9b01414e298") {
            throw "Unexpected Microsoft Entra tenant."
        }

        if ($Context.ClientId -ne "36d07d29-e3cc-4417-91f2-ee9fdbccdff9") {
            throw "Unexpected Microsoft Graph client application."
        }

        Write-MILog "Graph authentication context validated."
        Write-MILog "Tenant ID: $($Context.TenantId)"
        Write-MILog "Client ID: $($Context.ClientId)"
        Write-MILog "Account: $($Context.Account)"
        Write-MILog "Initialization completed successfully."

        return $true
    }
    catch {

        Write-MILog "Initialization failed: $($_.Exception.Message)" "ERROR"

        throw
    }
}

# ------------------------------------------------------------
# Application Registration Discovery
# ------------------------------------------------------------

function Get-MIApplicationInventory {

    Write-MILog "Starting application registration discovery."

    try {
        $Applications = Get-MgApplication -All -Property @(
            "Id",
            "AppId",
            "DisplayName",
            "PublisherDomain",
            "SignInAudience",
            "CreatedDateTime",
            "RequiredResourceAccess",
            "PasswordCredentials",
            "KeyCredentials"
        )

        Write-MILog "Application registration discovery completed. Total: $($Applications.Count)"

        return $Applications
    }
    catch {
        Write-MILog "Application registration discovery failed: $($_.Exception.Message)" "ERROR"
        throw
    }
}


# ------------------------------------------------------------
# Service Principal Discovery
# ------------------------------------------------------------

function Get-MIServicePrincipalInventory {

    Write-MILog "Starting service principal discovery."

    try {
        $ServicePrincipals = Get-MgServicePrincipal -All -Property @(
            "Id",
            "AppId",
            "DisplayName",
            "ServicePrincipalType",
            "AccountEnabled",
            "AppOwnerOrganizationId",
            "PublisherName",
            "VerifiedPublisher",
            "AppRoleAssignmentRequired",
            "CreatedDateTime",
            "PasswordCredentials",
            "KeyCredentials",
            "AppRoles",
            "Oauth2PermissionScopes"
        )

        Write-MILog "Service principal discovery completed. Total: $($ServicePrincipals.Count)"

        return $ServicePrincipals
    }
    catch {
        Write-MILog "Service principal discovery failed: $($_.Exception.Message)" "ERROR"
        throw
    }
}


# ------------------------------------------------------------
# Identity Ownership Discovery
# ------------------------------------------------------------


function Get-MIIdentityOwners {

    param(
        [Parameter(Mandatory)]
        [string]$ObjectId,

        [Parameter(Mandatory)]
        [ValidateSet("Application", "ServicePrincipal")]
        [string]$IdentityType
    )

    try {
        # Retrieve owner relationships
        if ($IdentityType -eq "Application") {
            $Owners = Get-MgApplicationOwner `
                -ApplicationId $ObjectId `
                -All `
                -ErrorAction Stop
        }
        else {
            $Owners = Get-MgServicePrincipalOwner `
                -ServicePrincipalId $ObjectId `
                -All `
                -ErrorAction Stop
        }

        $OwnerDetails = foreach ($Owner in $Owners) {

            $OwnerType = $Owner.AdditionalProperties.'@odata.type'
            $OwnerName = $Owner.AdditionalProperties.displayName
            $OwnerUPN = $Owner.AdditionalProperties.userPrincipalName
            $ResolutionStatus = "ResolvedFromOwnerRelationship"
            $ResolutionError = $null

            # Explicitly resolve user profile details
            if ($OwnerType -eq "#microsoft.graph.user") {

                try {
                    $UserProfile = Get-MgUser `
                        -UserId $Owner.Id `
                        -Property Id,DisplayName,UserPrincipalName `
                        -ErrorAction Stop

                    $OwnerName = $UserProfile.DisplayName
                    $OwnerUPN = $UserProfile.UserPrincipalName
                    $ResolutionStatus = "Resolved"
                }
                catch {
                    $ResolutionStatus = "ProfileResolutionFailed"
                    $ResolutionError = $_.Exception.Message

                    Write-MILog "User owner profile resolution failed for $($Owner.Id): $ResolutionError" "WARN"
                }
            }
            elseif ($OwnerType -eq "#microsoft.graph.servicePrincipal") {

                $ResolutionStatus = if ($OwnerName) {
                    "ResolvedFromOwnerRelationship"
                }
                else {
                    "OwnerTypeIdentified"
                }
            }
            else {
                $ResolutionStatus = "UnsupportedOrUnknownOwnerType"
            }

            [PSCustomObject]@{
                IdentityType      = $IdentityType
                ObjectId          = $ObjectId
                OwnerId           = $Owner.Id
                OwnerType         = $OwnerType
                OwnerName         = $OwnerName
                OwnerUPN          = $OwnerUPN
                ResolutionStatus  = $ResolutionStatus
                ResolutionError   = $ResolutionError
            }
        }

        return @($OwnerDetails)
    }
    catch {
        Write-MILog "Owner discovery failed for $IdentityType $ObjectId : $($_.Exception.Message)" "ERROR"
        throw
    }
}


# ------------------------------------------------------------
# Credential Metadata Analysis
# ------------------------------------------------------------

function Get-MICredentialMetadata {

    param(
        [Parameter(Mandatory)]
        [string]$ObjectId,

        [Parameter(Mandatory)]
        [string]$IdentityName,

        [Parameter(Mandatory)]
        [ValidateSet("Application", "ServicePrincipal")]
        [string]$IdentityType,

        [object[]]$PasswordCredentials = @(),

        [object[]]$KeyCredentials = @()
    )

    $CredentialResults = @()

    foreach ($Credential in $PasswordCredentials) {

      $DaysUntilExpiry = if ($null -ne $Credential.EndDateTime) {
            [math]::Floor(
                ($Credential.EndDateTime.ToUniversalTime() - [datetime]::UtcNow).TotalDays
            )
        } else {
            $null
        }

        $CredentialResults += [PSCustomObject]@{
            IdentityType    = $IdentityType
            IdentityName    = $IdentityName
            ObjectId        = $ObjectId
            CredentialType  = "Password"
            CredentialId    = $Credential.KeyId
            DisplayName     = $Credential.DisplayName
            StartDateTime   = $Credential.StartDateTime
            EndDateTime     = $Credential.EndDateTime
            DaysUntilExpiry = $DaysUntilExpiry
            ExpiryStatus    = if ($null -eq $DaysUntilExpiry) {
                "Unknown"
            } elseif ($DaysUntilExpiry -lt 0) {
                "Expired"
            } elseif ($DaysUntilExpiry -le 30) {
                "ExpiringWithin30Days"
            } else {
                "Valid"
            }
        }
    }

    foreach ($Credential in $KeyCredentials) {

       $DaysUntilExpiry = if ($null -ne $Credential.EndDateTime) {
    [math]::Floor(
        ($Credential.EndDateTime.ToUniversalTime() - [datetime]::UtcNow).TotalDays
    )
    } else {
        $null
    }

        $CredentialResults += [PSCustomObject]@{
            IdentityType    = $IdentityType
            IdentityName    = $IdentityName
            ObjectId        = $ObjectId
            CredentialType  = "CertificateOrKey"
            CredentialId    = $Credential.KeyId
            DisplayName     = $Credential.DisplayName
            StartDateTime   = $Credential.StartDateTime
            EndDateTime     = $Credential.EndDateTime
            DaysUntilExpiry = $DaysUntilExpiry
            ExpiryStatus    = if ($null -eq $DaysUntilExpiry) {
                "Unknown"
            } elseif ($DaysUntilExpiry -lt 0) {
                "Expired"
            } elseif ($DaysUntilExpiry -le 30) {
                "ExpiringWithin30Days"
            } else {
                "Valid"
            }
        }
    }

    return $CredentialResults
}



# ------------------------------------------------------------
# Application API Permission Discovery
# ------------------------------------------------------------

function Get-MIApplicationPermissionInventory {

    param(
        [Parameter(Mandatory)]
        [object]$Application
    )

    $PermissionResults = @()

    try {
        foreach ($Resource in $Application.RequiredResourceAccess) {

            foreach ($Permission in $Resource.ResourceAccess) {

                $PermissionResults += [PSCustomObject]@{
                    ApplicationName = $Application.DisplayName
                    ApplicationId   = $Application.AppId
                    ObjectId        = $Application.Id
                    ResourceAppId   = $Resource.ResourceAppId
                    PermissionId    = $Permission.Id
                    PermissionType  = $Permission.Type
                }
            }
        }

        return $PermissionResults
    }
    catch {
        Write-MILog "Permission discovery failed for application $($Application.DisplayName): $($_.Exception.Message)" "ERROR"
        throw
    }
}


# ------------------------------------------------------------
# Granted Application Permission Discovery
# ------------------------------------------------------------

function Get-MIGrantedApplicationPermissionInventory {

    param(
        [Parameter(Mandatory)]
        [string]$ServicePrincipalObjectId,

        [Parameter(Mandatory)]
        [string]$ServicePrincipalName
    )

    Write-MILog "Checking granted application permissions for $ServicePrincipalName."

    try {
        $Assignments = Get-MgServicePrincipalAppRoleAssignment `
            -ServicePrincipalId $ServicePrincipalObjectId `
            -All

        $PermissionResults = foreach ($Assignment in $Assignments) {

            [PSCustomObject]@{
                ServicePrincipalName = $ServicePrincipalName
                ServicePrincipalId   = $ServicePrincipalObjectId
                AssignmentId         = $Assignment.Id
                PrincipalId          = $Assignment.PrincipalId
                ResourceId           = $Assignment.ResourceId
                AppRoleId            = $Assignment.AppRoleId
                CreatedDateTime      = $Assignment.CreatedDateTime
                PermissionType       = "Application"
            }
        }

        Write-MILog "Granted application permission discovery completed for $ServicePrincipalName. Total: $(@($PermissionResults).Count)"

        return @($PermissionResults)
    }
    catch {
        Write-MILog "Granted permission discovery failed for $ServicePrincipalName : $($_.Exception.Message)" "ERROR"
        throw
    }
}


# ------------------------------------------------------------
# Delegated OAuth2 Permission Grant Discovery
# ------------------------------------------------------------

function Get-MIDelegatedPermissionGrantInventory {

    param(
        [Parameter(Mandatory)]
        [string]$ServicePrincipalObjectId,

        [Parameter(Mandatory)]
        [string]$ServicePrincipalName
    )

    Write-MILog "Checking delegated permission grants for $ServicePrincipalName."

    try {
        $Grants = Get-MgOauth2PermissionGrant `
            -Filter "clientId eq '$ServicePrincipalObjectId'" `
            -All

        $PermissionResults = foreach ($Grant in $Grants) {

            [PSCustomObject]@{
                ServicePrincipalName = $ServicePrincipalName
                ServicePrincipalId   = $ServicePrincipalObjectId
                GrantId              = $Grant.Id
                ConsentType          = $Grant.ConsentType
                PrincipalId          = $Grant.PrincipalId
                ResourceId           = $Grant.ResourceId
                GrantedScopes        = $Grant.Scope
                StartTime            = $Grant.StartTime
                ExpiryTime           = $Grant.ExpiryTime
                PermissionType       = "Delegated"
            }
        }

        Write-MILog "Delegated permission discovery completed for $ServicePrincipalName. Total: $(@($PermissionResults).Count)"

        return @($PermissionResults)
    }
    catch {
        Write-MILog "Delegated permission discovery failed for $ServicePrincipalName : $($_.Exception.Message)" "ERROR"
        throw
    }
}



# ------------------------------------------------------------
# NHI Risk Indicator Analysis
# ------------------------------------------------------------

function Get-MINHIRiskIndicators {

    param(
        [Parameter(Mandatory)]
        [object]$Identity,

        [Parameter(Mandatory)]
        [string]$IdentityType,

        [int]$OwnerCount = 0,

        [object[]]$CredentialMetadata = @()
    )

    $Findings = @()

    # Ownership governance review
    if ($OwnerCount -eq 0) {

        $Findings += [PSCustomObject]@{
            IdentityName = $Identity.DisplayName
            IdentityId   = $Identity.Id
            IdentityType = $IdentityType
            Indicator    = "NoAssignedOwner"
            Category     = "OwnershipGovernance"
            Severity     = "Review"
            Description  = "No assigned owner was discovered."
        }
    }

    # Credential lifecycle review
    foreach ($Credential in $CredentialMetadata) {

        if ($Credential.ExpiryStatus -eq "Expired") {

            $Findings += [PSCustomObject]@{
                IdentityName = $Identity.DisplayName
                IdentityId   = $Identity.Id
                IdentityType = $IdentityType
                Indicator    = "ExpiredCredential"
                Category     = "CredentialLifecycle"
                Severity     = "High"
                Description  = "A registered credential has expired."
            }
        }
        elseif ($Credential.ExpiryStatus -eq "ExpiringWithin30Days") {

            $Findings += [PSCustomObject]@{
                IdentityName = $Identity.DisplayName
                IdentityId   = $Identity.Id
                IdentityType = $IdentityType
                Indicator    = "CredentialExpiringWithin30Days"
                Category     = "CredentialLifecycle"
                Severity     = "Review"
                Description  = "A registered credential expires within 30 days."
            }
        }
    }

    # Disabled identity review
    if (
        $IdentityType -eq "ServicePrincipal" -and
        $Identity.AccountEnabled -eq $false
    ) {

        $Findings += [PSCustomObject]@{
            IdentityName = $Identity.DisplayName
            IdentityId   = $Identity.Id
            IdentityType = $IdentityType
            Indicator    = "DisabledServicePrincipal"
            Category     = "IdentityStatus"
            Severity     = "Informational"
            Description  = "The service principal is disabled and may require lifecycle review."
        }
    }

    return @($Findings)
}


# ------------------------------------------------------------
# API Permission Name Resolution
# ------------------------------------------------------------

function Resolve-MIAPIPermission {

    param(
        [Parameter(Mandatory)]
        [object]$PermissionRecord,

        [Parameter(Mandatory)]
        [object[]]$ServicePrincipals
    )

    $Resource = $ServicePrincipals |
        Where-Object {
            $_.AppId -eq $PermissionRecord.ResourceAppId
        } |
        Select-Object -First 1

    $PermissionName = $null

    if ($Resource) {

        if ($PermissionRecord.PermissionType -eq "Role") {

            $ResolvedPermission = $Resource.AppRoles |
                Where-Object {
                    $_.Id -eq $PermissionRecord.PermissionId
                } |
                Select-Object -First 1

            $PermissionName = $ResolvedPermission.Value
        }
        elseif ($PermissionRecord.PermissionType -eq "Scope") {

            $ResolvedPermission = $Resource.Oauth2PermissionScopes |
                Where-Object {
                    $_.Id -eq $PermissionRecord.PermissionId
                } |
                Select-Object -First 1

            $PermissionName = $ResolvedPermission.Value
        }
    }

    if (-not $PermissionName) {
        $PermissionName = "Unresolved"
    }

    [PSCustomObject]@{
        ApplicationName = $PermissionRecord.ApplicationName
        ApplicationId   = $PermissionRecord.ApplicationId
        ResourceAppId   = $PermissionRecord.ResourceAppId
        PermissionId    = $PermissionRecord.PermissionId
        PermissionType  = $PermissionRecord.PermissionType
        PermissionName  = $PermissionName
        ResourceName    = if ($Resource) {
            $Resource.DisplayName
        } else {
            "Resource service principal not found"
        }
    }
}


# ------------------------------------------------------------
# Granted Application Permission Name Resolution
# ------------------------------------------------------------

function Resolve-MIGrantedApplicationPermission {

    param(
        [Parameter(Mandatory)]
        [object]$Assignment,

        [Parameter(Mandatory)]
        [object[]]$ServicePrincipals
    )

    $Resource = $ServicePrincipals |
        Where-Object {
            $_.Id -eq $Assignment.ResourceId
        } |
        Select-Object -First 1

    $PermissionName = $null

    if ($Resource) {

        $ResolvedPermission = $Resource.AppRoles |
            Where-Object {
                $_.Id -eq $Assignment.AppRoleId
            } |
            Select-Object -First 1

        $PermissionName = $ResolvedPermission.Value
    }

    if (-not $PermissionName) {
        $PermissionName = "Unresolved"
    }

    [PSCustomObject]@{
        ServicePrincipalName = $Assignment.ServicePrincipalName
        ServicePrincipalId   = $Assignment.ServicePrincipalId
        AssignmentId         = $Assignment.AssignmentId
        ResourceId           = $Assignment.ResourceId
        ResourceName         = if ($Resource) {
            $Resource.DisplayName
        } else {
            "Resource service principal not found"
        }
        AppRoleId            = $Assignment.AppRoleId
        PermissionName       = $PermissionName
        PermissionType       = "Application"
        CreatedDateTime      = $Assignment.CreatedDateTime
    }
}



# ------------------------------------------------------------
# Delegated Permission Name Resolution
# ------------------------------------------------------------

function Resolve-MIDelegatedPermission {

    param(
        [Parameter(Mandatory)]
        [object]$Grant,

        [Parameter(Mandatory)]
        [object[]]$ServicePrincipals
    )

    $Resource = $ServicePrincipals |
        Where-Object {
            $_.Id -eq $Grant.ResourceId
        } |
        Select-Object -First 1

    $GrantedScopes = @(
        $Grant.GrantedScopes -split '\s+' |
        Where-Object { $_ }
    )

    foreach ($Scope in $GrantedScopes) {

        $ResolvedScope = $null

        if ($Resource) {
            $ResolvedScope = $Resource.Oauth2PermissionScopes |
                Where-Object {
                    $_.Value -eq $Scope
                } |
                Select-Object -First 1
        }

        [PSCustomObject]@{
            ServicePrincipalName = $Grant.ServicePrincipalName
            ServicePrincipalId   = $Grant.ServicePrincipalId
            GrantId              = $Grant.GrantId
            ResourceId           = $Grant.ResourceId
            ResourceName         = if ($Resource) {
                $Resource.DisplayName
            } else {
                "Resource service principal not found"
            }
            GrantedScope         = $Scope
            PermissionId         = if ($ResolvedScope) {
                $ResolvedScope.Id
            } else {
                $null
            }
            PermissionName       = if ($ResolvedScope) {
                $ResolvedScope.Value
            } else {
                "Unresolved"
            }
            ConsentType          = $Grant.ConsentType
            PrincipalId          = $Grant.PrincipalId
            PermissionType       = "Delegated"
        }
    }
}


# ------------------------------------------------------------
# Application Registration Inventory Processing
# ------------------------------------------------------------

function Get-MIProcessedApplicationInventory {

    param(
        [Parameter(Mandatory)]
        [object[]]$Applications
    )

    $ApplicationInventory = @()
    $ApplicationOwners = @()
    $ApplicationCredentials = @()
    $ApplicationPermissions = @()
    $ApplicationRiskFindings = @()

    Write-MILog "Starting application registration inventory processing."

    foreach ($Application in $Applications) {

        Write-MILog "Processing application: $($Application.DisplayName)"

        # Retrieve ownership
        $Owners = @(
            Get-MIIdentityOwners `
                -ObjectId $Application.Id `
                -IdentityType "Application"
        )

        $ApplicationOwners += $Owners

        # Collect credential metadata
        $Credentials = @(
            Get-MICredentialMetadata `
                -ObjectId $Application.Id `
                -IdentityName $Application.DisplayName `
                -IdentityType "Application" `
                -PasswordCredentials @($Application.PasswordCredentials) `
                -KeyCredentials @($Application.KeyCredentials)
        )

        $ApplicationCredentials += $Credentials

        # Collect declared API permissions
        $Permissions = @(
            Get-MIApplicationPermissionInventory `
                -Application $Application
        )

        $ApplicationPermissions += $Permissions

        # Assess initial risk indicators
        $RiskFindings = @(
            Get-MINHIRiskIndicators `
                -Identity $Application `
                -IdentityType "Application" `
                -OwnerCount $Owners.Count `
                -CredentialMetadata $Credentials
        )

        $ApplicationRiskFindings += $RiskFindings

        # Create normalized application inventory record
        $ApplicationInventory += [PSCustomObject]@{
            DisplayName          = $Application.DisplayName
            ObjectId             = $Application.Id
            AppId                = $Application.AppId
            PublisherDomain      = $Application.PublisherDomain
            SignInAudience       = $Application.SignInAudience
            CreatedDateTime      = $Application.CreatedDateTime
            OwnerCount           = $Owners.Count
            PasswordCredentialCount = @($Application.PasswordCredentials).Count
            KeyCredentialCount   = @($Application.KeyCredentials).Count
            DeclaredPermissionCount = $Permissions.Count
            RiskIndicatorCount   = $RiskFindings.Count
        }
    }

    Write-MILog "Application registration processing completed. Total: $($ApplicationInventory.Count)"

    return [PSCustomObject]@{
        Applications = @($ApplicationInventory)
        Owners       = @($ApplicationOwners)
        Credentials  = @($ApplicationCredentials)
        Permissions  = @($ApplicationPermissions)
        RiskFindings = @($ApplicationRiskFindings)
    }
}

# ------------------------------------------------------------
# Service Principal Inventory Processing
# ------------------------------------------------------------

function Get-MIProcessedServicePrincipalInventory {

    param(
        [Parameter(Mandatory)]
        [object[]]$ServicePrincipals
    )

    $ServicePrincipalInventory = @()
    $ServicePrincipalOwners = @()
    $ServicePrincipalCredentials = @()
    $GrantedApplicationPermissions = @()
    $DelegatedPermissionGrants = @()
    $ServicePrincipalRiskFindings = @()

    Write-MILog "Starting service principal inventory processing."

    foreach ($ServicePrincipal in $ServicePrincipals) {

        Write-MILog "Processing service principal: $($ServicePrincipal.DisplayName)"

        # Collect ownership metadata
        $Owners = @(
            Get-MIIdentityOwners `
                -ObjectId $ServicePrincipal.Id `
                -IdentityType "ServicePrincipal"
        )

        $ServicePrincipalOwners += $Owners

        # Collect credential metadata
        $Credentials = @(
            Get-MICredentialMetadata `
                -ObjectId $ServicePrincipal.Id `
                -IdentityName $ServicePrincipal.DisplayName `
                -IdentityType "ServicePrincipal" `
                -PasswordCredentials @($ServicePrincipal.PasswordCredentials) `
                -KeyCredentials @($ServicePrincipal.KeyCredentials)
        )

        $ServicePrincipalCredentials += $Credentials

        # Collect granted application permissions
        $ApplicationGrants = @(
            Get-MIGrantedApplicationPermissionInventory `
                -ServicePrincipalObjectId $ServicePrincipal.Id `
                -ServicePrincipalName $ServicePrincipal.DisplayName
        )

        $GrantedApplicationPermissions += $ApplicationGrants

        # Collect delegated permission grants
        $DelegatedGrants = @(
            Get-MIDelegatedPermissionGrantInventory `
                -ServicePrincipalObjectId $ServicePrincipal.Id `
                -ServicePrincipalName $ServicePrincipal.DisplayName
        )

        $DelegatedPermissionGrants += $DelegatedGrants

        # Identify governance and credential risk indicators
        $RiskFindings = @(
            Get-MINHIRiskIndicators `
                -Identity $ServicePrincipal `
                -IdentityType "ServicePrincipal" `
                -OwnerCount $Owners.Count `
                -CredentialMetadata $Credentials
        )

        $ServicePrincipalRiskFindings += $RiskFindings

        # Build normalized service principal record
        $ServicePrincipalInventory += [PSCustomObject]@{

            DisplayName = $ServicePrincipal.DisplayName
            ObjectId = $ServicePrincipal.Id
            AppId = $ServicePrincipal.AppId
            ServicePrincipalType = $ServicePrincipal.ServicePrincipalType
            AccountEnabled = $ServicePrincipal.AccountEnabled
            AppOwnerOrganizationId = $ServicePrincipal.AppOwnerOrganizationId
            PublisherName = $ServicePrincipal.PublisherName
            VerifiedPublisher = $ServicePrincipal.VerifiedPublisher
            AppRoleAssignmentRequired = $ServicePrincipal.AppRoleAssignmentRequired
            CreatedDateTime = $ServicePrincipal.CreatedDateTime

            OwnerCount = $Owners.Count

            PasswordCredentialCount = @(
                $ServicePrincipal.PasswordCredentials
            ).Count

            KeyCredentialCount = @(
                $ServicePrincipal.KeyCredentials
            ).Count

            GrantedApplicationPermissionCount = $ApplicationGrants.Count
            DelegatedPermissionGrantCount = $DelegatedGrants.Count
            RiskIndicatorCount = $RiskFindings.Count
        }
    }

    Write-MILog "Service principal processing completed. Total: $($ServicePrincipalInventory.Count)"

    return [PSCustomObject]@{

        ServicePrincipals = @($ServicePrincipalInventory)
        Owners = @($ServicePrincipalOwners)
        Credentials = @($ServicePrincipalCredentials)

        GrantedApplicationPermissions = @(
            $GrantedApplicationPermissions
        )

        DelegatedPermissionGrants = @(
            $DelegatedPermissionGrants
        )

        RiskFindings = @($ServicePrincipalRiskFindings)
    }
}

# ------------------------------------------------------------
# Permission Resolution Processing
# ------------------------------------------------------------

function Get-MIResolvedPermissionInventory {

    param(
        [Parameter(Mandatory)]
        [AllowEmptyCollection()]
        [object[]]$ApplicationPermissions,

        [Parameter(Mandatory)]
        [AllowEmptyCollection()]
        [object[]]$GrantedApplicationPermissions,

        [Parameter(Mandatory)]
        [AllowEmptyCollection()]
        [object[]]$DelegatedPermissionGrants,

        [Parameter(Mandatory)]
        [AllowEmptyCollection()]
        [object[]]$ServicePrincipals
    )

    Write-MILog "Starting permission resolution processing."

    $ResolvedDeclaredPermissions = @()
    $ResolvedGrantedApplicationPermissions = @()
    $ResolvedDelegatedPermissions = @()

    foreach ($Permission in $ApplicationPermissions) {

       $Resolved = Resolve-MIAPIPermission `
        -PermissionRecord $Permission `
        -ServicePrincipals $ServicePrincipals

        $ResolvedDeclaredPermissions += $Resolved
    }

    foreach ($Grant in $GrantedApplicationPermissions) {

        $Resolved = Resolve-MIGrantedApplicationPermission `
            -Assignment $Grant `
            -ServicePrincipals $ServicePrincipals

        $ResolvedGrantedApplicationPermissions += $Resolved
    }

    foreach ($Grant in $DelegatedPermissionGrants) {

        $Resolved = Resolve-MIDelegatedPermission `
            -Grant $Grant `
            -ServicePrincipals $ServicePrincipals

        $ResolvedDelegatedPermissions += $Resolved
    }

    Write-MILog "Permission resolution completed."

    return [PSCustomObject]@{

        DeclaredPermissions = @(
            $ResolvedDeclaredPermissions
        )

        GrantedApplicationPermissions = @(
            $ResolvedGrantedApplicationPermissions
        )

        DelegatedPermissions = @(
            $ResolvedDelegatedPermissions
        )
    }
}

