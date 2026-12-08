# macOS baseline policies (JumpCloud)

| Area | Setting | Value | Notes |
|---|---|---|---|
| Passcode | Min length / complexity | 8, alphanumeric | Match the Windows baseline |
| Screen lock | Idle → screen saver | 10 min, password immediately | |
| FileVault | Enable | On, **defer** to next login | "Defer" = the user is prompted at next login/logout instead of immediately; the recovery key escrows to JumpCloud |
| Firewall | Application firewall | On, stealth mode on | |
| Gatekeeper | Allowed sources | App Store + identified developers | |
| Software updates | Automatic install | On; deadline for critical updates | |
| Guest account | Disable | | |
| Auto-login | Disable | | |
| Remote login (SSH) | Disable | Unless required by IT | |

Prerequisite: a valid **APNs certificate** (renew yearly with the same Apple ID). Enrollment: ADE via Apple Business Manager where possible; otherwise a user-approved MDM profile.
