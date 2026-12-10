#ifndef BANANAFLIX_ANDROID_H
#define BANANAFLIX_ANDROID_H
#include <stddef.h>
#include <stdbool.h>

void bananaflix_android_prepare_environment(void);
const char *bananaflix_android_resource_dir(void);
void bananaflix_android_safe_area(float *top, float *bottom, float *left, float *right, float *keyboard);
void bananaflix_android_pick_file(void);
void bananaflix_android_move_task_to_back(void);
void bananaflix_android_set_landscape(bool on);
void bananaflix_android_log(const unsigned char *bytes, size_t len);
void bananaflix_android_ready(void);

#endif
