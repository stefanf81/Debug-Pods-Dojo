#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
source "$ROOT/scripts/lib.sh"
command -v k3d >/dev/null 2>&1 || { echo "Missing required command: k3d" >&2; exit 1; }
require_docker
# Deleting the cluster removes its kubectl context. Restore whatever was current before up.sh
# switched to the dojo, but never clobber a context the learner picked deliberately after that.
dojo_was_current=no
if command -v kubectl >/dev/null 2>&1 && dojo_context_is_current; then
  dojo_was_current=yes
fi
if k3d cluster get "$CLUSTER" >/dev/null 2>&1; then
  k3d cluster delete "$CLUSTER"
else
  echo "Cluster '$CLUSTER' does not exist; nothing to delete."
fi
restore_previous_context "$dojo_was_current"
