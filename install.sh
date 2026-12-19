#!/usr/bin/env bash

set -Eeuo pipefail

REPOSITORY="https://github.com/nguyenphamhoangvu852004/ticket4u-management.git"
INSTALL_DIR="${TICKET4U_HOME:-$HOME/ticket4u-management}"

if ! command -v git >/dev/null 2>&1; then
  echo "Git is required to install Ticket4U. Install Git, then rerun this command." >&2
  exit 1
fi

if [[ -e "$INSTALL_DIR" ]]; then
  echo "Install directory already exists: $INSTALL_DIR" >&2
  echo "Set TICKET4U_HOME to a different directory and rerun the installer." >&2
  exit 1
fi

git clone --depth 1 --branch main "$REPOSITORY" "$INSTALL_DIR"
cd "$INSTALL_DIR"
chmod +x ./t4u
exec ./t4u
