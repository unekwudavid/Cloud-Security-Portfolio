# ISO/IEC 27001:2022 Annex A — NHI Control Mapping

**Organization:** Mustard Innovations  
**Project:** Enterprise Non-Human Identity Security & Governance  
**Framework:** ISO/IEC 27001:2022  
**Assessment Type:** Project-level control mapping

---

## 1. Purpose

This document maps selected ISO/IEC 27001:2022 Annex A controls
to Non-Human Identity (NHI) security engineering activities.

It supports traceability between security requirements, implementation,
testing, and evidence.

This mapping does not constitute an ISO 27001 certification
or an organizational Statement of Applicability.

## 2. Control Implementation Status

| Status | Meaning |
|---|---|
| Not Started | No implementation activity completed |
| Designed | Control approach documented |
| Implemented | Technical or procedural control configured |
| Tested | Implementation validated against defined criteria |
| Effective | Effectiveness demonstrated through appropriate evidence |
| Blocked | Licensing, access, or technical limitation prevents implementation |
| Not Applicable | Documented justification establishes non-applicability |

A control may have multiple implementation statuses across different
activities. Effectiveness must not be inferred from documentation alone.

## 3. Control Mapping

| Control | Control Objective | NHI Security Application | Planned Evidence |
|---|---|---|---|
| A.5.9 | Inventory of information and other associated assets | Maintain inventory of app registrations, service principals, owners, permissions, and credentials | NHI inventory reports |
| A.5.15 | Access control | Define access control requirements for machine identities | Access control standards |
| A.5.16 | Identity management | Establish identity ownership, lifecycle, and governance | Identity inventory and lifecycle records |
| A.5.17 | Authentication information | Govern client secrets, certificates, and federated credentials | Credential metadata and remediation records |
| A.5.18 | Access rights | Review application permissions and privilege assignments | Permission assessment and review evidence |
| A.8.2 | Privileged access rights | Identify and assess privileged application permissions | Privilege risk reports |
| A.8.5 | Secure authentication | Implement secure workload authentication patterns | Authentication configuration and tests |
| A.8.9 | Configuration management | Track identity configuration and approved changes | Configuration records and change tickets |
| A.8.15 | Logging | Collect relevant identity configuration and security events | Logs and investigation records |
| A.8.16 | Monitoring activities | Detect suspicious NHI changes and privilege escalation | Monitoring rules and alert validation |
| A.8.24 | Use of cryptography | Protect authentication material and apply approved cryptographic practices | Credential security configuration |
| A.8.32 | Change management | Require controlled review and approval for identity remediation | Change records and review evidence |

## 4. Assessment Method

Each relevant engineering ticket must document:

1. Applicable control and rationale.
2. Security risk addressed.
3. Required implementation.
4. Test procedure and expected result.
5. Evidence location.
6. Implementation limitations or exceptions.
7. Review outcome.
8. Effectiveness assessment where applicable.

## 5. Licensing and Implementation Constraints

The project currently uses Microsoft Entra ID Free and does
not have an Azure subscription.

Premium identity governance capabilities may be unavailable.
Subscription-dependent workload services may require simulation
or design documentation.

Any blocked implementation must include:
- Capability unavailable.
- Reason and licensing dependency.
- Security impact.
- Alternative validation approach.
- Compensating control, where appropriate.

## 6. Initial Assessment

| Control Area | Status |
|---|---|
| Asset inventory | Designed |
| Identity management | Designed |
| Authentication information | Designed |
| Access rights | Designed |
| Privileged access | Designed |
| Secure authentication | Designed |
| Logging and monitoring | Planned |
| Configuration management | Designed |
| Change management | Designed |

These statuses represent project design intent only.
Implementation and effectiveness require ticket-level evidence.

## 7. References

- ISO/IEC 27001:2022 — Information security management systems
- ISO/IEC 27002:2022 — Information security controls guidance
- Microsoft Entra application and service principal documentation
- Microsoft Graph documentation

The authoritative ISO standard remains the reference for
control wording, applicability, and assessment.

## 8. NHI-001 Ticket-Level Control Assessment

**Assessment date:** 06 December 2026

**Ticket:** NHI-001

**Assessment scope:** Read-only Entra workload identity discovery
This assessment records the contribution of NHI-001 to selected Annex A controls. It does not replace the initial project-wide assessment.

