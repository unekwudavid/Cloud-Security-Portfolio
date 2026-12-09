# Enterprise Non-Human Identity Security & Governance Platform

![Enterprise Non-Human Identity Security and Governance](architecture/NHI-001-Sanitized-Disclosure%20(2).png)

**Organization:** Mustard Innovations  
**Project:** Enterprise NHI Security & Governance  
**Role:** Identity Security Engineer  
**Environment:** Simulated enterprise environment  
**Status:** In progress

---

## 1. Project Overview

This project implements an enterprise-oriented Non-Human Identity (NHI) security and governance program.

The objective is to establish visibility, accountability, least-privilege access, credential security, lifecycle governance, and monitoring for machine identities and AI agents.

The engineering work is organized around manager-assigned tickets, defined acceptance criteria, implementation, testing, security review, and evidence-based closure.

The project brings together identity discovery, permission analysis, ownership accountability, credential lifecycle assessment, workload identity security, and governance evidence.

## 2. Business Objectives

- Establish a centralized inventory of Non-Human Identities.
- Identify excessive permissions and unmanaged credentials.
- Improve identity ownership and accountability.
- Reduce reliance on long-lived application secrets.
- Establish secure workload identity authentication patterns.
- Detect suspicious identity configuration and privilege changes.
- Develop governance patterns for AI agent identities.
- Demonstrate control implementation against selected ISO/IEC 27001:2022 Annex A requirements.

## 3. Scope

### In Scope

- Microsoft Entra application registrations.
- Microsoft Entra service principals.
- Application permissions and delegated permissions.
- Service principal ownership and credential metadata.
- Workload identity federation.
- Credential lifecycle and exposure risk.
- Identity governance and remediation workflows.
- Identity monitoring and reporting.
- AI agent identity governance design.
- Automation, testing, documentation, and evidence.

### Out of Scope

- Production enterprise deployment.
- Unapproved destructive remediation.
- Paid cloud resources without authorization.
- Claims of organizational ISO 27001 certification.
- Unvalidated claims of security control effectiveness.

## 4. Technical Architecture

The architecture below illustrates the implemented NHI-001 discovery workflow, from Microsoft Entra identity sources through Microsoft Graph collection, inventory processing, validation, reporting, and governance follow-up.

![NHI-001 Workload Identity Discovery Architecture](architecture/NHI-001-Discovery-Architecture.webp)

**Architecture scope:** This diagram represents the NHI-001 discovery and governance workflow. It does not imply that every project workstream or planned capability is already deployed.

| Component | Purpose |
|---|---|
| Microsoft Entra ID Free | Primary identity control plane |
| PowerShell 7 | Identity administration and automation |
| Microsoft Graph | Identity discovery and management APIs |
| Git | Version control |
| GitHub Actions | CI/CD and automation workflows |
| Python | Planned discovery analytics and risk reporting |
| Terraform | Planned infrastructure/configuration as code |
| Okta Free | Selective federation validation |

Tool availability and licensing limitations will be documented before implementation.

## 5. Security Engineering Principles

- Least privilege.
- Identity ownership and accountability.
- Secure credential management.
- Separation of duties where supported.
- Controlled and auditable remediation.
- Read-only discovery before modification.
- Explicit approval for privileged changes.
- Evidence-based security validation.
- Secure handling of sensitive configuration and state.
- No credentials, tokens, private keys, or secrets committed to Git.

## 6. ISO/IEC 27001:2022 Alignment

Selected Annex A controls will be mapped to engineering activities.

Initial control references:

| Control | Engineering Relevance |
|---|---|
| A.5.9 | Inventory of information and associated assets |
| A.5.15 | Access control |
| A.5.16 | Identity management |
| A.5.17 | Authentication information |
| A.5.18 | Access rights |
| A.8.2 | Privileged access rights |
| A.8.5 | Secure authentication |
| A.8.9 | Configuration management |
| A.8.15 | Logging |
| A.8.16 | Monitoring activities |
| A.8.24 | Use of cryptography |
| A.8.32 | Change management |

Control applicability, implementation status, evidence, limitations, and validation results will be documented per ticket.

This project demonstrates selected control implementation and validation; it does not establish ISO 27001 certification.

## 7. Engineering Workflow

Tickets follow this lifecycle:

**Open → In Progress → Testing → Review → Resolved**

Each ticket must contain:

- Business requirement.
- Technical requirements.
- Risk assessment.
- Acceptance criteria.
- ISO control mapping.
- Implementation details.
- Testing and validation results.
- Evidence references.
- Exceptions and licensing constraints.
- Review outcome.

Tickets are not marked Resolved until their acceptance criteria and evidence requirements have been satisfied.

## 8. Project Workstreams

