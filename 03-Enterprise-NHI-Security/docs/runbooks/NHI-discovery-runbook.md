

\# NHI Discovery Runbook



\## 1. Purpose



This runbook documents the execution of the Mustard Innovations Non-Human Identity (NHI) discovery and inventory process using Microsoft Graph PowerShell.



The discovery workflow collects identity metadata, ownership information, credential metadata, application permissions, delegated permission grants, and selected risk indicators.



The workflow is read-only. It does not create, modify, or delete identities, credentials, permissions, or ownership assignments.



\## 2. Architecture



The discovery implementation separates reusable discovery functions from workflow orchestration.



| Component | Responsibility |

|---|---|

| `Get-MI-NHIInventory.ps1` | Reusable discovery, processing, and permission-resolution functions |

| `Invoke-MI-NHIInventory.ps1` | Orchestrates discovery, processes results, and generates reports |

| `reports/inventory/` | Stores generated JSON, CSV, and execution log files |

| `evidence/ticket-001/` | Stores implementation and execution evidence |



\## 3. Prerequisites



\- PowerShell 7.x

\- Microsoft Graph PowerShell SDK

\- Authenticated Microsoft Graph session

\- Dedicated discovery application registration

\- Required delegated Graph permissions and administrator consent



The authenticated Graph context must use the intended tenant and discovery application.



\## 4. Execution



From the project root, execute:



```powershell

.\\automation\\discovery\\Invoke-MI-NHIInventory.ps1

```



The orchestrator performs the following operations:



1\. Loads the reusable discovery functions.

2\. Initializes the discovery environment and logging.

3\. Retrieves application registrations and service principals.

4\. Collects ownership and credential metadata.

5\. Discovers declared and granted permissions.

6\. Resolves permission identifiers where possible.

7\. Evaluates configured NHI risk indicators.

8\. Generates JSON and CSV inventory reports.

9\. Records execution details in a timestamped log.



\## 5. Successful Execution — 21 November 2026



The initial successful orchestrated inventory execution completed at:



`2026-11-21 12:46:06`



| Metric | Result |

|---|---:|

| Application registrations discovered | 4 |

| Service principals discovered | 207 |

| JSON inventory report | Generated |

| CSV report generation | Completed |

| Execution log | Generated |

| Orchestration status | Successful |



\### Generated report datasets



The execution generated the following CSV datasets:



\- Application registrations

\- Application credentials

\- Application declared permissions

\- Application risk indicators

\- Delegated permissions

\- Service-principal credentials

\- Service-principal owners

\- Service principals

\- Service-principal risk indicators



The complete structured inventory was also exported as JSON.



\### Empty datasets



The following CSV reports were not generated because their corresponding datasets contained no records:



\- Application owners

\- Granted application permissions



An empty dataset is treated as a valid discovery result, not automatically as an execution failure. The JSON inventory remains the structured record of the complete collection output.



\## 6. Implementation Note — Empty Collection Handling



During the initial execution, permission resolution failed because PowerShell rejected an empty array passed to a mandatory array parameter.



The affected parameters in `Get-MIResolvedPermissionInventory` were updated with:



`\[AllowEmptyCollection()]`



This permits valid empty discovery results while retaining mandatory parameter validation.



The orchestrator was rerun successfully after this correction.



\## 7. Report Locations



Generated reports are stored under:



`reports/inventory/`



Each execution uses a timestamped filename prefix.



Report formats:



\- JSON: complete structured inventory

\- CSV: individual datasets for filtering and analysis

\- LOG: execution events, warnings, and errors



\## 8. Evidence



Evidence for NHI-001 is stored under:



`evidence/ticket-001/`



Successful execution evidence:



`NHI-001-inventory-execution-success.png`



The screenshot records the successful orchestration and inventory verification.



\## 9. Security Considerations



\- Discovery uses Microsoft Graph read operations.

\- Credential secrets and private key material must not be exported.

\- Permission discovery results must not be interpreted as proof of malicious activity.

\- Missing ownership is a governance finding requiring contextual review.

\- Generated reports may contain sensitive tenant metadata and must be stored and shared securely.

\- No remediation is performed by this discovery workflow.



\## 10. Operational Validation



After execution:



1\. Confirm the orchestrator reports successful completion.

2\. Confirm that the timestamped JSON report exists.

3\. Confirm that the expected CSV datasets are generated.

