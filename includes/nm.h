#ifndef NM_H
#define NM_H

#include <errno.h>
#include <stdio.h>
#include <string.h>

typedef struct input
{
	unsigned char *data;
	size_t size;
} t_input;

int load_input(const char *path, t_input *input);
void release_input(t_input *input);
bool valid_range(const t_input *input, size_t offset, size_t count,
                 size_t stride);

int run_cli(int argc, char *argv[]);

#endif
