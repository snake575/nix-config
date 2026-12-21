#!/usr/bin/env bash
# Install the nomad-lab Git signer. Run as root from the owner's own SSH session,
# never from an agent thread.
set -euo pipefail

usage() {
    cat <<'EOF'
Usage: sudo bash setup.sh MODE
  provision  Read the OpenSSH private key on stdin and store it encrypted.
  enable     Install the socket and service units and start the socket.
  status     Show what is installed, without changing anything.
EOF
}
fail() { echo "STOP: $*" >&2; exit 1; }

here=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
cred=/etc/credstore.encrypted/nomad-git-signing
units=(nomad-git-sign.socket nomad-git-sign@.service)

[[ $(id -u) -eq 0 ]] || fail "run with sudo"

case ${1:-} in
provision)
    [[ ! -t 0 ]] || echo "Paste the private key, then press Ctrl-D." >&2
    install -d -m 0700 /etc/credstore.encrypted
    # The key goes straight from stdin into systemd-creds and never touches disk.
    systemd-creds encrypt --with-key=host --name=signing-key - "$cred.new"
    chmod 0600 "$cred.new"
    mv "$cred.new" "$cred"
    echo "Stored $cred"
    ;;
enable)
    [[ -f $cred ]] || fail "missing $cred; run provision first"
    for unit in "${units[@]}"; do
        install -m 0644 "$here/$unit" "/etc/systemd/system/$unit"
    done
    systemctl daemon-reload
    systemctl enable --now nomad-git-sign.socket
    systemctl --no-pager status nomad-git-sign.socket | head -n 5
    ;;
status)
    ls -l "$cred" 2>/dev/null || echo "no credential at $cred"
    for unit in "${units[@]}"; do
        printf '%s: ' "$unit"
        if cmp -s "$here/$unit" "/etc/systemd/system/$unit"; then echo current
        elif [[ -e /etc/systemd/system/$unit ]]; then echo differs
        else echo missing; fi
    done
    systemctl is-active nomad-git-sign.socket || true
    ls -l /run/nomad-git-sign.sock 2>/dev/null || true
    ;;
*)
    usage
    exit 2
    ;;
esac
