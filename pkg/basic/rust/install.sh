#!/bin/bash

PKG_PATH="$(cd "$(dirname ${BASH_SOURCE})" && pwd -P)"
source ${PKG_PATH}/../../../framework/oo-bootstrap.sh

namespace rust
Log::AddOutput rust NOTE

# Ensure mise is available
mise::setup

# mise use rustup to install Rust, set rustup mirror
export RUSTUP_UPDATE_ROOT="https://mirrors.aliyun.com/rustup/rustup"
export RUSTUP_DIST_SERVER="https://mirrors.aliyun.com/rustup"

# Install Rust (latest stable) and set as global
mise -y use -g "rust@stable"

zerobrew::install sccache || exit 1

if ! rust_version=$(mise exec rust@stable -- rustc --version); then
    Log "Failed to verify Rust stable"
    exit 1
fi
Log "Rust $rust_version installed"
