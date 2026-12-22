#!/bin/bash
# Checks for and installs required command-line tools like jq and fzf.

SCRIPT_DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" &>/dev/null && pwd)
source "$SCRIPT_DIR/../common.sh"

info "--- Checking for Required Tools ---"

for tool in curl jq fzf rg fd; do
    if ! command -v "$tool" &>/dev/null; then
        warn "$tool is not found."
        read -p "Attempt to install it locally to $BIN_DIR? (y/N): " choice
        if [[ "$choice" =~ ^[Yy]$ ]]; then
            ensure_dir "$BIN_DIR"
            if [[ "$tool" == "jq" ]]; then
                info "Installing jq (pre-compiled binary)..."
                curl -Ls "https://github.com/jqlang/jq/releases/download/jq-1.8.2/jq-linux64" -o "$BIN_DIR/jq" && chmod +x "$BIN_DIR/jq"
            elif [[ "$tool" == "fzf" ]]; then
                info "Installing fzf..."
                curl -Ls "https://github.com/junegunn/fzf/releases/download/v0.76.0/fzf-0.76.0-linux_amd64.tar.gz" | tar -xz -C "$BIN_DIR"
            elif [[ "$tool" == "curl" ]]; then
                error "Cannot install curl automatically. Please ask your system administrator to install curl."
            elif [[ "$tool" == "rg" ]]; then
                curl -Ls "https://github.com/BurntSushi/ripgrep/releases/download/16.0.0/ripgrep-16.0.0-x86_64-unknown-linux-musl.tar.gz" | tar -xz -C "$BIN_DIR" --strip-components=1 --wildcards "*/rg"
            elif [[ "$tool" == "fd" ]]; then
                curl -Ls "https://github.com/sharkdp/fd/releases/download/v10.5.2/fd-v10.5.2-x86_64-unknown-linux-musl.tar.gz" | tar -xz -C "$BIN_DIR" --strip-components=1 --wildcards "*/fd"
            fi
            success "$tool installed locally."
        else
            error "$tool is required to continue. Exiting."
        fi
    fi
done

success "All required tools are available."
