# NHI Engineering Ticket Workflow & Change Management

## 1. Purpose

Establish a consistent engineering workflow for NHI security
implementation, testing, documentation, and evidence collection.

## 2. Ticket Lifecycle

Open -> In Progress -> Testing -> Review -> Resolved

### Open
- Business requirement documented.
- Technical scope defined.
- Priority assigned.
- Security risk identified.
- ISO control applicability considered.

### In Progress
- Implementation begins.
- Configuration changes are documented.
- Relevant scripts and artifacts are version-controlled.
- Evidence is captured at meaningful milestones.

### Testing
- Acceptance criteria are tested.
- Expected and actual results are recorded.
- Failed tests are investigated.
- Security implications are assessed.
- Remediation is documented.

### Review
- Implementation reviewed.
- Permissions and security implications assessed.
- Evidence checked for completeness.
- Documentation reviewed.
- Outstanding findings recorded.

### Resolved
A ticket may be resolved only when:
- Acceptance criteria are satisfied.
- Required testing is completed.
- Evidence is available.
- Documentation is updated.
- Review findings are addressed or formally accepted.
- Closure status is recorded.

## 3. Change Management

Changes affecting identity security must be traceable to a ticket.

### Before implementation
- Identify affected identities and resources.
- Assess security and operational impact.
- Define rollback or recovery approach.
- Obtain appropriate authorization for material changes.

### During implementation
- Use least-privileged permissions.
- Prefer read-only discovery before modification.
- Record commands and configuration changes.
- Avoid unapproved production changes.
- Protect credentials and sensitive information.

### After implementation
- Validate the change.
- Record actual results.
- Capture relevant evidence.
- Update documentation.
- Record review and closure decisions.

## 4. Remediation Approval

Potentially disruptive changes require explicit approval
before execution.

Examples:
- Removing application permissions.
- Disabling service principals.
- Deleting application registrations.
- Rotating active credentials.
- Changing production federation settings.

Discovery and reporting activities should remain read-only
unless a ticket explicitly authorizes a change.

## 5. Evidence Requirements

Evidence should be:
- Relevant to a specific acceptance criterion.
- Traceable to a ticket.
- Captured from the actual implementation or test.
- Redacted where sensitive information appears.
- Stored under the corresponding evidence directory.

Evidence types:
- Screenshots.
- Sanitized command output.
- Logs.
- Reports.
- Test results.
- Architecture diagrams.
- Review records.

## 6. Git and Version Control

- Changes must be attributable to a ticket.
- Commit messages should reference the ticket ID.
- Secrets must never be committed.
- Existing project changes must not be overwritten.
- Review changes before committing.
- Do not commit generated sensitive reports without sanitization.

Example commit message:

feat(NHI-001): implement read-only workload identity inventory

## 7. Ticket Closure

Closure record must include:
- Final implementation summary.
- Acceptance criteria results.
- Test outcomes.
- Evidence references.
- Documentation updates.
- ISO control implementation status.
- Known limitations.
- Review decision.
- Final ticket status.

## 8. Engineering Review Principles

Reviewers should assess:
- Correctness.
- Least privilege.
- Security risks.
- Operational impact.
- Error handling.
- Logging.
- Secret exposure.
- Test coverage.
- Documentation quality.
- Evidence integrity.

## 9. Simulated Environment Disclaimer

This workflow is used in a simulated Mustard Innovations
engineering environment.

Project documentation must distinguish portfolio implementation,
simulation, design-only controls, and actual operational evidence.
