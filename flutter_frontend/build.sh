#!/usr/bin/env bash
# build.sh — Build Flutter Web and output to ../frontend
#
# Replaces the vanilla HTML/JS frontend files in hr-system/frontend/
# with the compiled Flutter Web bundle. Express serves it via its existing
# express.static('frontend') middleware and the catch-all route.
#
# Usage (run from hr-system/flutter_frontend/):
#   chmod +x build.sh
#   ./build.sh
#
# Or from hr-system root:
#   cd flutter_frontend && ./build.sh && cd ..

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
OUTPUT_DIR="${SCRIPT_DIR}/../frontend"

printf 'Building Flutter Web...\n'
flutter build web --release --output="${OUTPUT_DIR}"

printf '\nBuild complete.\n'
printf 'Output: %s\n' "${OUTPUT_DIR}"
printf '\nStart the backend with:\n'
printf '  npm start\n'
printf '\nThen open: http://localhost:3000\n'
