#!/bin/bash

set -euo pipefail

# Where to install kolla from. Defaults to the tip of our fork's release
# branch. Override with any pip requirement, or with the path to a local
# checkout, which is installed editable so local edits apply immediately:
#   KOLLA_SOURCE=../kolla ./install.sh
#   KOLLA_SOURCE="kolla @ git+https://github.com/ChameleonCloud/kolla@<commit>" ./install.sh
KOLLA_SOURCE=${KOLLA_SOURCE:-"kolla @ git+https://github.com/ChameleonCloud/kolla@chameleoncloud/2026.1"}

# OpenStack's tested versions of kolla's dependencies, for this release.
UPPER_CONSTRAINTS_FILE=${UPPER_CONSTRAINTS_FILE:-https://releases.openstack.org/constraints/upper/2026.1}

if [ -d "$KOLLA_SOURCE" ]; then
    kolla_requirement=(--editable "$KOLLA_SOURCE")
else
    kolla_requirement=("$KOLLA_SOURCE")
fi

# create venv for tool installation
python3 -m venv .venv

# install kolla and the packages in requirements.txt, in one resolve.
# PIP_BUILD_CONSTRAINT applies build-constraints.txt to isolated build
# environments too, not just to the packages being installed.
PIP_BUILD_CONSTRAINT=build-constraints.txt \
.venv/bin/pip install \
    --constraint "$UPPER_CONSTRAINTS_FILE" \
    --constraint build-constraints.txt \
    --requirement requirements.txt \
    "${kolla_requirement[@]}"
