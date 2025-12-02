#!/usr/bin/env bash

#
# Script: template.sh
# Description: Brief description of what this script does
# Usage: ./template.sh [options] arguments
#

set -euo pipefail

# Constants
readonly SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
readonly SCRIPT_NAME="$(basename "${BASH_SOURCE[0]}")"

# Configuration (can be overridden by environment)
: "${LOG_LEVEL:=INFO}"
: "${DRY_RUN:=false}"

# Color codes for output
readonly RED='\033[0;31m'
readonly GREEN='\033[0;32m'
readonly YELLOW='\033[1;33m'
readonly NC='\033[0m' # No Color

# Helper functions
log() {
    echo -e "${YELLOW}[$(date +'%Y-%m-%d %H:%M:%S')]${NC} $*" >&2
}

error() {
    echo -e "${RED}ERROR: $*${NC}" >&2
}

success() {
    echo -e "${GREEN}$*${NC}"
}

warn() {
    echo -e "${YELLOW}WARNING: $*${NC}" >&2
}

die() {
    error "$@"
    exit 1
}

# Cleanup function
cleanup() {
    # Remove temporary files, etc.
    log "Cleaning up..."
}

# Register cleanup to run on exit
trap cleanup EXIT

# Main function
main() {
    log "Starting ${SCRIPT_NAME}"

    # Your script logic here

    success "Script completed successfully"
}

# Script entry point
main "$@"
