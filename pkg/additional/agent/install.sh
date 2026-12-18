#!/bin/bash

PKG_PATH="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
# PKG_PATH is resolved at runtime so this works from any current directory.
# shellcheck disable=SC1091
source "${PKG_PATH}/../../../framework/oo-bootstrap.sh"

namespace agent
Log::AddOutput agent NOTE

install_skills_manager_cli() {
    local install_root="$HOME/.skills-manager"
    local binary="${install_root}/bin/skills-manager-cli"
    local platform arch download_file

    if Command::Exists skills-manager-cli || [[ -x "${binary}" ]]; then
        Log "skills-manager-cli already installed, skipping"
        return 0
    fi

    if Command::Exists cargo && Command::Exists rustc &&
        cargo --version >/dev/null 2>&1 && rustc --version >/dev/null 2>&1; then
        Log "Building skills-manager-cli with Cargo..."
        cargo install --git https://github.com/xingkongliang/skills-manager \
            --bin skills-manager-cli --locked --root "${install_root}" || return 1
    else
        if os::macos; then
            platform=macOS
        elif [[ "$(uname -s)" == Linux ]]; then
            platform=Linux
        else
            Log "Unsupported OS for skills-manager-cli: $(uname -s)"
            return 1
        fi
        arch=$(OS::Arch)
        case "${arch}" in
            arm64) ;;
            amd64) arch=x64 ;;
            *) Log "Unsupported architecture for skills-manager-cli: ${arch}"; return 1 ;;
        esac

        Log "Downloading skills-manager-cli for ${platform}-${arch}..."
        mkdir -p "${install_root}/bin" || return 1
        download_file=$(mktemp "${install_root}/bin/.skills-manager-cli.XXXXXX") || return 1
        if ! curl --fail --location --retry 3 \
            "https://gh-proxy.org/https://github.com/xingkongliang/skills-manager/releases/latest/download/skills-manager-cli-${platform}-${arch}" \
            --output "${download_file}" ||
            ! chmod +x "${download_file}" ||
            ! "${download_file}" --version ||
            ! mv -f "${download_file}" "${binary}"; then
            rm -f "${download_file}"
            Log "Failed to install skills-manager-cli"
            return 1
        fi
    fi

    "${binary}" --version || return 1
    Log "skills-manager-cli installed at ${binary}"
}

install_magpie() {
    local binary="${HOME}/.local/bin/magpie"

    if Command::Exists magpie || [[ -x "${binary}" ]]; then
        Log "magpie already installed, skipping"
        return 0
    fi

    if ! Command::Exists curl; then
        Log "curl is required to install magpie"
        return 1
    fi

    Log "Installing magpie..."
    curl -fsSL https://usemagpie.ai/install.sh | sh || return 1

    Log "magpie installed at ${binary}"
}

install_skills_manager_cli || exit 1
install_magpie || exit 1

# Agent management tools only; skills are managed explicitly by the user.
exit 0
