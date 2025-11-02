# Main Application Firmware
# Multi-task RTOS example with sensor reading, display update, and communication

# Create executable
add_executable(application
    main.cpp
    tasks/sensor_task.cpp
    tasks/display_task.cpp
    tasks/comm_task.cpp
)

# Link libraries
target_link_libraries(application PRIVATE
    common
    # Alloy HAL and RTOS will be linked automatically
)

# Include directories
target_include_directories(application PRIVATE
    ${CMAKE_CURRENT_SOURCE_DIR}
)

# Compiler options
target_compile_options(application PRIVATE
    -Wall
    -Wextra
    -Wpedantic
    $<$<CONFIG:Debug>:-g3 -Og>
    $<$<CONFIG:Release>:-O2 -DNDEBUG>
)

# Generate output files (bin, hex, map)
if(NOT ALLOY_BOARD STREQUAL "host")
    # Binary file
    add_custom_command(TARGET application POST_BUILD
        COMMAND ${CMAKE_OBJCOPY} -O binary $<TARGET_FILE:application> ${CMAKE_CURRENT_BINARY_DIR}/application.bin
        COMMENT "Generating binary file"
    )

    # Hex file
    add_custom_command(TARGET application POST_BUILD
        COMMAND ${CMAKE_OBJCOPY} -O ihex $<TARGET_FILE:application> ${CMAKE_CURRENT_BINARY_DIR}/application.hex
        COMMENT "Generating hex file"
    )

    # Print size
    add_custom_command(TARGET application POST_BUILD
        COMMAND ${CMAKE_SIZE} $<TARGET_FILE:application>
        COMMENT "Application size:"
    )
endif()

message(STATUS "Application target configured")
