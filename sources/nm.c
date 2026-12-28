#include "nm.h"

int process_input(const t_input *input, const char *path, bool show_heading)
{
	if (!input->size)
		return 1;

	if (show_heading && print_heading(path) < 0)
		return 1;

	return 0;
}