4\. Confirm that the execution log exists.

5\. Parse the JSON report and verify its summary counts.

6\. Review warnings and empty datasets before interpreting the results.



## Credential Expiry Calculation Defect and Correction

**Validation date:** 23 November 2026  
**Affected component:** `Get-MICredentialMetadata`  
**Status:** Corrected and validated

### 1. Defect identified

During credential lifecycle assessment, exported credential records contained an incorrect `DaysUntilExpiry` value of approximately `-739941`, causing credentials with future expiry dates to be incorrectly classified as expired.

### 2. Root cause

Microsoft Graph SDK returned credential `EndDateTime` values as `System.DateTime` objects.

The original implementation accessed:

```powershell
$Credential.EndDateTime.UtcDateTime
```

However, `UtcDateTime` is not a property of `System.DateTime`. This resulted in an invalid date calculation.

### 3. Corrective action

Both password credential and key credential calculations were updated to normalize the timestamp to UTC:

```powershell
$DaysUntilExpiry = if ($null -ne $Credential.EndDateTime) {
    [math]::Floor(
        ($Credential.EndDateTime.ToUniversalTime() - [datetime]::UtcNow).TotalDays
    )
} else {
    $null
}
```

### 4. Validation results

The corrected calculation was tested against live Microsoft Graph credential objects and verified again using regenerated CSV reports.

| Identity | Credential type | Expiry date | Days remaining | Status |
|---|---|---|---:|---|
| MI Expense Portal | Password | 08 February 2027 | 77 | Valid |
| MI Expense Portal - SAML Federation | Password | 25 August 2029 | 1006 | Valid |
| MI Expense Portal - SAML Federation | CertificateOrKey | 25 August 2029 | 1006 | Valid |
| MI Expense Portal - SAML Federation | CertificateOrKey | 25 August 2029 | 1006 | Valid |

### 5. Corrected inventory execution

The complete NHI inventory orchestration was successfully executed on 23 November 2026.

- Application registrations discovered: 4
- Service principals discovered: 207
- JSON report generated successfully
- CSV report generation completed
- Execution log generated

**Report prefix:**

`MI-NHI-Inventory-20261123-122806`

### 6. Evidence

Evidence is stored under:

`evidence/ticket-001/`

- `NHI-001-corrected-inventory-execution.png`
- `NHI-001-credential-expiry-validation.png`

### 7. Security and operational considerations

- Credential secrets and private key material are not collected or exported.
- Expiry calculations use UTC-normalized timestamps.
- The previous inventory's incorrect `DaysUntilExpiry` and `ExpiryStatus` values must not be used for credential risk assessment.
- The corrected inventory is the authoritative dataset for subsequent credential lifecycle analysis.
- The discovery process remains read-only and does not modify Entra identities, credentials, ownership or permissions.




## Owner Resolution Defect and Correction

**Validation date:** 05 December 2026  
**Affected component:** `Get-MIIdentityOwners`  
**Status:** Corrected and validated

### 1. Issue identified

The initial owner-discovery implementation retrieved owner relationships from Microsoft Graph, but user owner profile details were not consistently resolved.

This meant that an owner relationship could be present while the inventory lacked the owner's display name and user principal name. Without explicit profile resolution, the report could incorrectly suggest incomplete ownership information.

### 2. Root cause

Two issues contributed to the incomplete owner details:

- The discovery function relied on metadata returned with owner relationships instead of explicitly resolving user profiles.
- The active Microsoft Graph delegated session did not initially include the `User.ReadBasic.All` permission required for the user profile lookup.

The owner relationship itself was present. The missing profile details did not mean that the identity had no owner.

### 3. Permission correction

The discovery application's delegated Microsoft Graph permissions were updated and consent was verified.

The relevant permissions are:

| Permission | Access type | Purpose |
|---|---|---|
| `Application.Read.All` | Delegated | Read application registrations and service principals |
| `DelegatedPermissionGrant.Read.All` | Delegated | Read delegated permission grants |
| `User.ReadBasic.All` | Delegated | Resolve basic user profile information |

The discovery session was reconnected using the dedicated discovery application and the required scopes were verified.

### 4. Corrective implementation

`Get-MIIdentityOwners` was updated to:

