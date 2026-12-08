<#
.SYNOPSIS
  Local health check on a Windows PC managed by JumpCloud: agent, MDM enrollment, DeviceLock values, BitLocker.
  Run as administrator.
#>
$out = [ordered]@{}

# Agent
$svc = Get-Service -Name 'jumpcloud-agent' -ErrorAction SilentlyContinue
$out['Agent service'] = if ($svc) { $svc.Status } else { 'NOT INSTALLED' }

# MDM enrollments (EnrollmentState 1 = enrolled)
$enr = Get-ChildItem 'HKLM:\SOFTWARE\Microsoft\Enrollments' -ErrorAction SilentlyContinue |
    ForEach-Object { Get-ItemProperty $_.PSPath } |
    Where-Object { $_.ProviderID -and $_.EnrollmentState -eq 1 } |
    Select-Object ProviderID, UPN, EnrollmentType
$out['MDM enrollments'] = if ($enr) { ($enr | ForEach-Object { "$($_.ProviderID) ($($_.UPN))" }) -join '; ' } else { 'NONE (custom/OMA-URI policies will not apply)' }

# Applied DeviceLock policy values (written by the MDM stack)
$dl = Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\PolicyManager\current\device\DeviceLock' -ErrorAction SilentlyContinue
if ($dl) {
    foreach ($n in 'DevicePasswordEnabled','MinDevicePasswordLength','AlphanumericDevicePasswordRequired','MinDevicePasswordComplexCharacters','DevicePasswordHistory','MaxDevicePasswordFailedAttempts','DevicePasswordExpiration') {
        $out["DeviceLock/$n"] = if ($null -ne $dl.$n) { $dl.$n } else { '(not set)' }
    }
} else { $out['DeviceLock'] = 'No MDM DeviceLock values' }

# Local password policy view
$na = net accounts
$out['net accounts: min length'] = ($na | Select-String 'Minimum password length').ToString().Split(':')[-1].Trim()
$out['net accounts: max age']    = ($na | Select-String 'Maximum password age').ToString().Split(':')[-1].Trim()

# BitLocker / firewall
$bl = Get-BitLockerVolume -MountPoint $env:SystemDrive -ErrorAction SilentlyContinue
$out['BitLocker'] = if ($bl) { "$($bl.ProtectionStatus) / $($bl.VolumeStatus)" } else { 'n/a' }
$out['Firewall profiles on'] = ((Get-NetFirewallProfile | Where-Object Enabled).Name) -join ','
$out['Windows edition'] = (Get-CimInstance Win32_OperatingSystem).Caption

[pscustomobject]$out | Format-List
