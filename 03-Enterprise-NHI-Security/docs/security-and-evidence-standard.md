# NHI Security, Evidence & Secrets-Handling Standard

## 1. Purpose

Define security requirements for credentials, identity data,
automation, evidence, and engineering artifacts within the
Mustard Innovations NHI Security project.

## 2. Secrets Classification

| Classification | Examples | Handling |
|---|---|---|
| Critical Secret | Access tokens, refresh tokens, private keys | Never commit or expose |
| Authentication Secret | Client secrets, passwords, API keys | Secure storage; never commit |
| Sensitive Identity Data | Tenant identifiers, privileged assignments, detailed inventory | Restrict access; sanitize before publishing |
| Internal Engineering Data | Scripts, architecture, sanitized reports | Version control permitted after review |
| Public Evidence | Sanitized screenshots, documentation | Publish only after security review |

## 3. Microsoft Graph Authentication

- Use approved Microsoft Graph authentication methods.
- Prefer delegated least-privileged scopes for interactive discovery.
- Request only permissions necessary for the ticket.
- Do not export, print, or commit access tokens.
- Avoid copying authentication headers into logs.
- Sign out when appropriate.
- Document permission requirements before requesting elevated access.

## 4. Application Credentials

- Prefer workload identity federation where supported.
- Avoid unnecessary long-lived client secrets.
- Use certificates or managed identity where appropriate and available.
- Track credential expiration metadata.
- Never commit private keys or client secrets.
- Rotate or revoke credentials only through approved change tickets.
- Never include secret values in reports or screenshots.

## 5. Git Security

Before committing:

- Review changed files.
- Inspect staged content.
- Verify .env files and secret artifacts are excluded.
- Check for tokens, private keys, client secrets, and credentials.
- Sanitize generated reports.
- Do not commit raw sensitive identity exports.

Recommended exclusions:

.env
.env.*
!.env.example
*.pem
*.pfx
*.p12
*.key
*.tfstate
*.tfstate.*
*.log
secrets/
private/
token-cache/

These exclusions are a baseline, not a substitute for security review.

## 6. GitHub Actions Security

- Prefer OIDC federation over stored cloud credentials.
- Apply least privilege to workflow permissions.
- Pin third-party actions to reviewed versions or commit SHAs.
- Use GitHub Secrets only where required.
- Do not print secrets in workflow output.
- Protect sensitive branches and review workflow changes.
- Never expose privileged credentials to untrusted pull requests.

## 7. Terraform State Security

Terraform state may contain sensitive resource attributes.

- Treat state files as sensitive.
- Never commit Terraform state to Git.
- Avoid printing state or sensitive outputs.
- Use secure remote state with appropriate access controls when available.
- Assess local state storage risks when remote state is unavailable.
- Do not apply changes without review and authorization.
- Avoid subscription-dependent resources until an Azure subscription exists.

## 8. Identity Inventory Protection

Inventory reports may reveal:

- Application ownership.
- Tenant identifiers.
- Permission assignments.
- Privileged application access.
- Credential expiration metadata.
- Security weaknesses.
- Internal naming conventions.

Requirements:

- Collect only data required by the ticket.
- Avoid exporting credential values.
- Sanitize tenant-specific data before public publication.
- Protect raw reports.
- Document retention and disposal requirements.
- Review screenshots for sensitive information before sharing.

## 9. Evidence Integrity

Evidence must:

- Be linked to a ticket.
- Reflect actual implementation or testing.
- Be captured at relevant milestones.
- Preserve useful technical context.
- Avoid exposing secrets or unnecessary personal information.
- Be clearly identified as simulated or portfolio evidence where appropriate.

Evidence filenames should include ticket ID and activity number.

Example:

NHI-001-01-inventory-discovery.png

## 10. Incident Handling

If credentials or sensitive data are exposed:

1. Stop further disclosure.
2. Identify the affected credential or artifact.
3. Revoke or rotate compromised credentials where authorized.
4. Remove exposure from accessible locations.
5. Assess Git history and external exposure.
6. Record the incident and remediation.
7. Validate that the exposure has been addressed.

Deleting a secret from the latest commit does not guarantee
its removal from Git history or external copies.

## 11. Security Review

Before ticket closure, assess:

- Secret exposure.
- Excessive permissions.
- Sensitive report handling.
- Logging safety.
- Git hygiene.
- Evidence sanitization.
- Compliance with the ticket's security requirements.

## 12. Project Security Commitment

This project follows secure engineering practices and
evidence-based control validation.

It does not claim production security effectiveness
or ISO 27001 organizational certification.
