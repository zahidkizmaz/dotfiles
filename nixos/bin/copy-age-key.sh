#!/usr/bin/env bash

TAILNET_DOMAIN="${TAILNET_DOMAIN:-quoll-ratio.ts.net}"

declare -A HOST_TARGETS=(
  ["fw13-amd"]="zahid@fw13-amd"
  ["y5070"]="y5070@y5070"
  ["nuc-g5"]="g5@nuc-g5"
  ["pi4b"]="pi@pi4b"
  ["pi5"]="pi@home"
  ["sgo2"]="go2@sgo2"
)

die() {
  echo "ERROR: $*" >&2
  exit 1
}

usage() {
  cat >&2 <<EOF
usage: ${0##*/} <age-file> <host>

Copy one age key to ~/.config/age/ on a remote host.

Host may be a NixOS host name (${!HOST_TARGETS[*]}),
user@host, or an FQDN. Hostnames without a dot use ${TAILNET_DOMAIN}.
EOF
  exit 1
}

resolve_ssh_target() {
  local host="$1"
  local target
  if [[ -n ${HOST_TARGETS[$host]:-} ]]; then
    target="${HOST_TARGETS[$host]}"
  elif [[ $host == *@* ]]; then
    target="$host"
  else
    target="${USER:-$(id -un)}@${host}"
  fi

  if [[ ${target#*@} == *.* ]]; then
    printf '%s\n' "$target"
  else
    printf '%s.%s\n' "$target" "$TAILNET_DOMAIN"
  fi
}

copy_age_key() {
  local age_file="${1:-}"
  local host="${2:-}"
  [[ -n $age_file && -n $host ]] || usage
  [[ -f $age_file ]] || die "age file not found: $age_file"

  local key_name target mode
  key_name=$(basename -- "$age_file")
  [[ $key_name =~ ^[A-Za-z0-9._-]+$ ]] || die "invalid key filename: $key_name"
  mode=$(stat -c '%a' "$age_file")
  [[ $mode == "600" ]] || die "local age key must be mode 600: $age_file (is $mode)"
  target=$(resolve_ssh_target "$host")

  echo "INFO: Copying ${key_name} -> ${target}:~/.config/age/${key_name}"
  ssh "$target" 'umask 077 && mkdir -p "$HOME/.config/age" && chmod 700 "$HOME/.config/age"'
  scp -q -p "$age_file" "${target}:.config/age/${key_name}"
}

if [[ ${BASH_SOURCE[0]} == "$0" ]]; then
  set -euo pipefail
  case "${1:-}" in
    "" | -h | --help) usage ;;
  esac
  [[ $# -eq 2 ]] || usage
  copy_age_key "$@"
fi
