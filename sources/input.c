#include "nm.h"

#include <stdint.h>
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

static int io_error(void)
{
	return errno ? errno : EIO;
}

static int read_input(FILE *file, t_input *input)
{
	errno = 0;
	if (fgetc(file) == EOF)
	{
		const int error = io_error();
		return feof(file) ? 0 : error;
	}
	if (fseek(file, 0, SEEK_END) != 0)
		return io_error();
	const long length = ftell(file);
	if (length < 0 || fseek(file, 0, SEEK_SET) != 0)
		return io_error();
	if (length == 0)
		return 0;
	if ((uintmax_t)length > SIZE_MAX)
		return EOVERFLOW;

	const size_t size = (size_t)length;
	input->data = malloc(size);
	if (!input->data)
		return ENOMEM;
	errno = 0;
	if (fread(input->data, 1, size, file) != size)
		return io_error();
	input->size = size;
	return 0;
}

int load_input(const char *path, t_input *input)
{
	*input = (t_input){0};
	errno = 0;
	FILE *file = fopen(path, "rb");
	if (!file)
		return io_error();

	int error = read_input(file, input);
	errno = 0;
	if (fclose(file) == EOF && !error)
		error = io_error();
	if (error)
		release_input(input);
	return error;
}
