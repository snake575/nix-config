# Git commit signing on nomad-lab

Agents on nomad-lab run unattended and sign commits with a dedicated
**signing-only** key. That key is not the owner's 1Password key, which stays on
X670 and the MacBook and is never exported to automation.

| Piece | Where |
| --- | --- |
| Private key, master copy | 1Password, in a vault the SSH agent does not use |
| Private key, working copy | `/etc/credstore.encrypted/nomad-git-signing`, encrypted with `systemd-creds` and readable only by root |
| Signer | `nomad-git-sign.socket` and `nomad-git-sign@.service`, in [scripts/nomad-git-signer](../scripts/nomad-git-signer) |
| Git side | [home/lab-git-signing.nix](../home/lab-git-signing.nix): public key, allowed signers and the `nomad-git-sign` adapter |
| GitHub | Registered as a **Signing Key** only, never as an authentication key |

## How it works

1. Git calls `nomad-git-sign -Y sign -n git -f KEY -U BUFFER`.
2. The adapter refuses any key other than the nomad-lab key and any namespace other than `git`.
3. It sends the payload to `/run/nomad-git-sign.sock`. The socket file is owned by `snake575` with mode `0600`, and `/run` itself is root-owned.
4. For each connection, systemd starts a short-lived service under a throwaway `DynamicUser`, without network access. The service runs `ssh-keygen -Y sign -n git` with the decrypted credential.
5. The adapter verifies the signature against the allowed signers before handing it to Git.

What this gives you:

- Agents can request signatures but never read the key.
- They can't use the key for SSH authentication.
- The signer needs no network or 1Password at boot.
- If the signer is down, commits **fail** instead of going out unsigned.

All other `ssh-keygen` calls, such as verifying signatures, pass straight
through to the real binary.

What this does not protect against:

- Any process running as `snake575` can request signatures, so treat a signature from this key as "made on nomad-lab", not "reviewed by the owner".
- Root can decrypt the credential. Keep agents from reaching root: no stored sudo password, and no membership in `lxd`, `docker` or similar groups.

## Setup

### 1. Create the key (owner, in 1Password and GitHub)

1. In 1Password, create a vault such as `nomad-lab`. The 1Password SSH agent only offers keys from the Personal/Private vault by default, so a separate vault keeps this key out of the agent on X670 and the MacBook.
2. In that vault, add a new **SSH Key** item, generate an **Ed25519** key, and title it `nomad-lab git signing`.
3. On GitHub, open Settings → SSH and GPG keys → New SSH key. Set *Key type* to **Signing Key**, and paste the public key.

### 2. Store the key on nomad-lab (owner, in your own SSH session)

Do this yourself, not from an agent thread, because it needs sudo. On the
MacBook, put the private key on the clipboard in OpenSSH format:

```bash
op read "op://nomad-lab/nomad-lab git signing/private key?ssh-format=openssh" | pbcopy
```

Then, on nomad-lab:

```bash
cd ~/.config/home-manager/scripts/nomad-git-signer
sudo bash setup.sh provision   # paste, then Ctrl-D
sudo bash setup.sh enable
sudo bash setup.sh status
```

Clear the clipboard on the Mac afterwards with `pbcopy </dev/null`.

### 3. Point Git at it

1. Set `labKey` in [home/lab-git-signing.nix](../home/lab-git-signing.nix) to the public key. Evaluation fails until you do.
2. Run `nix flake check`.
3. Switch Home Manager on nomad-lab.

### 4. Verify

```bash
cd "$(mktemp -d)" && git init -q && git commit -q --allow-empty -m test
git log -1 --format='%G? %GK'      # expect G and the nomad-lab key
journalctl -u 'nomad-git-sign@*' -n 5 --no-pager
```

Then push a commit to a repository and check that GitHub shows it **Verified**.
Repeat after a reboot without logging in first.

## Rotation and revocation

- **To stop all signing now:** delete the signing key on GitHub, then run `sudo systemctl disable --now nomad-git-sign.socket`. Commits verified earlier stay Verified, because GitHub keeps their verification record.
- **To rotate:** generate a new key in the same 1Password item. Repeat steps 1 and 2, update `labKey`, switch, and delete the old key on GitHub.
- **Repositories that pin their own key**, such as `hermes-workspace` with `~/.hermes/keys/github-commit-signing`, bypass this signer. Remove their local `user.signingkey`, `gpg.format` and `commit.gpgsign` so they inherit the global configuration, then retire the old key.
