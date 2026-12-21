{
  config,
  lib,
  pkgs,
  ...
}:

# Unattended agents on nomad-lab sign commits through a root-installed socket.
# The private key never reaches this user: see docs/nomad-lab-git-signing.md.
let
  socket = "/run/nomad-git-sign.sock";
  email = config.programs.git.settings.user.email;

  # Signing-only key for nomad-lab. Its private half lives in 1Password and,
  # encrypted, in /etc/credstore.encrypted on the VM.
  labKey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIGVikGHqe1KX3fu4EtP9ViONn82RR/yA5vLOHleapwxH";
  # The owner's 1Password key, used on X670 and the MacBook.
  mainKey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIBw3EL4OczY1V0EpcA1UUE8ovsDbf1WS3TOQvFsGH+1G";

  allowedSigners = ''
    ${email} namespaces="git" ${labKey}
    ${email} namespaces="git" ${mainKey}
  '';

  # Git calls `program -Y sign -n git -f KEYFILE [-U] BUFFER` and reads
  # BUFFER.sig; every other call verifies and goes to the real ssh-keygen.
  signer = pkgs.writeShellApplication {
    name = "nomad-git-sign";
    runtimeInputs = [
      pkgs.coreutils
      pkgs.netcat-openbsd
      pkgs.openssh
    ];
    text = ''
      if [[ ''${1-} != -Y || ''${2-} != sign ]]; then
        exec ssh-keygen "$@"
      fi
      shift 2

      namespace="" keyfile="" buffer=""
      while (($#)); do
        case $1 in
          -n) namespace=$2; shift 2 ;;
          -f) keyfile=$2; shift 2 ;;
          -U) shift ;;
          -*) echo "nomad-git-sign: unsupported option $1" >&2; exit 2 ;;
          *) buffer=$1; shift ;;
        esac
      done

      [[ $namespace == git ]] || { echo "nomad-git-sign: only the git namespace is signed" >&2; exit 2; }
      [[ -n $buffer && -f $buffer && -n $keyfile ]] || { echo "nomad-git-sign: missing key or payload" >&2; exit 2; }

      read -r want_type want_blob _ <<<${lib.escapeShellArg labKey}
      # Git writes the key file without a trailing newline.
      key_line=$(<"$keyfile")
      read -r key_type key_blob _ <<<"$key_line"
      if [[ $key_type != "$want_type" || $key_blob != "$want_blob" ]]; then
        echo "nomad-git-sign: user.signingkey is not the nomad-lab signing key" >&2
        exit 1
      fi

      sig=$(mktemp "$buffer.sig.XXXXXX")
      trap 'rm -f "$sig"' EXIT
      if ! nc -N -U "''${NOMAD_GIT_SIGN_SOCKET:-${socket}}" <"$buffer" >"$sig" || [[ ! -s $sig ]]; then
        echo "nomad-git-sign: the signer at ${socket} did not answer; see docs/nomad-lab-git-signing.md" >&2
        exit 1
      fi
      ssh-keygen -Y verify -f ${allowedSignersFile} -I ${lib.escapeShellArg email} -n git -s "$sig" <"$buffer" >/dev/null
      mv "$sig" "$buffer.sig"
      trap - EXIT
    '';
  };
  allowedSignersFile = pkgs.writeText "nomad-lab-allowed-signers" allowedSigners;
in
{
  assertions = [
    {
      assertion = !lib.hasInfix "REPLACE_WITH" labKey;
      message = "Set labKey in home/lab-git-signing.nix to the nomad-lab signing key's public half.";
    }
  ];

  programs.git.signing = {
    key = lib.mkForce labKey;
    signer = lib.getExe signer;
    inherit allowedSigners;
  };
}
