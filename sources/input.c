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

static int read_input(FILE *file, t_input *input)
{
	unsigned char chunk[4096];
	size_t capacity = 0;

	for (;;)
	{
		errno = 0;
		const size_t count = fread(chunk, 1, sizeof chunk, file);
		const int error = errno;
		if (ferror(file))
			return error ? error : EIO;
		if (count == 0)
			return feof(file) ? 0 : EIO;
		if (count > SIZE_MAX - input->size)
			return EOVERFLOW;
		const size_t required = input->size + count;
		if (required > capacity)
		{
			if (!capacity)
				capacity = sizeof chunk;
			else if (capacity > SIZE_MAX / 2)
				capacity = required;
			else
				capacity *= 2;
			unsigned char *data = realloc(input->data, capacity);
			if (!data)
				return ENOMEM;
			input->data = data;
		}
		memcpy(input->data + input->size, chunk, count);
		input->size = required;
		if (feof(file))
			return 0;
	}
}

int load_input(const char *path, t_input *input)
{
	*input = (t_input){0};
	errno = 0;
	FILE *file = fopen(path, "rb");
	if (!file)
		return errno ? errno : EIO;

	int error = read_input(file, input);
	errno = 0;
	if (fclose(file) == EOF && !error)
		error = errno ? errno : EIO;
	if (error)
		release_input(input);
	return error;
}
