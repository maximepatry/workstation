#!/bin/bash
# Entry point. Mirrors omarchy-iso's single-command installer.
set -euo pipefail
exec "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/scripts/bootstrap.sh"
