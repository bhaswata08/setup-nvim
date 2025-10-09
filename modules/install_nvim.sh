#!/bin/bash

SCRIPT_DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" &>/dev/null && pwd)
source "$SCRIPT_DIR/../common.sh"

MIN_NVIM_VERSION="v0.10.4"

is_version_sufficient() {
    local version_to_check=$1
    local min_version=$2

    # Use sort -V for version comparison
    lowest_version=$(printf "%s\n%s" "${version_to_check#v}" "${min_version#v}" | sort -V | head -n 1)

    if [[ "$lowest_version" == "${min_version#v}" ]]; then
        return 0 # Success: version_to_check is >= min_version
    else
        return 1 # Failure
    fi
}

info "--- Neovim Installation ---"

read -p "Enter Neovim version to install (default: $NVIM_VERSION): " version_to_install
version_to_install=${version_to_install:-$NVIM_VERSION}

# 2. Validate the version
if ! is_version_sufficient "$version_to_install" "$MIN_NVIM_VERSION"; then
    error "Neovim version must be ${MIN_NVIM_VERSION} or newer."
    info "This is because the download URL format changed at that version."
    info "Please choose a more recent version."
    exit 1
fi

proceed_with_install=false
if command -v nvim &>/dev/null && [[ "$(nvim --version | head -n 1)" == "NVIM ${version_to_install#v}" ]]; then
    info "Neovim ${version_to_install} is already installed."
    read -p "Do you want to reinstall it? (y/N): " choice
    if [[ "$choice" =~ ^[Yy]$ ]]; then
        proceed_with_install=true
    fi
else
    read -p "Install or update to Neovim ${version_to_install}? (Y/n): " choice
    if [[ ! "$choice" =~ ^[Nn]$ ]]; then
        proceed_with_install=true
    fi
fi

if [ "$proceed_with_install" = true ]; then
    info "Proceeding with installation of Neovim ${version_to_install}..."
    nvim_asset_name="nvim-linux-x86_64"
    nvim_url="https://github.com/neovim/neovim/releases/download/${version_to_install}/${nvim_asset_name}.tar.gz"

    cd "$TMP_DIR"
    info "Downloading from $nvim_url"
    curl -fLO "$nvim_url" || {
        error "Download failed. Check the version number and your network connection."
        exit 1
    }

    info "Extracting archive..."
    tar -xzf "${nvim_asset_name}.tar.gz"

    info "Copying Neovim to $INSTALL_DIR..."

    info "Cleaning up old Neovim installation files from $INSTALL_DIR..."
    rm -f "$INSTALL_DIR/bin/nvim"
    rm -rf "$INSTALL_DIR/lib/nvim"
    rm -rf "$INSTALL_DIR/share/nvim"

    info "Copying new Neovim files to $INSTALL_DIR..."
    cp -R "${nvim_asset_name}/"* "$INSTALL_DIR/"

    update_path_for_shell
    success "Neovim ${version_to_install} has been successfully installed to $INSTALL_DIR."
else
    info "Skipping Neovim installation."
fi
