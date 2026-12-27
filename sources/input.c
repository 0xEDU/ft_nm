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
	for (;;)
	{
		errno = 0;
		const int first = fgetc(file);
		if (first == EOF)
		{
			const int error = errno;
			if (ferror(file))
				return error ? error : EIO;
			return 0;
		}
		if (input->size == SIZE_MAX)
			return EOVERFLOW;
		size_t capacity = 4096;
		if (input->size)
			capacity = input->size > SIZE_MAX / 2 ? SIZE_MAX : input->size * 2;
		unsigned char *data = realloc(input->data, capacity);
		if (!data)
			return ENOMEM;
		input->data = data;
		data[input->size++] = (unsigned char)first;

		const size_t available = capacity - input->size;
		errno = 0;
		const size_t count = fread(data + input->size, 1, available, file);
		const int error = errno;
		if (ferror(file))
			return error ? error : EIO;
		input->size += count;
		if (count < available)
			return feof(file) ? 0 : EIO;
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
