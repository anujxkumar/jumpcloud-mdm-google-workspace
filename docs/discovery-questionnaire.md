# JumpCloud implementation: client discovery questionnaire

Send before scoping. Sections 1–5 go to the client as a form; sections 6–7 are covered on the scoping call.

## 1. Devices & OS
1. Total devices and the split by Windows / macOS / Linux / mobile? Exact count of **users** and **machines**?
2. OS versions in use?
3. Company-owned, BYOD or mixed?
4. Any existing MDM (Intune, Jamf, Mosyle, Kandji…)?
5. Remote / distributed staff? Which countries?

## 2. Users & identity
6. Users in scope now and expected growth over 12 months?
7. Current identity provider (Google Workspace, Entra ID, Okta)?
8. How are onboarding and offboarding done today?
9. Role-based access needs (IT, HR, Finance…)?
10. Contractors or temporary users?

## 3. Google Workspace integration
11. Is Google Workspace the single source of truth for identities?
12. Sync direction: **Google → JumpCloud**, or JumpCloud as the master?
13. Google groups / OUs to map to JumpCloud groups?
14. Is Google SSO used for third-party apps? Keep it, or move it to JumpCloud?

## 4. Applications & SSO
15. Business applications in use (rough list)?
16. SSO required through JumpCloud?
17. LDAP / RADIUS needs (Wi-Fi, VPN, switches)?
18. MFA required for device login, apps, or both?

## 5. Security & compliance
19. Compliance requirements (ISO 27001, SOC 2, HIPAA, GDPR)?
20. Policies to enforce: disk encryption, screen lock, password, software restrictions?
21. Need patch status / inventory / device-health visibility?
22. Apps to push or block per group?

## 6. Operations
23. Who will be the JumpCloud admin?
24. Shared devices / kiosks?
25. Enrollment preference: zero-touch (ABM / Autopilot) or manual?

## 7. Delivery model & timeline
26. **Proof of concept on a few devices and hand over to your IT team, or full enrollment of all machines by us?**
27. Go-live date?
28. Phased (Mac first, then Windows) or all at once?
29. Internal IT involvement?
30. Admin / end-user training expected?

> Removed in practice: "remote support capability". The client already had an RMM agent.
