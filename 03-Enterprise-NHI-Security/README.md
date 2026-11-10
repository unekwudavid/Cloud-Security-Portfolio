# Enterprise Non-Human Identity Security & Governance Platform

**Organization:** Mustard Innovations  
**Project:** Enterprise NHI Security & Governance  
**Role:** Identity Security Engineer  
**Environment:** Simulated enterprise environment  
**Status:** Foundation in progress

---

## 1. Project Overview

This project implements an enterprise-oriented Non-Human Identity (NHI) security and governance program.

The objective is to establish visibility, accountability, least-privilege access, credential security, lifecycle governance, and monitoring for machine identities and AI agents.

The engineering work is organized around manager-assigned tickets, defined acceptance criteria, implementation, testing, security review, and evidence-based closure.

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
