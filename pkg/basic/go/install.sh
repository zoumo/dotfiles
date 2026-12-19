#!/bin/bash
source $(dirname ${BASH_SOURCE})/../../../framework/oo-bootstrap.sh

namespace golang
Log::AddOutput golang NOTE

VERSION="1.26.10"

# Ensure mise is available (lib/mise is auto-loaded via global.sh)
mise::setup

# use mirror and skip checksum
mise settings go_download_mirror https://mirrors.aliyun.com/golang
mise settings go_skip_checksum true

# Install and set as global (mise use -g auto-installs)
mise use -g "go@${VERSION}"

if ! go_version=$(mise exec "go@${VERSION}" -- go version | awk '{print $3}'); then
    Log "Failed to verify Go $VERSION"
    exit 1
fi
Log "Go $go_version installed"
