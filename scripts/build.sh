#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
BUILD_DIR="${PROJECT_DIR}/build"
QT_PATH="${QT_PATH:-/Users/pt/Qt.6.7/6.9.1/macos}"
BUILD_TYPE="Debug"

usage() {
    echo "Usage: $(basename "$0") [--debug|--release|--clean]"
    echo ""
    echo "Options:"
    echo "  --debug    Build in Debug mode (default)"
    echo "  --release  Build in Release mode"
    echo "  --clean    Remove build directory before building"
    exit 0
}

CLEAN=false

for arg in "$@"; do
    case "$arg" in
        --debug)   BUILD_TYPE="Debug" ;;
        --release) BUILD_TYPE="Release" ;;
        --clean)   CLEAN=true ;;
        --help|-h) usage ;;
        *) echo "Unknown option: $arg"; usage ;;
    esac
done

if [ "$CLEAN" = true ] && [ -d "${BUILD_DIR}" ]; then
    echo "Cleaning build directory..."
    rm -rf "${BUILD_DIR}"
fi

echo "Configuring (${BUILD_TYPE})..."
cmake -B "${BUILD_DIR}" \
    -G Ninja \
    -DCMAKE_PREFIX_PATH="${QT_PATH}" \
    -DCMAKE_BUILD_TYPE="${BUILD_TYPE}" \
    "${PROJECT_DIR}"

echo "Building..."
cmake --build "${BUILD_DIR}"

echo "Done: ${BUILD_DIR}/QtDashboard.app"
