# Common Shared Library
# This library contains code shared between all firmware targets (bootloader, application, etc.)

# Create static library
add_library(common STATIC
    src/utils.cpp
)

# Include directories
target_include_directories(common PUBLIC
    ${CMAKE_CURRENT_SOURCE_DIR}/include
)

# Link against Alloy HAL (for GPIO, UART, etc.)
target_link_libraries(common PUBLIC
    # Alloy targets will be linked by parent CMakeLists
)

# Compiler options
target_compile_options(common PRIVATE
    -Wall
    -Wextra
    -Wpedantic
    $<$<CONFIG:Debug>:-g3>
    $<$<CONFIG:Release>:-O2>
)

# Define project-wide configuration
target_compile_definitions(common PUBLIC
    PROJECT_NAME="${PROJECT_NAME}"
    PROJECT_VERSION="${PROJECT_VERSION}"
)

message(STATUS "Common library configured")
