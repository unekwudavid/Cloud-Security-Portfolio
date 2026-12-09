warning: in the working copy of '03-Enterprise-NHI-Security/README.md', LF will be replaced by CRLF the next time Git touches it
[1mdiff --git a/03-Enterprise-NHI-Security/README.md b/03-Enterprise-NHI-Security/README.md[m
[1mindex 53a6ccf..b7adc31 100644[m
[1m--- a/03-Enterprise-NHI-Security/README.md[m
[1m+++ b/03-Enterprise-NHI-Security/README.md[m
[36m@@ -3,7 +3,7 @@[m
 **Organization:** Mustard Innovations  [m
 **Project:** Enterprise NHI Security & Governance  [m
 **Role:** Identity Security Engineer  [m
[31m-**Environment:** Simulated enterprise environment  [m
[32m+[m[32m**Environment:** Simulated enterprise environment[m
 **Status:** Foundation in progress[m
 [m
 ---[m
[36m@@ -190,3 +190,134 @@[m [mThe project will demonstrate:[m
 **Organization:** Mustard Innovations  [m
 **Repository:** Cloud-Security-Projects  [m
 **Project Directory:** `03-Enterprise-NHI-Security`[m
[32m+[m
[32m+[m
[32m+[m[32m## 13. NHI-001 — Enterprise Workload Identity Inventory[m
[32m+[m
[32m+[m[32m**Ticket:** `NHI-001`[m
[32m+[m[32m**Implementation:** PowerShell 7 and Microsoft Graph SDK[m
[32m+[m[32m**Environment:** Simulated Mustard Innovations Entra ID Free tenant[m
[32m+[m[32m**Current workflow stage:** Review[m
[32m+[m
[32m+[m[32m### Implementation delivered[m
[32m+[m
[32m+[m[32mA reusable, read-only workload identity discovery workflow was implemented using separate discovery functions and an orchestration script.[m
[32m+[m
[32m+[m[32mKey components:[m
[32m+[m
[32m+[m[32m- `automation/discovery/Get-MI-NHIInventory.ps1`[m
[32m+[m[32m- `automation/discovery/Invoke-MI-NHIInventory.ps1`[m
[32m+[m[32m- `docs/runbooks/NHI-discovery-runbook.md`[m
[32m+[m[32m- `architecture/nhi-discovery-flow.mmd`[m
[32m+[m
[32m+[m[32m### Validated discovery results[m
[32m+[m
[32m+[m[32mThe latest validated inventory execution on 05 December 2026 discovered:[m
[32m+[m
[32m+[m[32m| Metric | Result |[m
[32m+[m[32m|---|---:|[m
[32m+[m[32m| Application registrations | 4 |[m
[32m+[m[32m| Service principals | 207 |[m
[32m+[m[32m| Application owner relationships | 0 |[m
[32m+[m[32m| Service principal owner relationships | 3 |[m
[32m+[m[32m| Successfully resolved user owner profiles | 1 |[m
[32m+[m[32m| Identified service principal owners | 2 |[m
[32m+[m[32m| Owner profile resolution errors | 0 |[m
[32m+[m[32m| Declared application permission records | 7 |[m
[32m+[m[32m| Raw delegated permission grants | 11 |[m
[32m+[m[32m| Resolved delegated permission scopes | 75 |[m
[32m+[m[32m| Granted application permissions (app-role assignments) | 0 |[m
[32m+[m
[32m+[m[32mOwner resolution distinguishes user and service principal owners and records resolution outcomes. The owner-resolution defect identified during testing was corrected and validated.[m
[32m+[m
[32m+[m[32mCredential metadata collection includes expiry assessment without exporting credential secrets or private key material. The credential expiry calculation defect identified during testing was corrected and documented in the discovery runbook.[m
[32m+[m
[32m+[m[32m### Permission discovery validation[m
[32m+[m
[32m+[m[32mApplication-declared permissions, delegated permission grants, and granted application permissions are collected and assessed as separate permission categories.[m
[32m+[m
[32m+[m[32mDirect app-role assignment discovery was executed across all 207 service principals:[m
[32m+[m
[32m+[m[32m- 207 service principals queried successfully.[m
[32m+[m[32m- 0 query failures.[m
[32m+[m[32m- 0 granted application permission assignments returned.[m
[32m+[m
[32m+[m[32mThe granted-application-permissions CSV was not generated because the resulting dataset was empty. This is expected output behavior and does not indicate that the discovery query was skipped.[m
[32m+[m
[32m+[m[32mA zero app-role assignment result must not be interpreted as an absence of all permission exposure. Declared application permissions and delegated permission grants remain separate inventory findings requiring contextual review.[m
[32m+[m
[32m+[m[32m### Ownership accountability review[m
[32m+[m
[32m+[m[32mSelected ownership relationships were examined beyond the aggregate inventory counts.[m
[32m+[m
[32m+[m[32m- The Microsoft Graph Command Line Tools service principal returned no directly assigned owner in the targeted Graph owner query. Its ownership and broad delegated permission grants require governance review.[m
[32m+[m[32m- The SharePoint Online Web Client Extensibility service principal had a service principal owner relationship pointing to Office 365 SharePoint Online. The owner service principal was reported as disabled; human accountability was not established.[m
[32m+[m
[32m+[m[32mThese findings identify ownership and accountability questions. They do not independently establish malicious activity, compromise, or that an identity is invalid.[m
[32m+[m
[32m+[m[32m### Entra admin center reconciliation[m
[32m+[m
[32m+[m[32mThe inventory counts were independently reconciled against the Entra admin center on 06 December 2026:[m
[32m+[m
[32m+[m[32m| Inventory category | Microsoft Graph | Entra admin center |[m
[32m+[m[32m|---|---:|---:|[m
[32m+[m[32m| Application registrations | 4 | 4 |[m
[32m+[m[32m| Enterprise applications (service principals) | 207 | 207 |[m
[32m+[m
[32m+[m[32mThis is count-level reconciliation. Attribute-level comparison of every inventory record against the portal has not been completed.[m
[32m+[m
[32m+[m[32m### Generated inventory[m
[32m+[m
[32m+[m[32mLatest validated inventory prefix:[m
[32m+[m
[32m+[m[32m`MI-NHI-Inventory-20261205-171757`[m
[32m+[m
[32m+[m[32mOutput location:[m
[32m+[m
[32m+[m[32m`reports/inventory/`[m
[32m+[m
[32m+[m[32mThe execution generated a structured JSON inventory, execution log, and CSV reports for the discovered inventory categories. The granted-application-permissions CSV was not generated because no app-role assignment records were returned.[m
[32m+[m
[32m+[m[32m### Evidence and outstanding review items[m
[32m+[m
[32m+[m[32mEvidence is maintained under `evidence/ticket-001/`, including:[m
[32m+[m
[32m+[m[32m- `entra-app-registration-portal-validation.png`[m
[32m+[m[32m- `service-principal-portal-validation.png`[m
[32m+[m[32m- `direct-app-role-assignment-validation.png`[m
[32m+[m[32m- `NHI-015-nhi-ownership-analysis.png.png`[m
[32m+[m[32m- `service-principal-owner-accountability-validation.png`[m
[32m+[m
[32m+[m[32mThe dedicated screenshot of the direct Microsoft Graph owner query for Microsoft Graph Command Line Tools has not yet been captured. Its zero-owner result is documented in the inventory findings; the direct-query screenshot remains outstanding.[m
[32m+[m
[32m+[m[32mRemaining review activities include:[m
[32m+[m
[32m+[m[32m- Complete attribute-level reconciliation where required by the acceptance criteria.[m
[32m+[m[32m- Review outstanding evidence coverage against the original ticket requirements.[m
[32m+[m[32m- Review ownership findings and permission exposure in their tenant context.[m
[32m+[m[32m- Complete the ticket's formal acceptance and review process before closure.[m
[32m+[m
[32m+[m[32mEntra ID Free licensing limits the availability of some premium identity governance capabilities.[m
[32m+[m
[32m+[m[32m### Security boundaries[m
[32m+[m
[32m+[m[32m- Discovery remains read-only.[m
[32m+[m[32m- No identity, owner relationship, permission assignment, or credential was modified.[m
[32m+[m[32m- Credential values and private key material are not exported.[m
[32m+[m[32m- Permission discovery results are not treated as proof of malicious activity.[m
[32m+[m[32m- Missing ownership requires governance review and contextual assessment.[m
[32m+[m[32m- Inventory reports are security-sensitive and must be handled accordingly.[m
[32m+[m
[32m+[m[32m### ISO/IEC 27001:2022 alignment[m
[32m+[m
[32m+[m[32mNHI-001 contributes implementation evidence toward selected controls:[m
[32m+[m
[32m+[m[32m- A.5.9 — Inventory of information and other associated assets.[m
[32m+[m[32m- A.5.16 — Identity management.[m
[32m+[m[32m- A.5.17 — Authentication information.[m
[32m+[m[32m- A.5.18 — Access rights.[m
[32m+[m[32m- A.8.2 — Privileged access rights.[m
[32m+[m[32m- A.8.15 — Logging.[m
[32m+[m[32m- A.8.16 — Monitoring activities.[m
[32m+[m
[32m+[m[32mThis is project-level implementation evidence, not an ISO 27001 certification or independent control-effectiveness assessment.[m
