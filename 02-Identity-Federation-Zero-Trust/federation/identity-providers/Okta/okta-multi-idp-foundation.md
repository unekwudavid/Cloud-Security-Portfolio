# Okta Multi-IdP Federation Foundation

## Purpose

This document records the initial Okta Identity Provider foundation for the Mustard Innovations Identity Federation & Zero Trust Platform.

The objective is to introduce Okta as a second Identity Provider alongside Microsoft Entra ID and establish the foundation for multi-IdP federation testing.

---

## Okta Organization

| Attribute | Value |
|---|---|
| Platform | Okta |
| Plan | Integrator Free Plan |
| Environment | Development / Portfolio Lab |
| Organization | Mustard Innovations Identity Lab |
| Okta Domain | integrator-1365250.okta.com |
| Primary Use | Identity Federation and SSO Testing |

---

## IdP Responsibilities

### Microsoft Entra ID

Microsoft Entra ID currently provides:

- Enterprise identity management
- User lifecycle management
- Application authorization
- Group-based entitlement governance
- RBAC
- Access Reviews
- Privileged Identity Management
- Microsoft Graph integration
- Existing MI Expense Portal federation

### Okta

Okta will provide:

- Independent Identity Provider functionality
- User authentication
- Group-based identity classification
- Federation testing
- Multi-IdP authentication scenarios
- SSO testing
- Future cross-IdP lifecycle and governance validation

---

## Okta Groups

| Group | Purpose | Status |
|---|---|---|
| MI-Okta-Employees | Standard employee identities | Implemented |
| MI-Okta-Managers | Manager identities | Implemented |
| MI-Okta-Finance | Finance identities | Implemented |
| MI-Okta-Admins | Administrative identities | Implemented |

These groups intentionally mirror the existing application authorization model used in Microsoft Entra ID.

They are currently independent Okta groups and are not synchronized with Microsoft Entra ID.

---

## Okta Test Identity

A dedicated Okta test identity was created to validate the future Okta federation flow.

| Attribute | Value |
|---|---|
| Identity | Jordan Okafor |
| Username | jordan.okafor@mustard-innovations.example |
| Primary Group | MI-Okta-Employees |
| Intended Role | Standard Employee |
| Federation Purpose | Okta SSO and authorization testing |
| Status | Implemented |

The test identity is intentionally assigned only to the employee group at this stage.

This provides a controlled baseline for validating whether authentication through Okta results in the expected application authorization behavior without granting manager, finance, or administrative privileges.

## Multi-IdP Federation Architecture

The target architecture introduces multiple Identity Providers:

```text
                    ┌─────────────────────┐
                    │   MI Expense Portal │
                    │      Application    │
                    └──────────┬──────────┘
                               │
                    Authentication / SSO
                               │
                 ┌─────────────┴─────────────┐
                 │                           │
        ┌────────▼────────┐        ┌────────▼────────┐
        │ Microsoft Entra │        │      Okta        │
        │       ID        │        │       IdP        │
        └────────┬────────┘        └────────┬────────┘
                 │                           │
          Entra identities             Okta identities



## Foundation Validation

The Okta Identity Provider foundation was validated before introducing application federation.

The validation confirmed that:

1. The Okta development organization is operational.
2. The required IAM groups have been established.
3. A dedicated test identity exists for federation testing.
4. The test identity has only standard employee access.
5. The test identity is not assigned to manager, finance, or administrator groups.
6. No application federation has been configured at this stage.
7. No Entra-to-Okta synchronization has been configured.
8. The Okta environment remains logically independent from the Microsoft Entra environment.

This establishes a controlled baseline before introducing the MI Expense Portal application integration.

---

## Evidence

| Evidence | Description |
|---|---|
| Okta-Organization-Admin-Console.png | Okta organization and Admin Console |
| Okta-Groups-Configured.png | Four Okta IAM groups |
| Okta-Test-User-Employee.png | Jordan Okafor test identity and employee group membership |
| Okta-Multi-IdP-Federation-Foundation.png | Final Okta federation foundation validation |

---

## Security Decision

The Okta environment is intentionally independent from Microsoft Entra ID during the initial federation phase.

This allows authentication, authorization, group membership, and federation behavior to be tested independently before introducing synchronization or cross-IdP lifecycle automation.

The test identity follows least privilege by receiving only standard employee membership.

No administrative or elevated entitlement is assigned to the federation test identity.          