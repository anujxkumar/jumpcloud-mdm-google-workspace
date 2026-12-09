# Google Workspace → JumpCloud directory sync

You need: Google Workspace **super admin**, JumpCloud **admin with billing/integration rights**.

## 1. Plan the mapping first
| Google | JumpCloud | Notes |
|---|---|---|
| Users in OU `/Staff` | Users | Exclude service accounts and shared mailboxes (sync only the OUs/groups you choose) |
| Group `it@` | User group `IT-Admins` | Used to bind admin-only policies |
| Group `all-staff@` | User group `All-Staff` | Device ownership / policy scope |

## 2. Start the integration (JumpCloud)
1. **JumpCloud admin console → Directory Integrations → Google Workspace → + (add)**.
2. Name it, then **Authorize sync** → sign in as the Google super admin → **Allow**.

## 3. If Google blocks the app
Google Admin console → **Security → Access and data control → API controls → Manage third-party app access**
→ find JumpCloud (search by the client ID shown in JumpCloud) → **Change access → Trusted** → Save. Retry the authorization.

## 4. Domain-wide delegation (if JumpCloud asks for it)
Google Admin → **Security → Access and data control → API controls → Manage domain-wide delegation → Add new**
- **Client ID:** the one JumpCloud shows on the integration page
- **OAuth scopes:** the exact comma-separated list JumpCloud shows (read-only directory scopes for users, groups and members; more if you enable password sync)
- **Authorize**. It can take a few minutes, occasionally longer, to work.

## 5. Choose what to import
JumpCloud → the Google integration → **Users / Groups** tabs
- Select the groups to sync (prefer groups over "all users").
- **Import** → new users arrive as *pending activation* or *active* depending on your settings.
- Decide password handling: users set a JumpCloud password via the activation email, or (if licensed) password sync from Google.

## 6. Check
- Create a test user in Google in a synced group → appears in JumpCloud after the next sync.
- Suspend that user in Google → state changes in JumpCloud as configured (suspend vs leave).
- Record in the close-out documentation: sync interval, the groups synced, who to call when DWD is revoked.
