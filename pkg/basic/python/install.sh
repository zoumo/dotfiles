#!/bin/bash
source $(dirname ${BASH_SOURCE})/../../../framework/oo-bootstrap.sh

namespace python
Log::AddOutput python NOTE

# Install uv - modern Python package manager
# brew::install handles idempotency (skips if already installed)
zerobrew::install uv

# Install auto-uv-env for automatic venv activation
# brew tap is idempotent (safe to run if already tapped)
homebrew::tap::install ashwch/tap/auto-uv-env

# 下载加速
export UV_PYTHON_INSTALL_MIRROR="https://gh-proxy.com/https://github.com/astral-sh/python-build-standalone/releases/download"
# Configure uv mirror (idempotent - overwrites existing)
mkdir -p ~/.config/uv
cat > ~/.config/uv/uv.toml << 'EOF'
[[index]]
url = "http://mirrors.aliyun.com/pypi/simple"
default = true
EOF

# Install Python 3.15.2 and use it for python/python3
# uv python install is idempotent (skips if already installed)
uv --preview-features python-install-default python install --default 3.15.2

Log "Python $(uv python find 3.15.2) installed successfully"
Log "Virtual environments will auto-activate via auto-uv-env"