| Control | NHI-001 contribution | Status | Outstanding consideration |
|---|---|---|---|
| A.5.9 | Application registration and service-principal inventories generated and independently reconciled against Microsoft Entra admin center. Four application registrations and 207 enterprise applications matched portal counts. | Implemented | Attribute-level reconciliation remains outside this count-level validation. |
| A.5.16 | Owner relationships collected, user owner profiles resolved, and selected service-principal owner relationships independently validated. | Implemented | Microsoft Graph Command Line Tools has no owner relationship. SharePoint Online Web Client Extensibility is owned by a disabled service principal. Human accountability requires governance review; selected checks do not establish tenant-wide owner completeness. |
| A.5.17 | Credential metadata and expiry calculations collected and validated | Tested | Credential lifecycle governance and remediation remain separate activities |
| A.5.18 | Direct Microsoft Graph validation completed across all 207 inventoried service principals. All queries succeeded; zero app-role assignments were returned. Empty application-permission export behavior was verified in the execution log. | Tested | Delegated permission governance remains subject to separate review. |
| A.8.2 | Application-role assignment discovery was independently validated with zero assignments returned. This resolves the uncertainty around the empty application-permission dataset. | Review Required | This does not establish that all declared or delegated permissions are appropriate. Further permission exposure and least-privilege assessment remains outstanding. |
| A.8.15 | Discovery execution logging implemented | Tested | Broader security event logging is outside this ticket |
| A.8.16 | No continuous monitoring capability delivered by NHI-001 | Not Started | Requires a separate monitoring implementation ticket |

### Application Permission Validation Evidence — 05 December 2026

The NHI-001 application permission discovery investigation independently queried all 207 inventoried service principals through Microsoft Graph. All queries succeeded and returned zero app-role assignments. The orchestrator correctly recorded an empty-dataset warning and skipped CSV generation.

Evidence:
- `evidence/ticket-001/NHI-001-direct-app-role-assignment-validation.png`
- `reports/inventory/MI-NHI-Inventory-20261205-171757.log`

This validates the collection result for the inventoried service principals at the time of execution. It does not constitute a complete least-privilege review of declared API permissions or delegated consent grants.

### Assessment evidence

Evidence and implementation references:

- `reports/inventory/MI-NHI-Inventory-20261205-171757.json`
- `reports/inventory/MI-NHI-Inventory-20261205-171757-service-principal-owners.csv`
- `docs/runbooks/NHI-discovery-runbook.md`
- `evidence/ticket-001/`
- `automation/discovery/Get-MI-NHIInventory.ps1`
- `automation/discovery/Invoke-MI-NHIInventory.ps1`

### Assessment limitations

- A successful inventory execution does not independently establish completeness against Entra portal data.
- An empty permission dataset is not proof that no permission exposure exists.
- Ownerless identities are governance findings requiring contextual assessment.
- Credential metadata validation does not demonstrate that credential rotation or lifecycle enforcement is operational.
- Execution logs do not demonstrate continuous monitoring effectiveness.
- No organizational ISO 27001 certification or independent control-effectiveness conclusion is implied.

This assessment is limited to the implementation and evidence available for NHI-001.

### Entra Portal Reconciliation Evidence — 06 December 2026

The NHI-001 inventory was reconciled against Microsoft Entra admin center.

| Category | Inventory | Portal | Result |
|---|---:|---:|---|
| Application registrations | 4 | 4 | Matched |
| Enterprise applications | 207 | 207 | Matched |

Evidence:
- `evidence/ticket-001/entra-app-registration-portal-validation.png`
- `evidence/ticket-001/entra-service-principal-portal-validation.png`

This validation supports A.5.9 inventory completeness at the object-count level. It does not establish that every individual identity attribute, ownership relationship, permission, or credential record is accurate.

All portal validation activities were read-only.



### Ownership Accountability Validation Evidence — 06 December 2026

Selected service-principal owner relationships were independently queried through Microsoft Graph.

**Microsoft Graph Command Line Tools**
- Direct owner query returned zero owner relationships.
- The inventory recorded a `NoAssignedOwner` ownership governance finding.
- The identity has a broad delegated permission grant. Its permissions require contextual governance review; delegated scopes must not be misclassified as application permissions.
- This is an ownership accountability finding, not evidence of compromise.

**SharePoint Online Web Client Extensibility**
- A direct owner relationship was confirmed.
- The recorded owner is the Office 365 SharePoint Online service principal.
- The owner service principal has `AccountEnabled` set to `False`.
- A relationship exists, but human accountability has not been established. This does not, by itself, prove that the target identity is invalid or orphaned.

Evidence:
- `evidence/ticket-001/NHI-001-graph-cli-direct-owner-validation.png`
- `evidence/ticket-001/NHI-001-service-principal-owner-accountability-validation.png`

**Assessment boundary:** These were targeted, read-only validation checks of selected relationships. They do not establish ownership completeness across all inventoried identities. No identities, owners, credentials, permissions, or consent grants were modified.
