#!/bin/bash
# Script to check if all build requirements are met for mediainfo.js

set -e

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo "Checking build requirements for mediainfo.js..."
echo ""

ERRORS=0
WARNINGS=0

# Function to check command existence and version
check_command() {
    local cmd=$1
    local min_version=$2
    local optional=$3
    
    if command -v "$cmd" &> /dev/null; then
        local version=$($cmd --version 2>&1 | head -n1)
        echo -e "${GREEN}✓${NC} $cmd found: $version"
        return 0
    else
        if [ "$optional" = "optional" ]; then
            echo -e "${YELLOW}⚠${NC} $cmd not found (optional)"
            WARNINGS=$((WARNINGS + 1))
        else
            echo -e "${RED}✗${NC} $cmd not found (required)"
            ERRORS=$((ERRORS + 1))
        fi
        return 1
    fi
}

# Check Node.js
echo "=== Node.js ==="
if check_command node; then
    NODE_VERSION=$(node --version | sed 's/v//')
    REQUIRED_NODE="18.0.0"
    if [ "$(printf '%s\n' "$REQUIRED_NODE" "$NODE_VERSION" | sort -V | head -n1)" = "$REQUIRED_NODE" ]; then
        echo -e "${GREEN}✓${NC} Node.js version $NODE_VERSION meets requirement (>= $REQUIRED_NODE)"
    else
        echo -e "${RED}✗${NC} Node.js version $NODE_VERSION does not meet requirement (>= $REQUIRED_NODE)"
        ERRORS=$((ERRORS + 1))
    fi
fi
echo ""

# Check pnpm
echo "=== pnpm ==="
if check_command pnpm; then
    PNPM_VERSION=$(pnpm --version)
    REQUIRED_PNPM="10.15.0"
    if [ "$PNPM_VERSION" = "$REQUIRED_PNPM" ]; then
        echo -e "${GREEN}✓${NC} pnpm version $PNPM_VERSION matches requirement"
    else
        echo -e "${YELLOW}⚠${NC} pnpm version $PNPM_VERSION differs from recommended $REQUIRED_PNPM"
        WARNINGS=$((WARNINGS + 1))
    fi
fi
echo ""

# Check Emscripten
echo "=== Emscripten ==="
check_command emcc
check_command emconfigure
check_command emmake
if command -v emcc &> /dev/null; then
    EMCC_VERSION=$(emcc --version 2>&1 | head -n1 | grep -oP '\d+\.\d+\.\d+' | head -n1)
    echo -e "${GREEN}✓${NC} Emscripten version: $EMCC_VERSION"
fi
echo ""

# Check Binaryen
echo "=== Binaryen ==="
check_command wasm-opt
check_command wasm-metadce
echo ""

# Check WABT
echo "=== WABT ==="
check_command wasm-objdump
echo ""

# Check Build Tools
echo "=== Build Tools ==="
check_command make
check_command autoconf
check_command automake
if command -v libtool &> /dev/null; then
    check_command libtool
elif command -v libtoolize &> /dev/null; then
    check_command libtoolize
    echo -e "${GREEN}✓${NC} libtool available as libtoolize"
else
    echo -e "${RED}✗${NC} libtool/libtoolize not found (required)"
    ERRORS=$((ERRORS + 1))
fi
check_command pkg-config
check_command sed
echo ""

# Check TypeScript (via project dependencies)
echo "=== TypeScript ==="
if [ -d "node_modules" ]; then
    if [ -f "node_modules/.bin/tsc" ]; then
        echo -e "${GREEN}✓${NC} TypeScript found in node_modules"
    else
        echo -e "${YELLOW}⚠${NC} TypeScript not found in node_modules (run 'pnpm install')"
        WARNINGS=$((WARNINGS + 1))
    fi
else
    echo -e "${YELLOW}⚠${NC} node_modules not found (run 'pnpm install')"
    WARNINGS=$((WARNINGS + 1))
fi
echo ""

# Summary
echo "========================================"
if [ $ERRORS -eq 0 ] && [ $WARNINGS -eq 0 ]; then
    echo -e "${GREEN}✓ All requirements met!${NC}"
    echo "You can now run: pnpm run build"
    exit 0
elif [ $ERRORS -eq 0 ]; then
    echo -e "${YELLOW}⚠ $WARNINGS warning(s) found${NC}"
    echo "Build should work, but some optional tools are missing"
    exit 0
else
    echo -e "${RED}✗ $ERRORS error(s) and $WARNINGS warning(s) found${NC}"
    echo "Please install missing requirements before building"
    echo "See BUILD_REQUIREMENTS.md for installation instructions"
    exit 1
fi
