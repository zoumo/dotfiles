#!/bin/bash

PKG_PATH="$(cd "$(dirname ${BASH_SOURCE})" && pwd -P)"
source ${PKG_PATH}/../../../framework/oo-bootstrap.sh

namespace java
Log::AddOutput java NOTE

# Ensure mise is available
mise::setup

# install java via brew
zerobrew::install openjdk
# Maven version manager (config: symlinks/.mvnvm.properties)
zerobrew::install mvnvm

mise install java@17
mise use -g java@17

if ! java_version=$(mise exec java@17 -- java --version | sed -n '1p'); then
    Log "Failed to verify Java 17"
    exit 1
fi
Log "Java $java_version installed"
