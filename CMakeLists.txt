cmake_minimum_required(VERSION 3.20)

# Project definition
project(MyAlloyProject
    VERSION 1.0.0
    DESCRIPTION "Production firmware based on Alloy Framework"
    LANGUAGES CXX C ASM
)

# C++ Standard
set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)

# Export compile commands for IDE/LSP
set(CMAKE_EXPORT_COMPILE_COMMANDS ON)

# Build configuration
message(STATUS "========================================")
message(STATUS "${PROJECT_NAME} Configuration")
message(STATUS "========================================")
message(STATUS "  Version     : ${PROJECT_VERSION}")
message(STATUS "  Build Type  : ${CMAKE_BUILD_TYPE}")
message(STATUS "  C++ Standard: ${CMAKE_CXX_STANDARD}")
message(STATUS "========================================")

# Board selection (can be from Alloy or custom)
set(ALLOY_BOARD "stm32f407vg" CACHE STRING "Target board (from Alloy or boards/ directory)")
set_property(CACHE ALLOY_BOARD PROPERTY STRINGS
    "host"
    "bluepill"
    "stm32f407vg"
    "esp32_devkit"
    "rp_pico"
    "arduino_zero"
    "custom_stm32f407"
)

message(STATUS "Selected Board: ${ALLOY_BOARD}")

# Add custom boards directory to CMAKE_MODULE_PATH
# This allows CMake to find custom board definitions before Alloy's boards
list(APPEND CMAKE_MODULE_PATH "${CMAKE_CURRENT_SOURCE_DIR}/boards")

# Include Alloy framework
if(NOT EXISTS "${CMAKE_CURRENT_SOURCE_DIR}/external/alloy/CMakeLists.txt")
    message(FATAL_ERROR
        "Alloy submodule not initialized!\n"
        "Run: ./scripts/setup-submodule.sh\n"
        "Or: git submodule update --init --recursive"
    )
endif()

add_subdirectory(external/alloy)
message(STATUS "Alloy framework loaded from: external/alloy")

# Common shared library (used by all targets)
add_subdirectory(common)

# Firmware targets
# Uncomment the targets you want to build

# Bootloader (optional - for field updates, dual-bank, etc.)
add_subdirectory(bootloader)

# Main application (RTOS multi-task example)
add_subdirectory(application)

# Unit tests (host platform only)
option(BUILD_TESTING "Build unit tests" OFF)
if(BUILD_TESTING)
    enable_testing()
    add_subdirectory(tests)
endif()

# Print configuration summary
message(STATUS "========================================")
message(STATUS "Targets configured:")
message(STATUS "  - common (shared library)")
message(STATUS "  - bootloader (optional firmware)")
message(STATUS "  - application (main firmware)")
if(BUILD_TESTING)
    message(STATUS "  - tests (unit tests)")
endif()
message(STATUS "========================================")
message(STATUS "Build commands:")
message(STATUS "  cmake --build build --target bootloader")
message(STATUS "  cmake --build build --target application")
message(STATUS "========================================")
