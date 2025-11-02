# Alloy Project Template

A production-ready project template for embedded systems using the [Alloy Framework](https://github.com/lgili/corezero) as a Git submodule.

## Features

- ✅ **Clean Separation**: Your code separate from framework (via Git submodule)
- ✅ **Multi-Target Build**: Bootloader + Application in one repository
- ✅ **Custom Board Support**: Easy definition of custom hardware
- ✅ **RTOS Example**: Multi-task application with IPC primitives
- ✅ **VSCode Integration**: Build, flash, and debug with one click
- ✅ **Helper Scripts**: Simple commands for common tasks
- ✅ **Production Ready**: Best practices built-in

## Quick Start

### 1. Clone Template

```bash
# Create new project from this template
gh repo create my-firmware --template alloy-project-template
cd my-firmware

# Or clone directly
git clone --recursive https://github.com/yourusername/alloy-project-template my-firmware
cd my-firmware
```

### 2. Initialize Alloy Submodule

```bash
# Run setup script to initialize Alloy framework
./scripts/setup-submodule.sh
```

### 3. Build Application

```bash
# Build for STM32F407 Discovery board
./scripts/build.sh application stm32f407vg

# Or use VSCode: Press Ctrl+Shift+B → "Build Application"
```

### 4. Flash to Device

```bash
# Flash application to hardware
./scripts/flash.sh application stm32f407vg

# Or use VSCode: Run task "Flash Application"
```

## Project Structure

```
my-project/
├── external/
│   └── alloy/              # Alloy framework (Git submodule)
├── boards/
│   └── custom_stm32f407/   # Your custom board definitions
├── common/                 # Shared library for all targets
│   ├── include/
│   └── src/
├── bootloader/             # Bootloader firmware (optional)
│   ├── main.cpp
│   └── CMakeLists.txt
├── application/            # Main application firmware
│   ├── main.cpp
│   ├── tasks/              # RTOS task implementations
│   └── CMakeLists.txt
├── tests/                  # Unit tests
├── scripts/                # Helper scripts
│   ├── setup-submodule.sh
│   ├── build.sh
│   └── flash.sh
├── .vscode/                # VSCode configuration
└── docs/                   # Documentation
```

## Supported Platforms

| Platform | MCU | Board | Status |
|----------|-----|-------|--------|
| STM32F1 | STM32F103C8 | Blue Pill | ✅ Tested |
| STM32F4 | STM32F407VG | Discovery | ✅ Tested |
| ESP32 | ESP32 | DevKit | ✅ Tested |
| RP2040 | RP2040 | Raspberry Pi Pico | ✅ Tested |
| SAMD21 | ATSAMD21G18 | Arduino Zero | ✅ Tested |

## Adding Custom Boards

See [docs/CUSTOM_BOARDS.md](docs/CUSTOM_BOARDS.md) for detailed instructions.

Quick example:

```cpp
// boards/my_board/board.hpp
#include "external/alloy/boards/stm32f407vg/board.hpp"

namespace Board {
    inline constexpr const char* name = "My Custom Board";

    // Define custom pins
    using StatusLed = alloy::hal::stm32f4::GpioPin<48>;  // PC0
}
```

## Adding New Targets

```bash
# 1. Create target directory
mkdir my_target
cp application/CMakeLists.txt my_target/

# 2. Write your code
vim my_target/main.cpp

# 3. Add to root CMakeLists.txt
echo "add_subdirectory(my_target)" >> CMakeLists.txt

# 4. Build
./scripts/build.sh my_target stm32f407vg
```

## Documentation

- [Project Structure](docs/STRUCTURE.md) - Detailed architecture
- [Custom Boards](docs/CUSTOM_BOARDS.md) - Creating custom boards
- [Build System](docs/BUILD.md) - CMake configuration
- [Deployment](docs/DEPLOYMENT.md) - Production deployment guide

## Prerequisites

### Toolchains

- **STM32**: [xPack ARM Toolchain](https://xpack.github.io/arm-none-eabi-gcc/)
- **ESP32**: [ESP-IDF](https://docs.espressif.com/projects/esp-idf/)
- **RP2040**: [Raspberry Pi Pico SDK](https://github.com/raspberrypi/pico-sdk)

### Tools

- **CMake** 3.20+ ([download](https://cmake.org/download/))
- **Git** ([download](https://git-scm.com/downloads))
- **Python** 3.8+ (for scripts)
- **VSCode** (optional but recommended)

### Flashers

- **OpenOCD** (STM32)
- **esptool.py** (ESP32)
- **picotool** (RP2040)

## Example: RTOS Multi-Task Application

The template includes a complete RTOS example with:

- **Sensor Task** (high priority) - Reads sensor data
- **Display Task** (normal priority) - Updates display
- **Communication Task** (normal priority) - Network communication
- **Idle Task** (low priority) - Power management

IPC mechanisms demonstrated:
- Message queues for data transfer
- Mutexes for shared resource protection
- Event flags for task synchronization

## Updating Alloy Framework

```bash
# Update to latest Alloy version
cd external/alloy
git pull origin main
cd ../..
git add external/alloy
git commit -m "Update Alloy framework"

# Or update submodule directly
git submodule update --remote external/alloy
```

## Troubleshooting

### Submodule not initialized

```bash
git submodule update --init --recursive
```

### CMake can't find toolchain

```bash
# Set toolchain path manually
export PATH="/path/to/toolchain/bin:$PATH"
cmake -B build -DBOARD=stm32f407vg
```

### Build errors

```bash
# Clean and rebuild
./scripts/clean.sh
./scripts/build.sh application stm32f407vg
```

## Contributing

Contributions welcome! Please see [CONTRIBUTING.md](CONTRIBUTING.md).

## License

This template is licensed under the MIT License. See [LICENSE](LICENSE) for details.

The Alloy framework (submodule) has its own license.

## Support

- **Issues**: [GitHub Issues](https://github.com/yourusername/alloy-project-template/issues)
- **Discussions**: [GitHub Discussions](https://github.com/yourusername/alloy-project-template/discussions)
- **Alloy Framework**: [corezero repository](https://github.com/lgili/corezero)
