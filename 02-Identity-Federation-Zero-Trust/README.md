# Project 2 – Identity Federation & Zero Trust Platform

![Project 2 hero banner](./diagrams/project%202%20hero%20image.png)

An enterprise identity federation and application security project demonstrating how workforce identities authenticate to enterprise applications through Microsoft Entra ID and Okta, with application-level authorization, SCIM provisioning, and secure application connectivity.

Built within a fictional Mustard Innovations environment, this project extends the identity lifecycle foundation established in Project 1 into enterprise application authentication, federation, authorization, and provisioning.

The implementation demonstrates practical IAM engineering across identity providers, federation protocols, application security, lifecycle automation, troubleshooting, and technical documentation.

---

## 1. Executive Summary

Project 2 implements an identity federation and application security platform centered on the **MI Expense Portal**, a Node.js/Express enterprise application.

The platform integrates two identity providers:

- **Microsoft Entra ID:** OpenID Connect (OIDC) / OAuth 2.0 authentication.
- **Okta:** SAML 2.0 federation and Single Sign-On (SSO).

The application processes authenticated identity information, maintains user sessions, maps identities to application roles, and enforces role-based authorization on protected endpoints.

The project also includes SCIM 2.0 provisioning endpoints, Cloudflare Tunnel connectivity for externally accessing the locally hosted application, and validation of authentication, authorization, and provisioning workflows.

The implementation emphasizes least privilege, explicit authorization, fail-closed behavior, troubleshooting, and evidence-based validation.

---

## 2. Project Status

| Capability | Status |
|---|---|
| Microsoft Entra ID integration | ✅ Implemented |
| OAuth 2.0 / OpenID Connect | ✅ Implemented |
| Entra ID application authentication | ✅ Validated |
| SAML 2.0 federation | ✅ Implemented |
| Okta Identity Provider integration | ✅ Implemented |
| Okta SAML application federation | ✅ Validated |
| Multi-IdP authentication | ✅ Validated |
| Authentication callback handling | ✅ Implemented |
| Application session management | ✅ Implemented |
| Application RBAC | ✅ Implemented |
| Employee / Manager / Finance / Administrator personas | ✅ Implemented |
| Protected endpoint authorization | ✅ Validated |
| Authorized / unauthorized HTTP response testing | ✅ Validated |
| SCIM 2.0 provisioning endpoints | ✅ Implemented |
| SCIM API validation | ✅ Tested |
| Identity lifecycle integration | ✅ Implemented |
| Group-based entitlement governance | ✅ Implemented |
| Access Reviews | ✅ Implemented |
| Enterprise application governance | ✅ Implemented |
| Application permission governance | ✅ Implemented |
| PIM / privileged access governance | ✅ Implemented |
| Device governance model | ✅ Designed |
| Cloudflare Tunnel connectivity | ✅ Implemented |
| Cloudflare Access policies | 🔄 Future enhancement |
| Centralized monitoring and detections | 🔄 Future enhancement |
| Terraform infrastructure automation | 🔄 Future enhancement |
| CI/CD automation | 🔄 Future enhancement |

---

## 3. What I Built

### 3.1 Enterprise Identity Federation

Implemented a multi-identity authentication architecture supporting separate enterprise identity providers.

**Microsoft Entra ID**
- OIDC/OAuth 2.0 authentication.
- Application registration and authentication configuration.
- Authentication callback handling.
- Claims-based identity processing.
- Authenticated application sessions.

**Okta**
- SAML 2.0 application federation.
- SAML authentication configuration and callback integration.
- Identity assertion processing.
- Application session establishment.
- Authentication policy configuration and troubleshooting.

The application supports authentication through either identity provider while maintaining a centralized application authorization model.

### 3.2 MI Expense Portal

Developed an enterprise-style expense application using Node.js and Express.js to demonstrate identity federation and application security.

Application capabilities include:

- Federated authentication.
- Session-based identity context.
- Application role mapping.
- Protected application endpoints.
- Authorization middleware.
- SCIM 2.0 REST endpoints.
- Authentication and authorization validation.
- External application connectivity through Cloudflare Tunnel.

### 3.3 Application RBAC

Implemented application-level authorization for four personas:

| Persona | Access Model |
|---|---|
| Employee | Employee-authorized application resources |
| Manager | Manager-authorized application resources |
| Finance | Finance-specific application resources |
| Administrator | Administrative application resources |

Authorization is enforced using identity information, role mappings, session context, and Express middleware.

The implementation follows a fail-closed model: missing, invalid, or insufficient authorization information does not grant protected access.

### 3.4 SCIM 2.0 Provisioning

Implemented SCIM 2.0 REST endpoints within the MI Expense Portal to support standardized identity lifecycle operations.