- Retrieve application and service principal owner relationships separately.
- Identify the owner object type using `@odata.type`.
- Explicitly call `Get-MgUser` for user owners.
- Populate `OwnerName` and `OwnerUPN` when profile resolution succeeds.
- Retain service principal owner metadata without attempting a user profile lookup.
- Record `ResolutionStatus` and `ResolutionError` for traceability.
- Preserve the owner relationship when profile resolution fails, rather than incorrectly treating the identity as ownerless.

The exported owner records now include:

| Field | Description |
|---|---|
| `IdentityType` | Application or ServicePrincipal |
| `ObjectId` | Object ID of the identity being assessed |
| `OwnerId` | Object ID of the owner |
| `OwnerType` | Microsoft Graph owner object type |
| `OwnerName` | Resolved owner display name, where available |
| `OwnerUPN` | Resolved user principal name, where applicable |
| `ResolutionStatus` | Outcome of owner identification or profile resolution |
| `ResolutionError` | Error details when profile resolution fails |

Resolution statuses include:

- `Resolved`
- `ResolvedFromOwnerRelationship`
- `ProfileResolutionFailed`
- `OwnerTypeIdentified`
- `UnsupportedOrUnknownOwnerType`

### 5. Validation results

The updated function was tested against a user owner and service principal owners before the complete inventory workflow was executed.

The full inventory completed successfully on 05 December 2026.

| Validation metric | Result |
|---|---:|
| Application registrations discovered | 4 |
| Service principals discovered | 207 |
| Application owner relationships | 0 |
| Service principal owner relationships | 3 |
| User owner profiles successfully resolved | 1 |
| Service principal owners identified | 2 |
| Owner profile resolution errors | 0 |

The three service principal owner relationships were preserved in the generated inventory:

- MI Expense Portal — owner resolved to `david adama`.
- SharePoint Framework Azure AD Helper — owner identified as `Office 365 SharePoint Online`.
- SharePoint Online Web Client Extensibility — owner identified as `Office 365 SharePoint Online`.

The four application registrations returned no direct owner relationships. This is a governance observation for contextual review, not proof of malicious activity.

### 6. Corrected inventory execution

The complete NHI inventory orchestration completed successfully.

**Report prefix:**

`MI-NHI-Inventory-20261205-171757`

Generated datasets include:

- Timestamped JSON inventory.
- Service principal owner CSV.

The owner CSV was verified to contain all three owner relationships and the new resolution fields. The JSON report was also checked for the corresponding owner records and summary counts.

The application-owner CSV was not generated because the dataset contained no application owner records. The granted-application-permissions CSV was also not generated because its dataset was empty. These outcomes were reviewed rather than interpreted as export failures.

### 7. Evidence

Evidence is stored under:

`evidence/ticket-001/`

- `NHI-001-owner-profile-lookup-success.png`
- `NHI-001-service-principal-owner-resolution.png`
- `NHI-001-owner-resolution-inventory-validation.png`
- `NHI-001-owner-resolution-csv-validation.png`

### 8. Security and operational considerations

- `User.ReadBasic.All` is used to resolve basic user profile details; it does not grant permission to modify user accounts.
- Owner relationships and profile resolution outcomes are recorded separately.
- A profile lookup failure must not be interpreted as proof that an identity has no owner.
- Service principal owners are represented as service principals, not user accounts.
- Identities without owner relationships require contextual governance review.
- The discovery workflow remains read-only. No identity ownership, credentials, permissions, or other Entra configuration was modified.
- Generated inventory reports contain tenant metadata and must be stored and shared securely.

## Application Permission Discovery Validation — 05 December 2026

### Investigation Objective

Validate why the `granted-application-permissions.csv` report was not generated during inventory execution `MI-NHI-Inventory-20261205-171757`.

### Investigation Activities

1. Inspected the inventory JSON structure and confirmed that `ResolvedPermissions.GrantedApplicationPermissions` contained zero records.
2. Inspected the service-principal inventory and confirmed 207 inventoried service principals.
3. Executed direct Microsoft Graph `Get-MgServicePrincipalAppRoleAssignment` queries against all 207 service principals.
4. Confirmed that all 207 queries completed successfully, with zero failed queries.
5. Inspected the orchestrator's CSV export logic and confirmed that CSV files are generated only when the corresponding dataset contains records.
6. Inspected the execution log and confirmed the explicit warning explaining why the application-permissions CSV was not generated.

### Validation Results

