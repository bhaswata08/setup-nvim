#!/bin/bash

# Shared variables, configurations, and helper functions for the Neovim dev env setup.
# This script is meant to be sourced, not executed directly.

set -e

export NVIM_VERSION="v0.13.0"
export NODE_VERSION="26"
export PYTHON_VERSION="3.14.11"
# Release date tag of the python-build-standalone build that ships PYTHON_VERSION.
export PYTHON_BUILD_DATE="20261215"
export GO_VERSION="1.27.5"
export RUST_DEFAULT_TOOLCHAIN="stable"
export NVM_VERSION="v0.42.0"

export INSTALL_DIR="$HOME/.local"
export BIN_DIR="$INSTALL_DIR/bin"
export TMP_DIR="${TMP_DIR:-/tmp/dev_env_installer_$$}"

export C_INFO='\033[0;36m'
export C_SUCCESS='\033[0;32m'
export C_WARN='\033[0;33m'
export C_ERROR='\033[0;31m'
export C_RESET='\033[0m'

info() {
    echo -e "${C_INFO}[INFO]${C_RESET} $1"
}

success() {
    echo -e "${C_SUCCESS}[SUCCESS]${C_RESET} $1"
}

warn() {
    echo -e "${C_WARN}[WARN]${C_RESET} $1"
}

error() {
    echo -e "${C_ERROR}[ERROR]${C_RESET} $1" >&2
    exit 1
}

ensure_dir() {
    mkdir -p "$1"
}

add_to_shell_profile() {
    local line="$1"
    local profile_file="$2"
    if ! grep -qF -- "$line" "$profile_file"; then
        info "Adding line to $profile_file"
        echo "$line" >>"$profile_file"
    fi
}

update_path_for_shell() {
    local shell_name
    shell_name=$(basename "$SHELL")
    local path_export='export PATH="$HOME/.local/bin:$PATH"'

    case "$shell_name" in
    bash)
        add_to_shell_profile "$path_export" "$HOME/.bashrc"
        ;;
    zsh)
        add_to_shell_profile "$path_export" "${ZDOTDIR:-$HOME}/.zshrc"
        ;;
    *)
        warn "Unsupported shell: $shell_name. Please add $HOME/.local/bin to your PATH manually."
        ;;
    esac
}
