# JumpCloud MDM rollout (Windows + macOS) with Google Workspace as the identity source

> **Use this when:** a cloud-only SMB (no on-prem AD, mail on Google Workspace) needs device management and baseline security on mixed Windows and Mac.
> **Platforms:** JumpCloud (Platform Essentials tier or higher), Google Workspace, Windows 10/11 Pro+, macOS  ·  **Effort:** ~48 h across 5 milestones (≈80–90 devices)  ·  **Risk:** Medium

> [!NOTE]
> **In plain words:** A small company with no servers, using Google Workspace for email, still needs to keep its Windows PCs and Macs secure. JumpCloud manages both from one web console. This guide rolls it out: users synced from Google, devices enrolled, and basic security settings switched on.
>
> **Who it helps:** Cloud-only small businesses with a mix of Windows and Mac.  
> **What you end up with:** Every device managed and secured from one place.  
> **Real-world size:** About 48 hours across 5 milestones, for roughly 80–90 devices.

**At a glance**

```mermaid
flowchart LR
  GW["Google Workspace<br/>identities"] --> JC["JumpCloud<br/>directory + MDM"]
  JC --> W["Windows PCs"]
  JC --> M["Macs"]
  JC -.-> P["Policies: disk encryption,<br/>updates, screen lock"]
```