Capabilities include:

- SCIM user resource handling.
- User creation and retrieval.
- User update operations.
- User lifecycle management.
- Provisioning API validation.
- Integration with application identity records.

The provisioning implementation supports the project's broader Joiner-Mover-Leaver and identity lifecycle management objectives.

### 3.5 Cloudflare Tunnel Connectivity

Configured Cloudflare Tunnel to expose the locally hosted MI Expense Portal through external HTTPS connectivity.

This provides a practical way to test application authentication and federation from outside the local application environment without directly opening inbound application ports.

Cloudflare Access policies, centralized monitoring, and infrastructure automation remain separate roadmap enhancements.

---

## 4. Architecture

![Project 2 high-level architecture](./diagrams/architecture/project-2-high-level.png)

### Complete Identity Federation Architecture

![Identity Federation and Zero Trust Platform](./architecture/identity-federation-zero-trust-platform.png)

The architecture includes:

- Microsoft Entra ID OIDC/OAuth 2.0 authentication.
- Okta SAML 2.0 federation.
- MI Expense Portal authentication routes.
- Authentication callback processing.
- Application session management.
- Identity claims and role mapping.
- Authorization middleware.
- Protected application endpoints.
- SCIM 2.0 provisioning.
- Cloudflare Tunnel connectivity.
- Testing, validation, and documentation.

### Authentication Flow

1. Workforce user selects an identity provider.
2. Microsoft Entra ID or Okta authenticates the user.
3. The identity provider returns the authentication response to the application.
4. The application processes the authentication response.
5. The application establishes an authenticated session.
6. Identity information is mapped to application authorization context.
7. Authorization middleware evaluates access to protected resources.

### Authorization Flow

1. The authenticated session identifies the user.
2. Application identity and role information are evaluated.
3. The authorization middleware checks the required permissions.
4. Authorized requests proceed to protected application resources.
5. Unauthorized requests are denied.

---

## 5. Core Capabilities

### OIDC / OAuth 2.0

- Modern authentication through Microsoft Entra ID.
- OIDC authentication and application callback integration.
- Identity claims processing.
- Authenticated session establishment.
- Application access through federated identity.

![OAuth/OIDC authentication flow](./diagrams/architecture/oauth-oidc-authentication-flow.png)

### SAML 2.0

- Okta-based enterprise application federation.
- SAML authentication configuration.
- Assertion and identity attribute processing.
- Application callback integration.
- Session establishment after successful authentication.
- Authentication policy troubleshooting and remediation.

![SAML implementation architecture](./diagrams/architecture/SAML%20Implementation.png)

### SCIM 2.0

- Standardized identity provisioning endpoints.
- User lifecycle operations.
- Application identity record management.
- REST API provisioning validation.
- Identity lifecycle integration.

![SCIM provisioning architecture](./diagrams/architecture/SCIM.png)

### RBAC

- Explicit application role assignments.
- Employee, Manager, Finance, and Administrator personas.
- Role-based authorization middleware.
- Protected endpoint enforcement.
- Least-privilege access.
- Fail-closed authorization behavior.

![Application RBAC model](./diagrams/architecture/project-2-high-level.png)

### Identity Governance

- Group-based entitlements.
- Access reviews.
- Enterprise application governance.
- Application permission governance.
- Identity lifecycle governance.
- Privileged access governance through PIM alignment.

![Group-based access governance](./diagrams/architecture/group-based-access-governance.mmd.png)

### Privileged Identity Management

- Privileged access governance model.
- Administrative role management.
- Least-privilege administrative access.
- Privileged access control principles.

![PIM implementation](./diagrams/architecture/PIM%20Implementation.png)

### Zero Trust

- Identity-centered application access.
- Explicit authorization decisions.
- Least-privilege access enforcement.
- MFA and Conditional Access alignment.
- Device compliance and trust governance design.
- Secure external application connectivity.

![Zero Trust device governance model](./diagrams/architecture/zero-trust/Zero%20trust%20device%20governance%20model.png)

---

## 6. Security Decisions

| Security Principle | Implementation |
|---|---|
| Least Privilege | Access is granted through explicit authorization paths |
| Fail Closed | Missing or invalid role information does not authorize access |
| Strong Identity Assurance | MFA and identity risk controls are incorporated into the security model |
| Explicit Assignment | Application access is controlled through assignments and authorization rules |
| Separation of Duties | Application personas have distinct permission boundaries |
| Secure Federation | Authentication is delegated to configured identity providers |
| Session Security | Authenticated identity context is maintained through application sessions |
| Governed Exceptions | Device and access exceptions are designed to be documented and reviewed |
| Auditability | Authentication, authorization, and provisioning operations support investigation and traceability |

