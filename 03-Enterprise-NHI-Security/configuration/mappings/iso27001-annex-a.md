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