| Validation | Result |
|---|---:|
| Service principals queried | 207 |
| Successful Graph queries | 207 |
| Failed queries | 0 |
| App-role assignments returned | 0 |
| Resolved application permission records | 0 |
| CSV export warning | Confirmed |
| Inventory orchestration | Successful |

### Conclusion

The missing `granted-application-permissions.csv` file is consistent with the verified empty application-role assignment dataset. No export defect was identified.

This conclusion is limited to app-role assignments returned for the 207 inventoried service principals during this execution. It does not establish that the tenant has no delegated permissions or declared API permissions.

The existing conditional CSV export behavior is retained. Empty datasets are recorded through execution-log warnings rather than misleading empty CSV files.

### Evidence

- `evidence/ticket-001/NHI-001-direct-app-role-assignment-validation.png`
- `reports/inventory/MI-NHI-Inventory-20261205-171757.json`
- `reports/inventory/MI-NHI-Inventory-20261205-171757.log`

### Security Boundary

All validation operations were read-only. No application permissions, service-principal assignments, consent grants, credentials, or ownership relationships were modified.

## Entra Portal Reconciliation — 06 December 2026

### Objective

Validate application registration and enterprise application inventory counts against the Microsoft Entra admin center.

### Validation Results

| Inventory Category | Graph Inventory | Entra Portal | Result |
|---|---:|---:|---|
| Application registrations | 4 | 4 | Matched |
| Enterprise applications / service principals | 207 | 207 | Matched |

### Validation Procedure

1. Opened App registrations → All applications.
2. Confirmed four application registrations.
3. Opened Enterprise applications → All applications.
4. Removed the additional Application ID filter.
5. Confirmed 207 enterprise applications.

### Conclusion

Both inventory counts matched the Microsoft Entra admin center.

This provides independent count-level validation of the application registration and service-principal discovery results.

The reconciliation does not independently validate every identity attribute, permission assignment, ownership relationship, or credential record.

### Evidence

- `evidence/ticket-001/NHI-001-entra-app-registration-portal-validation.png`
- `evidence/ticket-001/NHI-001-entra-service-principal-portal-validation.png`

### Security Boundary

The validation was read-only. No identity objects, permissions, credentials, or configurations were modified.
## Ownership Accountability Assessment — 06 December 2026

### Objective

Document independent validation of selected service-principal ownership relationships and distinguish between missing ownership and non-human ownership.

### 1. Microsoft Graph Command Line Tools

**Service principal object ID:** `451080ed-fda2-40fc-a4e2-9b6d6041c4c2`

A direct Microsoft Graph query using `Get-MgServicePrincipalOwner` returned zero owner relationships.

The inventory also identified the `NoAssignedOwner` governance indicator.

The identity has a broad delegated permission grant, including directory and role-management scopes. Its ownership gap should therefore receive contextual governance review.

The delegated scopes remain delegated permissions; they must not be classified as application permissions solely because of their scope names.

### 2. SharePoint Online Web Client Extensibility

**Service principal object ID:** `7c1104b0-2e6e-4de5-8e33-71f3e574c1f0`

The inventory identified an owner relationship with:

- Display name: Office 365 SharePoint Online
- Owner object ID: `20f3d56b-98b3-4015-9d18-97cd4bb9c380`
- Owner type: Service principal

An independent Microsoft Graph lookup confirmed that the owner is a service principal and that its `AccountEnabled` property is `False`.

The relationship exists, but it does not establish human accountability. This requires contextual review rather than automatically classifying the target identity as ownerless.

### 3. Governance interpretation

| Condition | Interpretation | Required consideration |
|---|---|---|
| No owner relationship | Ownership gap | Identify an accountable business or technical owner |
| Service principal is the owner | Non-human ownership relationship | Establish whether human accountability exists outside the directory relationship |
| Owner service principal is disabled | Owner identity is disabled | Validate the business and operational context |

These are governance indicators, not proof of malicious activity or compromise.

### 4. Evidence

Evidence is stored under `evidence/ticket-001/`:

- `NHI-001-graph-cli-direct-owner-validation.png`
- `NHI-001-service-principal-owner-accountability-validation.png`

### 5. Security boundary

All validation operations were read-only Microsoft Graph queries.

No identities, ownership relationships, credentials, permissions, or consent grants were modified.

Ownership remediation and business-owner confirmation require separate authorization and change management. They are not performed by this discovery workflow.
