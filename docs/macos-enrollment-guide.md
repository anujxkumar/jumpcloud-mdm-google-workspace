# macOS: APNs and enrollment

## 1. APNs certificate (once, renew every year)
1. JumpCloud → **MDM → Apple MDM → Configure** → download the **CSR**.
2. Go to the **Apple Push Certificates Portal** with a **company-owned Apple Account** (shared IT mailbox; MFA device kept by IT, not one person).
3. **Create a certificate** → upload the CSR → download the `.pem`.
4. Upload the `.pem` to JumpCloud. Record: Apple Account, expiry date, where the MFA device is.
5. **Renewal:** use **Renew** for the same certificate with the **same Apple Account**. Creating a new one instead breaks every enrolled Mac.

## 2. Enrollment options
| Option | When | How |
|---|---|---|
| **Automated Device Enrollment (ADE)** | Macs bought through Apple / an authorized reseller and in Apple Business Manager | ABM → add JumpCloud as MDM server (token exchange) → assign devices → enrollment at Setup Assistant (or wipe/reinstall for existing Macs) |
| **User-approved enrollment** | Existing Macs not in ABM | Install agent → user downloads the enrollment profile from the JumpCloud prompt → **System Settings → Privacy & Security → Profiles → Install** |

User-approved enrollment can't make the profile non-removable. Track devices that drop out (see device report).

## 3. Check on the Mac
Run [`scripts/macos/check-jc-endpoint.sh`](../scripts/macos/check-jc-endpoint.sh) or:
~~~bash
profiles status -type enrollment   # "MDM enrollment: Yes (User Approved)" or via DEP
fdesetup status                    # FileVault is On.
~~~

## 4. FileVault
Policy with **defer** → user is prompted at next logout/login. After enabling, the console should show the recovery key for the device. If not, the key wasn't escrowed. Disable and re-enable through the policy.

## Testing without a Mac
Hyper-V can't run macOS, and macOS VMs on non-Apple hardware are unsupported and unreliable. Use a real client Mac (with the client's admin present) or rent a cloud Mac for POC testing.
