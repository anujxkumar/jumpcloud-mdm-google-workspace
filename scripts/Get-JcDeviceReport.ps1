<#
.SYNOPSIS
  JumpCloud device inventory: OS, agent version, last contact, disk encryption, stale devices.

.NOTES
  Install-Module JumpCloud -Scope CurrentUser
  Connect-JCOnline -JumpCloudApiKey (Read-Host 'API key' -AsSecureString | ConvertFrom-SecureString -AsPlainText)
  Property names follow the JumpCloud systems API; missing properties show as blank.

.EXAMPLE
  .\Get-JcDeviceReport.ps1 -StaleDays 14 | Export-Csv jc-devices.csv -NoTypeInformation
#>
[CmdletBinding()]
param([int] $StaleDays = 14)

$systems = Get-JCSystem
$cutoff = (Get-Date).AddDays(-$StaleDays)
foreach ($s in $systems) {
    $last = if ($s.lastContact) { [datetime]$s.lastContact } else { $null }
    $users = try { (Get-JCSystemUser -SystemID $s._id | ForEach-Object Username) -join ';' } catch { '' }
    [pscustomobject]@{
        Name          = $s.displayName
        Hostname      = $s.hostname
        OS            = "$($s.os) $($s.version)"
        Agent         = $s.agentVersion
        Active        = $s.active
        LastContact   = $last
        Stale         = ($null -eq $last -or $last -lt $cutoff)
        DiskEncrypted = $s.fde.active
        RecoveryKey   = $s.fde.keyPresent
        BoundUsers    = $users
        Id            = $s._id
    }
}