1. Foundation Governance & Engineering Baseline.
2. Enterprise Workload Identity Inventory.
3. NHI Risk Assessment & Governance.
4. Credential Security & Remediation.
5. Workload Identity & Secretless Authentication.
6. Identity Security Monitoring.
7. AI Agent Identity Governance.
8. Terraform & CI/CD Integration.

Workstreams are progressed through individual engineering tickets. Planned workstreams are not represented as completed implementations.

## 9. Repository Structure

- `architecture/` — Architecture diagrams and technical designs.
- `tickets/` — Engineering tickets and execution records.
- `automation/` — Discovery, governance, remediation, and reporting.
- `configuration/` — Security policies and control mappings.
- `reports/` — Inventory and risk assessment outputs.
- `tests/` — Validation and automated tests.
- `docs/` — Runbooks, decisions, troubleshooting, and change management.
- `evidence/` — Ticket-specific screenshots, logs, and validation artifacts.

## 10. Evidence & Change Management

All material configuration changes must be documented and traceable.

Evidence must:

- Demonstrate the actual implementation or test result.
- Be linked to the relevant ticket.
- Avoid exposing credentials, access tokens, or sensitive personal information.
- Distinguish design, implementation, testing, and operational effectiveness.

Operational inventory data is security-sensitive. Restricted reports are kept separate from sanitized portfolio evidence.

Evidence screenshots are stored in the repository and linked directly from the relevant ticket documentation and README sections. Screenshots included in the public repository must be reviewed for tenant identifiers, personal information, access tokens, credentials, and other sensitive data before publication.

## 11. Environment Constraints

- Microsoft Entra ID Free tenant.
- No Azure subscription currently available.
- Okta Free tenant.
- Windows 11 workstation.
- PowerShell 7.6.9.
- Git installed.
- Python and Terraform availability to be verified.
- Limited local disk capacity.

Premium capabilities and subscription-dependent services will be simulated, documented, or represented through design patterns where necessary.

## 12. Project Success Criteria

The project will demonstrate:

- Repeatable NHI discovery.
- Structured identity inventory.
- Risk-based governance.
- Secure authentication patterns.
- Controlled remediation.
- Identity monitoring and investigation.
- AI agent identity governance design.
- Testable automation.
- ISO control traceability.
- Interview-ready technical documentation and evidence.

---

**Project Owner:** Identity Security Engineering  
**Organization:** Mustard Innovations  
**Repository:** Cloud-Security-Projects  
**Project Directory:** `03-Enterprise-NHI-Security`

---

## 13. NHI-001 — Enterprise Workload Identity Inventory

**Ticket:** `NHI-001`  
**Implementation:** PowerShell 7 and Microsoft Graph SDK  
**Environment:** Simulated Mustard Innovations Entra ID Free tenant  
**Ticket status:** Resolved  
**Closure date:** 09 December 2026

### Implementation delivered

A reusable, read-only workload identity discovery workflow was implemented using separate discovery functions and an orchestration script.

Key components:

- `automation/discovery/Get-MI-NHIInventory.ps1`
- `automation/discovery/Invoke-MI-NHIInventory.ps1`
- `docs/runbooks/NHI-discovery-runbook.md`
- `architecture/nhi-discovery-flow.mmd`

### Validated discovery results

The latest validated inventory execution on 05 December 2026 discovered:

| Metric | Result |
|---|---:|
| Application registrations | 4 |
| Service principals | 207 |
| Application owner relationships | 0 |
| Service principal owner relationships | 3 |
| Successfully resolved user owner profiles | 1 |
| Identified service principal owners | 2 |
| Owner profile resolution errors | 0 |
| Declared application permission records | 7 |
| Raw delegated permission grants | 11 |
| Resolved delegated permission scopes | 75 |
| Granted application permissions (app-role assignments) | 0 |

Owner resolution distinguishes user and service principal owners and records resolution outcomes. The owner-resolution defect identified during testing was corrected and validated.

Credential metadata collection includes expiry assessment without exporting credential secrets or private key material. The credential expiry calculation defect identified during testing was corrected and documented in the discovery runbook.

### Permission discovery validation

Application-declared permissions, delegated permission grants, and granted application permissions are collected and assessed as separate permission categories.

Direct app-role assignment discovery was executed across all 207 service principals:

- 207 service principals queried successfully.
- 0 query failures.
- 0 granted application permission assignments returned.

The granted-application-permissions CSV was not generated because the resulting dataset was empty. This is expected output behavior and does not indicate that the discovery query was skipped.

A zero app-role assignment result must not be interpreted as an absence of all permission exposure. Declared application permissions and delegated permission grants remain separate inventory findings requiring contextual review.

### Ownership accountability review

Selected ownership relationships were examined beyond the aggregate inventory counts.

- The Microsoft Graph Command Line Tools service principal returned no directly assigned owner in the targeted Graph owner query. Its ownership and broad delegated permission grants require governance review.
- The SharePoint Online Web Client Extensibility service principal had a service principal owner relationship pointing to Office 365 SharePoint Online. The owner service principal was reported as disabled; human accountability was not established.

