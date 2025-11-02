#ifndef COMMON_UTILS_H
#define COMMON_UTILS_H

#ifdef __cplusplus
extern "C" {
#endif

/**
 * @brief Get project version string
 * @return Version string (e.g., "1.0.0")
 */
const char* get_version(void);

/**
 * @brief Get build timestamp
 * @return Build timestamp string
 */
const char* get_build_timestamp(void);

/**
 * @brief Initialize common utilities
 */
void common_init(void);

#ifdef __cplusplus
}
#endif

#endif // COMMON_UTILS_H
