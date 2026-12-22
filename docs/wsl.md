# WSL on NOMAD-X670

This repo records Windows networking/firewall and Ubuntu service decisions, while
Home Manager activation manages the user environment. Host changes are applied
separately.

## LAN access to WSL services

Mirrored networking lets physical devices reach a WSL service at the Windows
host's LAN address. `hostAddressLoopback` lets Windows use its own IPv4 addresses
to reach WSL. Merge these settings into `%UserProfile%\.wslconfig` on Windows.

```ini
[wsl2]
networkingMode=mirrored
[experimental]
hostAddressLoopback=true
```

If you changed the file, save work in all WSL distributions before running
`wsl --shutdown` from Windows. Reopen Ubuntu and check that
`wslinfo --networking-mode` reports `mirrored`. Firewall changes alone take
effect without a restart.

### Allow a service on a trusted LAN

Start the service in WSL. Use `ss -ltn` to confirm its actual TCP port and
that it listens on the LAN address or `0.0.0.0`. A listener on `127.0.0.1`
only accepts local traffic.

Windows application rules and WSL's Hyper-V firewall are separate. In an
elevated Windows PowerShell, check the network profile and effective inbound
rules. The creator ID below identifies WSL across machines.

```powershell
$wslId = '{40E0AC32-46A5-438A-A0B2-2B479E8F2E90}'
Get-NetConnectionProfile
Get-NetFirewallHyperVVMSetting -PolicyStore ActiveStore -Name $wslId
Get-NetFirewallHyperVRule -PolicyStore ActiveStore -Direction Inbound -Enabled True |
    Where-Object { $_.VMCreatorId -in @($wslId, 'Any') -and $_.Protocol -in @('TCP', 'Any') } |
    Format-List Name, Action, Profiles, LocalAddresses, LocalPorts, RemoteAddresses
```

On a trusted Private network, allow only the service ports and client subnet
you need. Keep the default inbound policy blocked. A narrower rule cannot
restrict an existing broader allow rule. Review overlapping rules first.

```powershell
$name = Read-Host 'New rule name'
$ports = (Read-Host 'TCP ports, comma-separated') -split '\s*,\s*'
$lan = Read-Host 'Trusted client subnet in CIDR notation'
New-NetFirewallHyperVRule -PolicyStore PersistentStore -VMCreatorId $wslId `
    -Name $name -DisplayName $name -Direction Inbound -Action Allow -Enabled True `
    -Profiles Private -RemoteAddresses $lan -Protocol TCP -LocalPorts $ports
Get-NetFirewallHyperVRule -PolicyStore ActiveStore -Name $name
```

To undo this addition, run `Remove-NetFirewallHyperVRule -PolicyStore PersistentStore -Name $name`
in the same shell. Removing a shared rule affects every service using its ports.

### Verify from another device

From a second device on the LAN, test the Windows LAN address and the
service's actual port. For HTTP, substitute both values in
`curl --noproxy '*' --connect-timeout 3 http://<lan-ip>:<port>/`, then test
the intended client. A local request, ping or VPN connection can succeed
while LAN traffic is blocked.

- **Timeout** — check the address, listener, network profile and Hyper-V rule.
- **HTTP 401 or 403** — the server answered. Check the client's sign-in and
  permissions before changing the firewall.

## Host integration

VPN connectivity comes from the Windows host through mirrored networking.

SSH authentication and Git signing use Windows tools so both environments share
credentials. A separate Linux key or agent setup would split that ownership.
Scripts don't expand the `ssh` alias, so call `ssh.exe` there. A commit that fails
with `failed to write commit object` usually has a 1Password prompt waiting for the
owner: ask for approval and leave signing on.
The 1Password CLI is likewise Windows' `op.exe` (WinGet, on `PATH`), unlocked by the
desktop app: don't install the Linux `_1password-cli`, which can't use the app from
WSL and would need its own sign-in.

The Windows desktop application owns its WSL agent backend and remote-access
processes, with dynamically allocated backend ports. Preserve that ownership when
changing startup or firewall configuration. Direct inbound desktop access is
scoped to trusted Private networks.

User systemd supports agent process scopes. A failed user manager is a fault even
when shell sessions still work.

`wsl-pro.service` is intentionally disabled while the Windows Pro agent is unused.
