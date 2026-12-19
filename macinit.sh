#!/bin/bash
# shellcheck disable=SC2046

# Catch failures anywhere in a pipe
set -o pipefail

# Colored messages
error() { echo -e "\033[0;31m❯ $*\033[0m"; }
message() { echo -e "\033[0;36m──────────\033[0m\n\033[0;32m❯ $*\033[0m"; }
warning() { echo -e "\033[0;33m❯ $*\033[0m\n\033[0;36m──────────\033[0m"; }

dir=$(dirname "$(realpath "$0")")
cfg="$dir/config/config.cfg"

# Check that the script runs on macOS
if [[ $(uname -s) != "Darwin" ]]; then
  echo "This script is for macOS only" >&2
  exit 1
fi

disable_dsstore() {
  if [[ $(defaults read /Library/Preferences/com.apple.desktopservices DSDontWriteNetworkStores 2>/dev/null) != 1 ]]; then
    sudo defaults write /Library/Preferences/com.apple.desktopservices DSDontWriteNetworkStores -bool true
  fi
}

configure_sshd() {
  if [[ ! -d /etc/ssh/sshd_config.d ]]; then
    error "SSH is not installed"
    return 1
  fi
  warning "Securing SSH"
  local conf="/etc/ssh/sshd_config.d/000-sshd.conf"
  sudo tee "$conf" <<EOF
# Secure Config
X11Forwarding no
AllowUsers $USER
HostKey /etc/ssh/ssh_host_ed25519_key
PasswordAuthentication no
KbdInteractiveAuthentication no
MaxAuthTries 3
ClientAliveInterval 300
ClientAliveCountMax 2
KexAlgorithms mlkem768x25519-sha256,sntrup761x25519-sha512@openssh.com,curve25519-sha256
MACs hmac-sha2-512-etm@openssh.com,hmac-sha2-256-etm@openssh.com
Ciphers aes256-gcm@openssh.com,aes128-gcm@openssh.com
HostKeyAlgorithms ssh-ed25519
EOF
  message "SSH secured. Enable sshd in macOS System Settings"
  echo
}

install_brew() {
  if [[ $(uname -m) == "arm64" ]]; then
    BREW_PATH="/opt/homebrew/bin/brew"
  else
    BREW_PATH="/usr/local/bin/brew"
  fi
  if ! command -v "$BREW_PATH" >/dev/null 2>&1; then
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    grep -qF 'brew shellenv' "$HOME/.zprofile" || echo "eval \"\$($BREW_PATH shellenv)\"" >>"$HOME/.zprofile"
    eval "$($BREW_PATH shellenv)"
  fi
}

install_cli() {
  if [[ -f "$dir/config/cli.cfg" ]]; then
    brew install $(grep -v -E '^\s*#|^\s*$' "$dir/config/cli.cfg")
  fi
}

install_cask() {
  if [[ -f "$dir/config/apps.cfg" ]]; then
    brew install --cask $(grep -v -E '^\s*#|^\s*$' "$dir/config/apps.cfg")
  fi
}

# Execution
func="$1"

if [[ -n "$func" ]] && ! declare -f "$func" >/dev/null; then
  error "Function $func not found"
  exit 1
fi

if [[ -n "$func" ]]; then
  "$func"
  exit $?
fi

while read -r line <&3; do
  [[ -z "$line" || "$line" == "#"* ]] && continue
  if declare -f "$line" >/dev/null; then
    "$line"
  else
    error "No function matches parameter $line"
    exit 1
  fi
done 3<"$cfg"