These findings identify ownership and accountability questions. They do not independently establish malicious activity, compromise, or that an identity is invalid.

### Entra admin center reconciliation

The inventory counts were reconciled against the Entra admin center on 06 December 2026:

| Inventory category | Microsoft Graph | Entra admin center |
|---|---:|---:|
| Application registrations | 4 | 4 |
| Enterprise applications (service principals) | 207 | 207 |

This is count-level reconciliation. Attribute-level comparison of every inventory record against the portal was not completed.

### Generated inventory

Latest validated inventory prefix:

`MI-NHI-Inventory-20261205-171757`

Output location:

`reports/inventory/`

The execution generated a structured JSON inventory, execution log, and CSV reports for the discovered inventory categories. The granted-application-permissions CSV was not generated because no app-role assignment records were returned.

The operational inventory directory is excluded from version control because it contains security-sensitive tenant data.

### Evidence and review outcome

Evidence is maintained under `evidence/ticket-001/`.

The following screenshots are included as direct links so repository visitors can open and inspect the corresponding validation evidence.

#### 1. Application registration validation

![Application registration portal validation](evidence/ticket-001/entra-app-registration-portal-validation.png)

[Open full-size application registration validation screenshot](evidence/ticket-001/entra-app-registration-portal-validation.png)

Demonstrates the application registration inventory count reconciled against the Microsoft Entra admin center.

#### 2. Enterprise application and service principal validation

![Service principal portal validation](evidence/ticket-001/service-principal-portal-validation.png)

[Open full-size service principal validation screenshot](evidence/ticket-001/service-principal-portal-validation.png)

Demonstrates the service principal inventory count reconciled against the Entra admin center.

#### 3. Application permission assignment validation

![Direct app-role assignment validation](evidence/ticket-001/direct-app-role-assignment-validation.png)

[Open full-size app-role assignment validation screenshot](evidence/ticket-001/direct-app-role-assignment-validation.png)

Supports the direct app-role assignment query validation across the discovered service principals.

#### 4. NHI ownership analysis

![NHI ownership analysis](evidence/ticket-001/NHI-015-nhi-ownership-analysis.png.png)

[Open full-size NHI ownership analysis screenshot](evidence/ticket-001/NHI-015-nhi-ownership-analysis.png.png)

Documents the ownership analysis and associated governance findings.

#### 5. Service principal owner accountability validation

![Service principal owner accountability validation](evidence/ticket-001/service-principal-owner-accountability-validation.png)

[Open full-size owner accountability validation screenshot](evidence/ticket-001/service-principal-owner-accountability-validation.png)

Supports the examination of service principal owner relationships and the human-accountability limitation.

#### Sanitized portfolio evidence

[`reports/portfolio/NHI-001-sanitized-aggregate-summary.json`](reports/portfolio/NHI-001-sanitized-aggregate-summary.json)

The aggregate-only inventory summary contains application and service-principal counts, ownership and credential record counts, permission totals, risk finding counts, and validation outcomes.

- The artifact was checked for GUIDs, email addresses, tenant domains, URLs, and credential markers.
- All five targeted scans returned zero matches.
- The artifact contains no individual application or service-principal collections.
- Original inventory JSON and generated operational reports remain separate restricted evidence.

**Evidence limitation:** The dedicated screenshot of the direct Microsoft Graph owner query for Microsoft Graph Command Line Tools was not captured. Its zero-owner result is documented in the inventory findings. This limitation is retained transparently and is not represented as completed screenshot evidence.

#### Closure and review boundary

- Implementation-owner review and sign-off were completed.
- Independent technical/security approval was not obtained and is not claimed.
- The ticket was closed on 09 December 2026.
- Outstanding governance investigation and any additional attribute-level reconciliation are separate follow-up activities; they are not represented as completed work under NHI-001.

Entra ID Free licensing limits the availability of some premium identity governance capabilities.

### Security boundaries

- Discovery remained read-only.
- No identity, owner relationship, permission assignment, or credential was modified.
- Credential values and private key material were not exported.
- Permission discovery results are not treated as proof of malicious activity.
- Missing ownership requires governance review and contextual assessment.
- Inventory reports are security-sensitive and must be handled accordingly.

### ISO/IEC 27001:2022 alignment

NHI-001 contributes implementation evidence toward selected controls:

- A.5.9 — Inventory of information and other associated assets.
- A.5.16 — Identity management.
- A.5.17 — Authentication information.
- A.5.18 — Access rights.
- A.8.2 — Privileged access rights.
- A.8.15 — Logging.
- A.8.16 — Monitoring activities.

This is project-level implementation evidence, not an ISO 27001 certification or independent control-effectiveness assessment.