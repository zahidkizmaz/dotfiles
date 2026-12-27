alias s := stow
alias sl := stow-linux
alias sm := stow-mac

set unstable

default:
    just --list

stow arg:
    stow --adopt -vSt ~ {{ arg }}

_stow-common:
    just stow atuin
    just stow bat
    just stow billion-context
    just stow copyq
    just stow ctags
    just stow direnv
    just stow easyeffects
    just stow gh-dash
    just stow ghostty
    just stow git
    just stow httpie
    just stow ipython
    just stow kitty
    just stow mcp
    just stow mpv
    just stow nushell
    just stow nvim
    just stow opencode
    just stow pi
    just stow pgcli
    just stow rustfmt
    just stow sesh
    just stow starship
    just stow tmux
    just stow yazi
    just stow zsh

stow-linux: _stow-common
    just stow fastfetch
    just stow hypr
    just stow nix
    just stow noctalia
    just stow nwg-displays
    just stow tofi
    just stow udiskie
    just stow vicinae

stow-mac: _stow-common
    just stow herdr

# Copy one age key to ~/.config/age/ on a host
copy-age-key file host:
    ./nixos/bin/copy-age-key.sh "{{ file }}" "{{ host }}"

# Copy all age keys to their hosts
setup-age-keys:
    #!/usr/bin/env bash
    set -euo pipefail
    src="${AGE_KEY_DIR:-$HOME/.config/age}"
    for key in lab.key containers.key pi4b.key; do
      [[ -f "$src/$key" ]] || { echo "ERROR: missing $src/$key" >&2; exit 1; }
    done
    ./nixos/bin/copy-age-key.sh "$src/lab.key" nuc-g5
    ./nixos/bin/copy-age-key.sh "$src/lab.key" y5070
    ./nixos/bin/copy-age-key.sh "$src/lab.key" pi4b
    ./nixos/bin/copy-age-key.sh "$src/lab.key" pi5
    ./nixos/bin/copy-age-key.sh "$src/containers.key" nuc-g5
    ./nixos/bin/copy-age-key.sh "$src/containers.key" y5070
    ./nixos/bin/copy-age-key.sh "$src/pi4b.key" pi4b

gen-pi4b-sd-image:
    nix build .#nixosConfigurations.pi4b.config.system.build.sdImage -o ./pi4b.sd

gen-pi5-sd-image:
    nix build .#nixosConfigurations.pi5.config.system.build.sdImage -o ./pi5.sd

# current machine's NixOS configuration name (matches its hostname)
hostname := `hostname`

# Build a host's config and show the package diff vs the running system
# run on the target host itself
diff host=hostname:
    #!/usr/bin/env bash
    set -euo pipefail
    new=$(nix build .#nixosConfigurations.{{ host }}.config.system.build.toplevel --no-link --print-out-paths)
    nvd diff /run/current-system "$new"

# Update flake inputs, then show the resulting package diff
update:
    nix flake update
    just diff

# Build, show the diff, and switch this machine
switch host=hostname:
    nh os switch --hostname {{ host }} --diff always

# Build a host's config without activating it (args: host [flake] [diff])
build host=hostname flake="" diff="always":
    nh os build --hostname {{ if flake != "" { flake } else { host } }} --diff {{ diff }}

# Build, show the diff, and set this machine to boot into the new config (no live switch)
boot host=hostname:
    nh os boot --hostname {{ host }} --diff always

# Deploy to a remote host over SSH (args: host [flake] [diff])
deploy host flake="" diff="auto":
    nh os switch --hostname {{ if flake != "" { flake } else { host } }} --target-host {{ host }} --diff {{ diff }}

# Deploy to a remote host and make it boot into the new config (args: host [flake] [diff])
deploy-boot host flake="" diff="auto":
    nh os boot --hostname {{ if flake != "" { flake } else { host } }} --target-host {{ host }} --diff {{ diff }}

# Validate the whole flake across all systems
check:
    nix flake check --all-systems
