#include "nm.h"

#include <assert.h>
#include <stdint.h>

static void test_ranges(void)
{
	const t_input input = {.size = 16};
	const t_input empty = {0};

	assert(valid_range(&input, 0, 16, 1));
	assert(valid_range(&input, 8, 2, 4));
	assert(!valid_range(&input, 8, 9, 1));
	assert(!valid_range(&input, 17, 0, 1));
	assert(valid_range(&input, 16, 0, 1));
	assert(!valid_range(&input, 16, 1, 1));
	assert(!valid_range(&input, SIZE_MAX, 1, 1));
	assert(!valid_range(&input, 0, SIZE_MAX, 8));
	assert(!valid_range(&input, 0, 2, SIZE_MAX / 2 + 1));
	assert(!valid_range(&input, 0, 1, 0));
	assert(valid_range(&empty, 0, 0, 1));
	assert(!valid_range(&empty, 0, 1, 1));
}

static void test_load_failure(void)
{
	t_input input;

	assert(load_input(".", &input) == EISDIR);
	assert(!input.data && input.size == 0);
	assert(load_input(__FILE__, &input) == 0);
	assert(input.data && input.size > 0);
	release_input(&input);
}

static void test_load(const char *path, size_t size)
{
	unsigned char bytes[8193];
	for (size_t index = 0; index < size; index++)
		bytes[index] = (unsigned char)(0xff ^ index ^ (index >> 8));

	FILE *file = fopen(path, "wbx");
	assert(file);
	assert(fwrite(bytes, 1, size, file) == size);
	assert(fclose(file) == 0);

	t_input input;
	assert(load_input(path, &input) == 0);
	assert(input.size == size);
	if (size)
		assert(memcmp(input.data, bytes, size) == 0);
	else
		assert(!input.data);
	release_input(&input);
	assert(!input.data && input.size == 0);
	assert(remove(path) == 0);
}

int main(void)
{
	const char *path = "objects/test-input.bin";

	test_ranges();
	test_load_failure();
	test_load(path, 0);
	test_load(path, 1);
	test_load(path, 8193);
}
