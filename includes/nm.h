#ifndef NM_H
#define NM_H

#include <errno.h>
#include <stdint.h>
#include <stdio.h>
#include <string.h>

typedef struct arguments
{
	char *const *paths;
	int count;
} t_arguments;

typedef struct input
{
	unsigned char *data;
	size_t size;
} t_input;

typedef struct elf_header
{
	unsigned char class;
	uint64_t e_shoff;
	uint16_t e_shentsize;
	uint16_t e_shnum;
	uint16_t e_shstrndx;
} t_elf_header;

t_arguments parse_arguments(int argc, char *argv[]);
int load_input(const char *path, t_input *input);
void release_input(t_input *input);
bool valid_range(const t_input *input, size_t offset, size_t count,
                 size_t stride);

void report_error(const char *path, int error);
void report_invalid_format(const char *path);
int print_heading(const char *path);

bool decode_elf_header(const t_input *input, t_elf_header *header);
int process_input(const t_input *input, const char *path, bool show_heading);

#endif
