#!/bin/bash
source $(dirname ${BASH_SOURCE})/../../../framework/oo-bootstrap.sh

namespace python
Log::AddOutput python NOTE

zerobrew::shellenv
zerobrew::install uv
mise::setup
trusted_paths=$(mise settings trusted_config_paths)
if [[ $trusted_paths != *"\"$HOME\""* ]]; then
    mise settings add trusted_config_paths "$HOME"
fi
mise settings python.uv_venv_auto 'create|source'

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

python_path=$(uv python find 3.15.2)
Log "Python $python_path installed successfully"
Log "mise will create and activate virtual environments in trusted uv projects"
