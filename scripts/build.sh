#!/bin/bash

# Build script for Alloy Project Template
# Usage: ./build.sh [target] [board] [build_type]

set -e  # Exit on error

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Default values
TARGET="${1:-application}"
BOARD="${2:-stm32f407vg}"
BUILD_TYPE="${3:-Debug}"
BUILD_DIR="build-${BOARD}"

echo -e "${GREEN}=========================================${NC}"
echo -e "${GREEN}Building Alloy Project${NC}"
echo -e "${GREEN}=========================================${NC}"
echo "Target     : $TARGET"
echo "Board      : $BOARD"
echo "Build Type : $BUILD_TYPE"
echo "Build Dir  : $BUILD_DIR"
echo "========================================="

# Check if Alloy submodule is initialized
if [ ! -f "external/alloy/CMakeLists.txt" ]; then
    echo -e "${RED}❌ Error: Alloy submodule not initialized${NC}"
    echo "Run: ./scripts/setup-submodule.sh"
    exit 1
fi

# Detect toolchain based on board
case "$BOARD" in
    bluepill|stm32f407vg|stm32f103|stm32f4*)
        TOOLCHAIN="-DCMAKE_TOOLCHAIN_FILE=external/alloy/cmake/toolchains/arm-none-eabi.cmake"
        ;;
    esp32*)
        TOOLCHAIN=""  # ESP-IDF handles toolchain
        ;;
    rp_pico|rp2040*)
        TOOLCHAIN="-DCMAKE_TOOLCHAIN_FILE=external/alloy/cmake/toolchains/arm-none-eabi.cmake"
        ;;
    arduino_zero|samd21*)
        TOOLCHAIN="-DCMAKE_TOOLCHAIN_FILE=external/alloy/cmake/toolchains/arm-none-eabi.cmake"
        ;;
    host)
        TOOLCHAIN=""  # Use system compiler
        ;;
    *)
        echo -e "${YELLOW}⚠️  Warning: Unknown board '$BOARD', assuming ARM toolchain${NC}"
        TOOLCHAIN="-DCMAKE_TOOLCHAIN_FILE=external/alloy/cmake/toolchains/arm-none-eabi.cmake"
        ;;
esac

# Configure CMake
echo ""
echo -e "${YELLOW}📝 Configuring CMake...${NC}"
cmake -B "$BUILD_DIR" \
    -DALLOY_BOARD="$BOARD" \
    -DCMAKE_BUILD_TYPE="$BUILD_TYPE" \
    $TOOLCHAIN

if [ $? -ne 0 ]; then
    echo -e "${RED}❌ CMake configuration failed${NC}"
    exit 1
fi

# Build target
echo ""
echo -e "${YELLOW}🔨 Building $TARGET...${NC}"
cmake --build "$BUILD_DIR" --target "$TARGET" -j$(nproc 2>/dev/null || sysctl -n hw.ncpu 2>/dev/null || echo 4)

if [ $? -ne 0 ]; then
    echo -e "${RED}❌ Build failed${NC}"
    exit 1
fi

# Find binary
BINARY_ELF="$BUILD_DIR/$TARGET/$TARGET.elf"
BINARY_BIN="$BUILD_DIR/$TARGET/$TARGET.bin"
BINARY_HEX="$BUILD_DIR/$TARGET/$TARGET.hex"

echo ""
echo -e "${GREEN}=========================================${NC}"
echo -e "${GREEN}✅ Build successful!${NC}"
echo -e "${GREEN}=========================================${NC}"

# Print binary size if available
if [ -f "$BINARY_ELF" ]; then
    echo "Binary: $BINARY_ELF"

    # Try to get size using arm-none-eabi-size or size
    if command -v arm-none-eabi-size &> /dev/null; then
        echo ""
        arm-none-eabi-size "$BINARY_ELF"
    elif command -v size &> /dev/null; then
        echo ""
        size "$BINARY_ELF"
    fi

    echo ""
    echo "Output files:"
    [ -f "$BINARY_ELF" ] && echo "  - $BINARY_ELF"
    [ -f "$BINARY_BIN" ] && echo "  - $BINARY_BIN"
    [ -f "$BINARY_HEX" ] && echo "  - $BINARY_HEX"
fi

echo ""
echo "Next step:"
echo "  ./scripts/flash.sh $TARGET $BOARD"
echo "========================================="
