#!/bin/bash

SCRIPT_DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" &>/dev/null && pwd)
source "$SCRIPT_DIR/../common.sh"

RUNTIME_TO_INSTALL=$1

if [ -z "$RUNTIME_TO_INSTALL" ]; then
    error "No runtime specified. Usage: $0 <node|python|rust|go>"
fi

install_node() {
    info "--- Node.js Installation (via nvm) ---"

    export NVM_DIR="$HOME/.nvm"
    if [ ! -s "$NVM_DIR/nvm.sh" ]; then
        info "nvm not found. Installing..."
        curl -o- "https://raw.githubusercontent.com/nvm-sh/nvm/${NVM_VERSION}/install.sh" | bash
    fi

    [ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"

    if nvm ls "$NODE_VERSION" &>/dev/null; then
        info "Node.js version ${NODE_VERSION} is already installed via nvm."
    else
        info "Installing Node.js version ${NODE_VERSION}..."
        nvm install "$NODE_VERSION"
    fi

    current_default=$(nvm alias default)
    if [[ "$current_default" != *"$NODE_VERSION"* ]]; then
        info "Setting default Node.js version to ${NODE_VERSION}."
        nvm use "$NODE_VERSION"
        nvm alias default "$NODE_VERSION"
    else
        info "Default Node.js version is already set to ${NODE_VERSION}."
    fi

    success "Node.js setup complete. Current version: $(node -v)"
}

install_python() {
    info "--- Python Installation (Standalone Binary) ---"
    if command -v "$INSTALL_DIR/bin/python3" &>/dev/null && [[ "$($INSTALL_DIR/bin/python3 --version)" == *"${PYTHON_VERSION%.*}"* ]]; then
        info "Python ${PYTHON_VERSION} appears to be already installed in $INSTALL_DIR."
        return
    fi

    info "Installing Python ${PYTHON_VERSION} (pre-compiled)..."

    local download_url="https://github.com/astral-sh/python-build-standalone/releases/download/${PYTHON_BUILD_DATE}/cpython-${PYTHON_VERSION}+${PYTHON_BUILD_DATE}-x86_64-unknown-linux-gnu-install_only.tar.gz"
    local asset_filename=$(echo "$download_url" | awk -F '/' '{print $NF}')

    cd "$TMP_DIR"
    info "Downloading from $download_url"
    curl -fLO "$download_url" || {
        error "Python download failed. Check version numbers and network connection."
        exit 1
    }

    info "Extracting Python archive...$asset_filename"
    tar -xzf "$asset_filename"

    info "Copying Python to $INSTALL_DIR..."
    cp -R python/* "$INSTALL_DIR/"
    update_path_for_shell

    success "Python ${PYTHON_VERSION} installed successfully."
    info "Binaries are available at $INSTALL_DIR/bin/python3 and $INSTALL_DIR/bin/pip3"
}

install_rust() {
    info "--- Rust Installation (via rustup) ---"
    if command -v cargo &>/dev/null; then
        info "Rust/cargo is already installed."
        return
    fi
    info "Installing rustup..."
    curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y --no-modify-path --default-toolchain ${RUST_DEFAULT_TOOLCHAIN}
    export PATH="$HOME/.cargo/bin:$PATH"
    add_to_shell_profile 'export PATH="$HOME/.cargo/bin:$PATH"' "$HOME/.bashrc"
    add_to_shell_profile 'export PATH="$HOME/.cargo/bin:$PATH"' "${ZDOTDIR:-$HOME}/.zshrc"
    success "Rust setup complete."
}

install_go() {
    info "--- Go Installation ---"
    if command -v go &>/dev/null && [[ "$(go version)" == *"${GO_VERSION}"* ]]; then
        info "Go ${GO_VERSION} is already installed."
        return
    fi
    info "Installing Go ${GO_VERSION}..."
    local go_url="https://go.dev/dl/go${GO_VERSION}.linux-amd64.tar.gz"
    local go_install_dir="$INSTALL_DIR/go"
    cd "$TMP_DIR"
    curl -LO "$go_url"
    rm -rf "$go_install_dir"
    tar -C "$INSTALL_DIR" -xzf "go${GO_VERSION}.linux-amd64.tar.gz"
    ln -sf "$go_install_dir/bin/go" "$BIN_DIR/go"
    ln -sf "$go_install_dir/bin/gofmt" "$BIN_DIR/gofmt"
    update_path_for_shell
    success "Go setup complete."
}

case "$RUNTIME_TO_INSTALL" in
node) install_node ;;
python) install_python ;;
rust) install_rust ;;
go) install_go ;;
*) error "Unknown runtime: '$RUNTIME_TO_INSTALL'. Supported: node, python, rust, go." ;;
esac
