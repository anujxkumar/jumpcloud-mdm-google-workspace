# Windows: agent, MDM enrollment and policies

## 1. Install the agent
- **Single device:** JumpCloud console → **Devices → + → Windows** → download the installer or copy the **PowerShell install command** (it contains your org's **connect key**; treat it like a password and don't paste it in tickets).
- **Many devices:** push the same command through the existing RMM (run as SYSTEM), 10–20 devices per wave.
- After install: device shows in **Devices** within minutes → **bind it to the user** (Users tab on the device) and add it to the device group (`Windows-POC`, later `Windows-All`).

## 2. Confirm MDM enrollment
Agent installed ≠ MDM enrolled. OMA-URI / custom MDM policies only apply to **MDM-enrolled** devices.
- Console: device → **Details → MDM status = Enrolled**.
- On the PC: **Settings → Accounts → Access work or school** shows the MDM connection; or run [`scripts/windows/Test-JcEndpoint.ps1`](../scripts/windows/Test-JcEndpoint.ps1).
- Not enrolled? Check the Windows edition (Home can't enroll) and that MDM is enabled for Windows in the JumpCloud MDM settings; then re-trigger enrollment from the device page.

## 3. Bind policies (order matters)
1. **Built-in** policies first (one at a time, on the POC group): screen lock, firewall, Windows Update, BitLocker.
2. Check **Policy results** on the device page: each should be *Success*.
3. **Custom OMA-URI** password policy last, from [`policies/windows-oma-uri-password-policy.csv`](../policies/windows-oma-uri-password-policy.csv).

## 4. OMA-URI troubleshooting
| Result | Meaning | What to do |
|---|---|---|
| `200 OK` for a row | Setting accepted | |
| `500 CommandFailed` for a row | Device rejected that node | Check data type (Integer vs String), value range, and whether the node is supported on that edition/build. Move the row to its own profile |
| `404 NotFound` | Node doesn't exist on that build | Check the Policy CSP documentation for the Windows version |
| Whole policy "Failed" | One row failed | Read per-row results; split profiles so one bad row can't fail the rest |

## 5. BitLocker
- Policy → BitLocker → enable, store recovery key in JumpCloud.
- Check: device page shows the recovery key; on the PC `manage-bde -status C:` shows *Protection On*.
