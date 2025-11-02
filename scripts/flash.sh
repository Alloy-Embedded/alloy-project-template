#!/bin/bash

# Flash script for Alloy Project Template
# Usage: ./flash.sh [target] [board]

set -e  # Exit on error

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

TARGET="${1:-application}"
BOARD="${2:-stm32f407vg}"
BUILD_DIR="build-${BOARD}"

echo -e "${GREEN}=========================================${NC}"
echo -e "${GREEN}Flashing Alloy Project${NC}"
echo -e "${GREEN}=========================================${NC}"
echo "Target: $TARGET"
echo "Board : $BOARD"
echo "========================================="

# Find binary files
BINARY_ELF="$BUILD_DIR/$TARGET/$TARGET.elf"
BINARY_BIN="$BUILD_DIR/$TARGET/$TARGET.bin"
BINARY_HEX="$BUILD_DIR/$TARGET/$TARGET.hex"

# Check if binary exists
if [ ! -f "$BINARY_ELF" ] && [ ! -f "$BINARY_BIN" ]; then
    echo -e "${RED}❌ Error: Binary not found${NC}"
    echo "Expected: $BINARY_ELF or $BINARY_BIN"
    echo "Run: ./scripts/build.sh $TARGET $BOARD"
    exit 1
fi

# Flash based on board type
case "$BOARD" in
    bluepill|stm32f103*)
        echo -e "${YELLOW}🔥 Flashing STM32F1 via OpenOCD...${NC}"
        if ! command -v openocd &> /dev/null; then
            echo -e "${RED}❌ Error: OpenOCD not found${NC}"
            echo "Install: brew install openocd (macOS) or apt install openocd (Linux)"
            exit 1
        fi
        openocd -f interface/stlink.cfg -f target/stm32f1x.cfg \
            -c "program $BINARY_ELF verify reset exit"
        ;;

    stm32f407vg|stm32f4*)
        echo -e "${YELLOW}🔥 Flashing STM32F4 via OpenOCD...${NC}"
        if ! command -v openocd &> /dev/null; then
            echo -e "${RED}❌ Error: OpenOCD not found${NC}"
            echo "Install: brew install openocd (macOS) or apt install openocd (Linux)"
            exit 1
        fi
        openocd -f interface/stlink.cfg -f target/stm32f4x.cfg \
            -c "program $BINARY_ELF verify reset exit"
        ;;

    esp32*)
        echo -e "${YELLOW}🔥 Flashing ESP32 via esptool...${NC}"
        if ! command -v esptool.py &> /dev/null; then
            echo -e "${RED}❌ Error: esptool.py not found${NC}"
            echo "Install: pip install esptool"
            exit 1
        fi
        # Find serial port
        if [ -e "/dev/ttyUSB0" ]; then
            PORT="/dev/ttyUSB0"
        elif [ -e "/dev/cu.usbserial-0001" ]; then
            PORT="/dev/cu.usbserial-0001"
        else
            echo -e "${YELLOW}⚠️  Serial port not found, using /dev/ttyUSB0${NC}"
            PORT="/dev/ttyUSB0"
        fi
        esptool.py --chip esp32 --port $PORT write_flash 0x10000 "$BINARY_BIN"
        ;;

    rp_pico|rp2040*)
        echo -e "${YELLOW}🔥 Flashing RP2040 via picotool...${NC}"
        if ! command -v picotool &> /dev/null; then
            echo -e "${RED}❌ Error: picotool not found${NC}"
            echo "Install: https://github.com/raspberrypi/picotool"
            echo ""
            echo "Alternative: Hold BOOTSEL button and drag-drop $BINARY_UF2 to RPI-RP2 drive"
            exit 1
        fi
        picotool load "$BINARY_ELF" --verify --execute
        ;;

    arduino_zero|samd21*)
        echo -e "${YELLOW}🔥 Flashing SAMD21 via BOSSA...${NC}"
        if ! command -v bossac &> /dev/null; then
            echo -e "${RED}❌ Error: bossac not found${NC}"
            echo "Install: brew install bossa (macOS) or apt install bossa-cli (Linux)"
            exit 1
        fi
        # Find serial port
        if [ -e "/dev/ttyACM0" ]; then
            PORT="/dev/ttyACM0"
        elif [ -e "/dev/cu.usbmodem14101" ]; then
            PORT="/dev/cu.usbmodem14101"
        else
            echo -e "${YELLOW}⚠️  Serial port not found, using /dev/ttyACM0${NC}"
            PORT="/dev/ttyACM0"
        fi
        bossac -i -d --port=$PORT -U true -i -e -w -v "$BINARY_BIN" -R
        ;;

    host)
        echo -e "${RED}❌ Error: Cannot flash 'host' target${NC}"
        echo "Run directly: ./$BINARY_ELF"
        exit 1
        ;;

    *)
        echo -e "${RED}❌ Error: Unknown board '$BOARD'${NC}"
        echo "Supported boards: bluepill, stm32f407vg, esp32_devkit, rp_pico, arduino_zero"
        exit 1
        ;;
esac

if [ $? -eq 0 ]; then
    echo ""
    echo -e "${GREEN}=========================================${NC}"
    echo -e "${GREEN}✅ Flashing successful!${NC}"
    echo -e "${GREEN}=========================================${NC}"
    echo "Device should now be running $TARGET firmware"
    echo "========================================="
else
    echo -e "${RED}❌ Flashing failed${NC}"
    exit 1
fi
