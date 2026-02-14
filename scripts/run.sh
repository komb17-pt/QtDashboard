#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
BUILD_DIR="${PROJECT_DIR}/build"
APP="${BUILD_DIR}/QtDashboard.app/Contents/MacOS/QtDashboard"

if [ ! -f "${APP}" ]; then
    echo "App not found. Building first..."
    "${PROJECT_DIR}/scripts/build.sh"
fi

echo "Launching QtDashboard..."
exec "${APP}"
