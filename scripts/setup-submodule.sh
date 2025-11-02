#!/bin/bash

# Setup script for Alloy submodule
# Initializes the Alloy framework as a Git submodule

set -e  # Exit on error

echo "========================================="
echo "Alloy Framework Submodule Setup"
echo "========================================="

# Check if Git is installed
if ! command -v git &> /dev/null; then
    echo "❌ Error: Git is not installed"
    echo "   Please install Git: https://git-scm.com/downloads"
    exit 1
fi

# Check if we're in a Git repository
if [ ! -d ".git" ]; then
    echo "❌ Error: Not in a Git repository"
    echo "   Run this script from the project root"
    exit 1
fi

# Initialize submodule if not already done
if [ ! -f "external/alloy/CMakeLists.txt" ]; then
    echo "📥 Initializing Alloy submodule..."
    git submodule update --init --recursive

    if [ ! -f "external/alloy/CMakeLists.txt" ]; then
        echo "❌ Error: Failed to initialize submodule"
        echo "   Try manually:"
        echo "   git submodule add https://github.com/lgili/corezero external/alloy"
        exit 1
    fi
else
    echo "✅ Alloy submodule already initialized"

    # Update to latest version
    echo "🔄 Updating to latest version..."
    cd external/alloy
    git fetch origin
    CURRENT=$(git rev-parse HEAD)
    LATEST=$(git rev-parse origin/main)

    if [ "$CURRENT" != "$LATEST" ]; then
        echo "   New version available (updating...)"
        git pull origin main
        cd ../..
        git add external/alloy
        echo "   ⚠️  Submodule updated. Commit the change:"
        echo "   git commit -m 'Update Alloy framework'"
    else
        echo "   Already up to date"
        cd ../..
    fi
fi

# Get Alloy version info
cd external/alloy
ALLOY_COMMIT=$(git rev-parse --short HEAD)
ALLOY_BRANCH=$(git rev-parse --abbrev-ref HEAD)
cd ../..

echo ""
echo "========================================="
echo "✅ Setup Complete!"
echo "========================================="
echo "Alloy Framework:"
echo "  Branch: $ALLOY_BRANCH"
echo "  Commit: $ALLOY_COMMIT"
echo ""
echo "Next steps:"
echo "  1. Build: ./scripts/build.sh application stm32f407vg"
echo "  2. Flash: ./scripts/flash.sh application stm32f407vg"
echo ""
echo "Or use VSCode: Press Ctrl+Shift+B"
echo "========================================="
