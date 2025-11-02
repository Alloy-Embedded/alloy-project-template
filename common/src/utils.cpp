#include "utils.h"

// Build information (set by CMake)
#ifndef PROJECT_VERSION
#define PROJECT_VERSION "unknown"
#endif

extern "C" {

const char* get_version(void) {
    return PROJECT_VERSION;
}

const char* get_build_timestamp(void) {
    return __DATE__ " " __TIME__;
}

void common_init(void) {
    // Common initialization code
    // Can be extended as needed
}

} // extern "C"