---

## 7. Validation & Evidence

The project includes implementation and validation evidence covering identity federation, authentication, application authorization, and provisioning.

### Microsoft Entra ID

- Application registration and configuration.
- OIDC authentication.
- Authentication callback validation.
- Identity claims and application session handling.

### Okta

- SAML application configuration.
- Identity provider integration.
- Authentication callback processing.
- Successful user authentication.
- Authentication policy troubleshooting and remediation.

### Application Authorization

- Employee and Manager authorization validation.
- Protected endpoint access testing.
- Authorized HTTP `200` responses.
- Unauthorized HTTP `403` responses.
- Role-based access enforcement.

### SCIM

- SCIM endpoint validation.
- User lifecycle API testing.
- Provisioning request and response validation.

### Connectivity

- Cloudflare Tunnel connectivity.
- External application access.
- Authentication testing through externally accessible application URLs.

### Evidence Examples

![SAML app registration overview](./screenshots/SAML/05-entra-idp-entra-setup.png)

![SAML role claim validation](./screenshots/SAML/07-attribute@claims.png)

![Successful SAML authentication](./screenshots/SAML/08-SAML-authentication-success.png)

![SAML unauthorized access response](./screenshots/SAML/06-manager-403.png)

![SCIM provisioning evidence](./diagrams/architecture/SCIM.png)

---

## 8. Repository Structure

```text
02-Identity-Federation-Zero-Trust/
│
├── README.md
│
├── applications/
│   └── enterprise-apps/
│       └── mi-expense-portal/
│           ├── config/
│           ├── middleware/
│           ├── routes/
│           ├── scim/
│           ├── tests/
│           ├── public/
│           ├── views/
│           ├── app.js
│           └── package.json
│
├── architecture/
│   └── identity-federation-zero-trust-platform.mmd
│
├── automation/
├── diagrams/
│   ├── architecture/
│   └── project 2 hero image.png
│
├── documentation/
│   ├── implementation/
│   ├── authentication/
│   └── security/
│
├── federation/
├── infrastructure/
├── monitoring/
├── provisioning/
├── screenshots/
│   └── SAML/
│
└── security/
```

---

## 9. Detailed Documentation

This README provides a portfolio-level overview. Detailed implementation procedures, troubleshooting notes, and validation records are maintained in dedicated documentation files.

### Architecture and Technical References

- [Project Charter](./documentation/Project-Charter.md)
- [Business Requirements](./documentation/Business-Requirements.md)
- [Application Identity Foundation](./documentation/implementation/01-Application-Identity-Foundation.md)
- [OAuth/OIDC Implementation](./documentation/authentication/OAuth/oauth-oidc-implementation.md)
- [SAML Implementation](./documentation/authentication/SAML/01-SAML-Implementation.md)
- [Application RBAC](./documentation/authentication/SAML/02-Application-RBAC.md)
- [Access Reviews](./documentation/security/Access-Review.md)
- [Conditional Access Design](./documentation/security/Conditional-Access-Design.md)
- [Enterprise Application Governance](./documentation/identity%20governance/enterprise-application-governance.md)
- [Privileged Identity Management](./documentation/security/Privileged-Identity-Management(PIM).md)

### Supporting Architecture Views

![OAuth/OIDC authentication flow](./diagrams/architecture/oauth-oidc-authentication-flow.png)

![Group-based access governance](./diagrams/architecture/group-based-access-governance.mmd.png)

---

## 10. Project Outcome

Project 2 demonstrates a practical enterprise identity federation and application security implementation integrating Microsoft Entra ID and Okta with a Node.js/Express application.

The platform supports federated authentication through OIDC/OAuth 2.0 and SAML 2.0, application session management, role-based authorization, SCIM 2.0 provisioning endpoints, and externally accessible application connectivity through Cloudflare Tunnel.

The implementation validates authentication and authorization behavior, including successful access for authorized identities and denied access for insufficient permissions.

The project demonstrates hands-on capabilities in:

- Enterprise identity federation.
- Microsoft Entra ID and Okta integration.
- SAML 2.0 and OIDC authentication.
- Application-level RBAC.
- SCIM provisioning and identity lifecycle management.
- Authentication and authorization troubleshooting.
- API testing and validation.
- Cloud application connectivity.
- Security architecture documentation and evidence management.

### Future Enhancements

The next roadmap stages extend this implementation through:

- Cloudflare Zero Trust Access policies.
- Centralized identity and application monitoring.
- Terraform infrastructure automation.
- CI/CD integration and automated validation.

**Project 2 milestone: Identity Federation & Application Authorization — Implemented and Validated.**