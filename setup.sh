#!/bin/bash
#
# setup.sh
# Main orchestrator for setting up a local Neovim development environment.

# Find the directory of this script to source common.sh and call modules
SCRIPT_DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" &>/dev/null && pwd)
source "$SCRIPT_DIR/common.sh"

# Define the runtimes this script knows how to install.
available_runtimes=("node" "python" "rust" "go")

main() {
    # 1. Initial Setup
    ensure_dir "$INSTALL_DIR"
    ensure_dir "$BIN_DIR"
    ensure_dir "$TMP_DIR"
    export PATH="$BIN_DIR:$PATH"

    # 2. Install required tools for the installer itself
    "$SCRIPT_DIR/modules/setup_tools.sh"

    # 3. Install Neovim
    "$SCRIPT_DIR/modules/install_nvim.sh"

    # 4. Let the user choose how to install Mason runtimes
    manage_runtime_installation

    # 5. Cleanup
    rm -rf "$TMP_DIR"

    success "All done! Please restart your shell or run 'source ~/.bashrc' (or ~/.zshrc) for all changes to take effect."
    info "After restarting your shell, you can run ':MasonInstallAll' inside Neovim."
}

manage_runtime_installation() {
    info "--- Mason Runtime Configuration ---"
    echo "How would you like to select the required runtimes (e.g., Node.js, Python)?"
    echo "  1. Guided (recommended): Select the specific tools you use (e.g., pyright, typescript-lsp), and the script will install the necessary runtimes automatically."
    echo "  2. Direct: Manually select the runtimes you want to install (e.g., 'node', 'python')."
    echo "  3. Skip: Do not install any runtimes."

    read -p "Choose an option (1/2/3) (Tab to select, arrow keys to navigate) [1]: " choice
    choice=${choice:-1} # Default to 1 if user hits Enter

    case "$choice" in
    1)
        select_runtimes_via_tools
        ;;
    2)
        select_runtimes_directly
        ;;
    3)
        info "Skipping runtime installation."
        ;;
    *)
        warn "Invalid option. Skipping runtime installation."
        ;;
    esac
}

select_runtimes_directly() {
    info "--- Direct Runtime Selection ---"

    info "Use TAB to select multiple runtimes, ENTER to confirm."
    local selections
    selections=$(printf "%s\n" "${available_runtimes[@]}" | fzf --multi --prompt="Select Runtimes to Install > " --height=25% --border)

    if [ -z "$selections" ]; then
        info "No runtimes selected. Skipping installation."
        return
    fi

    info "Installing selected runtimes..."
    while IFS= read -r runtime; do
        "$SCRIPT_DIR/modules/install_runtime.sh" "$runtime"
    done <<<"$selections"
}

select_runtimes_via_tools() {
    info "--- Guided Runtime Selection (Tool-based) ---"

    info "Fetching Mason registry..."
    local registry_url="https://github.com/mason-org/mason-registry/releases/latest/download/registry.json.zip"
    cd "$TMP_DIR"
    curl -sLO "$registry_url"
    unzip -o registry.json.zip >/dev/null

    local packages
    packages=$(jq -r '.[] | .name' registry.json | sort)

    info "Use TAB to select multiple packages, ENTER to confirm."
    local selections
    selections=$(echo "$packages" | fzf --multi --prompt="Select Mason packages to prepare runtimes for > " --height=50% --border)

    if [ -z "$selections" ]; then
        info "No packages selected. Skipping runtime installation."
        return
    fi

    declare -A required_runtimes
    while IFS= read -r pkg_name; do
        provider_string=$(jq -r --arg name "$pkg_name" '.[] | select(.name == $name) | .source.id // "unknown"' registry.json)
        provider=$(echo "$provider_string" | cut -d':' -f2 | cut -d'/' -f1)

        case "$provider" in
        npm) required_runtimes["node"]=1 ;;
        pypi) required_runtimes["python"]=1 ;;
        crate) required_runtimes["rust"]=1 ;;
        go) required_runtimes["go"]=1 ;;
        esac
    done <<<"$selections"

    if [ ${#required_runtimes[@]} -eq 0 ]; then
        info "Selected packages do not require any of the supported runtimes (node, python, rust, go)."
        return
    fi

    info "Required runtimes based on your selection: ${!required_runtimes[*]}"
    for runtime in "${!required_runtimes[@]}"; do
        "$SCRIPT_DIR/modules/install_runtime.sh" "$runtime"
    done
}

# --- Run ---
main "$@"
