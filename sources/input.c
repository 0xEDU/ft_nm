#include "nm.h"

#include <stdlib.h>

bool valid_range(const t_input *input, size_t offset, size_t count,
                 size_t stride)
{
	if (offset > input->size || stride == 0)
		return false;
	return count <= (input->size - offset) / stride;
}

void release_input(t_input *input)
{
	free(input->data);
	*input = (t_input){0};
}

static int read_input(FILE *file, t_input *input)
{
	if (fgetc(file) == EOF)
		return ferror(file) ? errno : 0;
	if (fseek(file, 0, SEEK_END) != 0)
		return errno;
	const long length = ftell(file);
	if (length < 0 || fseek(file, 0, SEEK_SET) != 0)
		return errno;
	if (length == 0)
		return 0;

	const size_t size = (size_t)length;
	input->data = malloc(size);
	if (!input->data)
		return ENOMEM;
	if (fread(input->data, 1, size, file) != size)
		return ferror(file) ? errno : EIO;
	input->size = size;
	return 0;
}

int load_input(const char *path, t_input *input)
{
	*input = (t_input){0};
	FILE *file = fopen(path, "rb");
	if (!file)
		return errno;

	int error = read_input(file, input);
	if (fclose(file) == EOF && !error)
		error = errno;
	if (error)
		release_input(input);
	return error;
}
