#!/bin/bash
# Local health check on a Mac managed by JumpCloud. Run with sudo for full output.
echo "== JumpCloud agent"
if [ -d /opt/jc ]; then echo "installed (/opt/jc)"; else echo "NOT INSTALLED"; fi
launchctl list 2>/dev/null | grep -i jumpcloud || echo "(no jumpcloud launchd job visible in this context; try with sudo)"

echo; echo "== MDM enrollment"
profiles status -type enrollment

echo; echo "== Installed configuration profiles (names)"
profiles list -all 2>/dev/null | grep -i "attribute: name" | sed 's/.*name: //' | sort -u

echo; echo "== FileVault"
fdesetup status

echo; echo "== Firewall"
/usr/libexec/ApplicationFirewall/socketfilterfw --getglobalstate
/usr/libexec/ApplicationFirewall/socketfilterfw --getstealthmode

echo; echo "== Gatekeeper"
spctl --status

echo; echo "== Software update settings"
defaults read /Library/Preferences/com.apple.SoftwareUpdate AutomaticallyInstallMacOSUpdates 2>/dev/null || echo "AutomaticallyInstallMacOSUpdates: not set"

echo; echo "== OS"
sw_vers