## Contents
- [Repository contents](#repository-contents)
- [1. Overview & scope](#1-overview--scope)
- [2. Review / discovery](#2-review--discovery)
- [3. Planning](#3-planning)
- [4. Deployment / configuration](#4-deployment--configuration)
- [5. Validation & testing](#5-validation--testing)
- [6. Rollback](#6-rollback)
- [7. Findings & exceptions](#7-findings--exceptions)
- [8. Lessons learned](#8-lessons-learned)
- [9. Close-out](#9-close-out)
- [References](#references)

## Repository contents
| Path | What it is |
|---|---|
| [`docs/discovery-questionnaire.md`](docs/discovery-questionnaire.md) | Send to the client before scoping |
| [`docs/google-workspace-sync-step-by-step.md`](docs/google-workspace-sync-step-by-step.md) | Google Admin + JumpCloud screens for directory sync, trust and domain-wide delegation |
| [`docs/windows-enrollment-guide.md`](docs/windows-enrollment-guide.md) | Agent install, MDM enrollment check, policy binding, OMA-URI troubleshooting |
| [`docs/macos-enrollment-guide.md`](docs/macos-enrollment-guide.md) | APNs certificate, ADE vs user-approved enrollment, FileVault escrow check |
| [`docs/macos-baseline.md`](docs/macos-baseline.md) | macOS policy baseline |
| [`policies/windows-oma-uri-password-policy.csv`](policies/windows-oma-uri-password-policy.csv) | Ready-to-enter OMA-URI rows |
| [`scripts/Get-JcDeviceReport.ps1`](scripts/Get-JcDeviceReport.ps1) | JumpCloud PowerShell module: device inventory, last contact, disk encryption, stale devices → CSV |
| [`scripts/windows/Test-JcEndpoint.ps1`](scripts/windows/Test-JcEndpoint.ps1) | On a Windows PC: agent service, MDM enrollment, applied DeviceLock values, BitLocker |
| [`scripts/macos/check-jc-endpoint.sh`](scripts/macos/check-jc-endpoint.sh) | On a Mac: agent, MDM enrollment, FileVault, firewall, Gatekeeper |
| [`templates/status-report.md`](templates/status-report.md) | Weekly status report: completed / pending / blockers |

---

## 1. Overview & scope
| In scope | Out of scope (as delivered) |
|---|---|
| Google Workspace → JumpCloud user/group sync, Windows + Mac MDM enrollment, baseline security policies, POC → full rollout, admin training, close-out | SSO, LDAP, RADIUS, JumpCloud MFA, replacing the existing RMM |

---

## 2. Review / discovery
Send [`discovery-questionnaire.md`](docs/discovery-questionnaire.md). The answers that shaped this project:
- ~83 devices (≈54 Windows / 29 Mac), all company-owned, no existing MDM
- Google Workspace = **master identity**, syncing into JumpCloud
- RMM already in place for remote support, so it stays (the remote-support question was removed)
- **POC first** (5 Windows + 5 Mac), then the client's IT decides on full rollout

**Scope expanders to watch:** SSO apps, LDAP/RADIUS for Wi-Fi/VPN, compliance frameworks (SOC 2/ISO), hardware MFA keys, Macs not in Apple Business Manager (enrollment becomes manual).

---

## 3. Planning

### Package selection
Compare only the tiers the client can actually buy (check the current offering, which changes). Pick the **lowest tier that includes full Windows + Mac MDM, APNs enrollment and Google Workspace directory sync** for the user count.

### Milestones (example)
| # | Milestone | Hours |
|---|---|---|
| 1 | Discovery & design | 6 |
| 2 | Tenant setup + Google sync + groups | 8 |
| 3 | Windows POC: enrollment + policies | 12 |
| 4 | macOS POC: APNs + enrollment + policies | 12 |
| 5 | Rollout support, training, close-out | 10 |

### Prerequisites
JumpCloud admin, Google Workspace super admin, an **Apple ID for the APNs certificate** (a company-owned account, not personal), license purchased **before the trial ends**.

---

## 4. Deployment / configuration

### Phase 1 — Google Workspace directory sync
1. JumpCloud → Directory Integrations → Google Workspace → authorize.
2. If Google shows **"This app is blocked"**: Google Admin → Security → API controls → **Manage third-party app access** → set JumpCloud to **Trusted**.
3. Configure **Domain-Wide Delegation** with the client ID JumpCloud provides and the read-only directory scopes:
   `https://www.googleapis.com/auth/admin.directory.user.readonly`, `…/admin.directory.group.readonly`, `…/admin.directory.group.member.readonly`
4. Import users; map Google groups to JumpCloud groups.

Every Google Admin and JumpCloud screen for this phase: [`docs/google-workspace-sync-step-by-step.md`](docs/google-workspace-sync-step-by-step.md).

### Phase 2 — Windows
1. Create a device group `Windows-POC`.
2. Install the agent; confirm **MDM Status: Enrolled** (Devices → device → details). **OMA-URI policies apply only to MDM-enrolled devices, not agent-only ones.**
3. Built-in policies: screen lock, BitLocker, firewall, Windows Update, app restrictions.
4. Password policy via a **Custom OMA-URI** policy, see [`windows-oma-uri-password-policy.csv`](policies/windows-oma-uri-password-policy.csv).
5. Check a POC PC locally (run as administrator): agent service, MDM enrollment, applied DeviceLock values, BitLocker:
   ```powershell
   .\scripts\windows\Test-JcEndpoint.ps1
   ```

Agent install, enrollment check and OMA-URI troubleshooting in detail: [`docs/windows-enrollment-guide.md`](docs/windows-enrollment-guide.md).

### Phase 3 — macOS
1. Generate the **APNs certificate** (JumpCloud CSR → Apple Push Certificates Portal → upload). Record the Apple ID and the renewal date (yearly).
2. Enroll the POC Macs (ADE via ABM if available; otherwise a user-approved enrollment profile).
3. Apply the [`macos-baseline.md`](docs/macos-baseline.md) policies.
4. Check a POC Mac locally: agent, MDM enrollment, FileVault, firewall, Gatekeeper:
   ```bash
   sudo bash ./scripts/macos/check-jc-endpoint.sh
   ```

APNs, ADE vs user-approved enrollment and the FileVault escrow check in detail: [`docs/macos-enrollment-guide.md`](docs/macos-enrollment-guide.md).

### Phase 4 — Rollout
The client's IT enrolls the remaining devices in waves using the enrollment guides; policies are bound by group. Track progress weekly with the device report and [`templates/status-report.md`](templates/status-report.md):
```powershell
Install-Module JumpCloud -Scope CurrentUser
Connect-JCOnline -JumpCloudApiKey (Read-Host 'API key' -AsSecureString | ConvertFrom-SecureString -AsPlainText)
# OS, agent version, last contact, disk encryption, stale devices
.\scripts\Get-JcDeviceReport.ps1 -StaleDays 14 | Export-Csv jc-devices.csv -NoTypeInformation
```

---

## 5. Validation & testing
| Test | Expected |
|---|---|
| New Google user | Appears in JumpCloud at the next sync, in the right group |
| Windows POC device | Policy results "Applied" per OMA-URI row |
| Weak password on Windows | Rejected |
| Mac: FileVault | Prompt at next login (or deferred, see macOS baseline) |
| Lost-device drill | Lock / wipe command reaches the device |

---

## 6. Rollback
Unbind the policy from the group (settings stop enforcing; some, such as BitLocker, stay on the device). Remove the device from MDM to unenroll it.

---

## 7. Findings & exceptions
| # | Symptom | Root cause | Fix |
|---|---|---|---|
| F1 | Google authorization: "app blocked" | JumpCloud not trusted in Google API controls | Trusted the app + DWD scopes |
| F2 | Custom password policy result **Failed**; all rows `200 OK` except `DevicePasswordExpiration` → `500 CommandFailed` | One failing row marks the whole policy failed. Typical causes: data type sent as string instead of integer, or a conflict with the local/edition password policy for that account type | **Open item:** deploy the expiration as a separate profile, confirm the data type is Integer, and re-test on a clean device |
| F3 | Lockout duration not settable via OMA-URI | The `DeviceLock` CSP has no lockout-duration node | Use the built-in JumpCloud password policy for the duration |
| F4 | macOS testing impossible on Windows hosts | Hyper-V can't run macOS guests; a VirtualBox macOS VM hung at the Apple logo after every documented tweak | Abandoned the VM; plan to test on a real client Mac with their admin present, or rent a cloud Mac |
| F5 | Rollout stalled | **Trial expired** before the license was purchased | Status report flagged the license as the blocker |

**Exception:** the RMM agent remains for remote support. JumpCloud remote assist was deliberately not used.

---

## 8. Lessons learned
1. Put **"license purchased by <date>"** in the SOW prerequisites. Trials end mid-project.
2. Verify **MDM enrolled**, not just agent installed, before debugging policies.
3. Build OMA-URI profiles **one setting per row** and read the per-row status. One bad row fails the whole policy.
4. Don't burn hours on macOS VMs. Get a real Mac or a cloud Mac on day one.
5. Use a company Apple ID for APNs and record the renewal date. An expired APNs certificate breaks every Mac.

## 9. Close-out
- [ ] Runbook and enrollment guides (Windows / Mac) given to the client's IT
- [ ] Policy inventory exported (policy name, bound group, settings)
- [ ] APNs record: Apple ID, certificate UID, renewal date in the shared calendar
- [ ] Admin training session delivered
- [ ] Final status report: completed / pending / blockers ([`templates/status-report.md`](templates/status-report.md))

---

## Symptoms and error messages this guide helps with

If you searched for one of these, you're in the right place:

- **Roll out JumpCloud MDM for a Google Workspace organisation**: End-to-end rollout plan.
- **JumpCloud agent fails to install on Windows or macOS**: Install methods and checks.
- **Sync Google Workspace users to JumpCloud**: Directory integration.
- **macOS MDM enrollment profile not installing**: Enrollment steps.

## References
**JumpCloud**
- [Google Workspace integration overview](https://jumpcloud.com/support/google-workspace-integration-overview) · [Use the integration](https://jumpcloud.com/support/google-workspace-sync) · [Configure attribute sync](https://jumpcloud.com/support/sync-user-attributes-with-google-workspace)
- [Create a device-level custom Windows MDM (OMA-URI) policy](https://jumpcloud.com/support/create-custom-windows-mdm-policy)
- [Get started: Apple MDM](https://jumpcloud.com/support/get-started-mdm) · [Set up Apple MDM (APNs)](https://jumpcloud.com/support/set-up-apple-mdm) · [Configure Automated Device Enrollment](https://jumpcloud.com/support/configure-ade)
- [Troubleshoot: MDM certificate renewal](https://jumpcloud.com/support/troubleshoot-mdm-certificate-renewal)
- [JumpCloud PowerShell module](https://github.com/TheJumpCloud/support)

**Apple**
- [Apple Push Certificates Portal](https://identity.apple.com/pushcert)

**Microsoft Learn (Windows CSPs used by the OMA-URI rows)**
- [Policy CSP: DeviceLock](https://learn.microsoft.com/windows/client-management/mdm/policy-csp-devicelock)
- [BitLocker CSP](https://learn.microsoft.com/windows/client-management/mdm/bitlocker-csp)
- [Policy configuration service provider](https://learn.microsoft.com/windows/client-management/mdm/policy-configuration-service-provider)
- [OMA DM protocol support (status codes such as 500)](https://learn.microsoft.com/windows/client-management/oma-dm-protocol-support)
