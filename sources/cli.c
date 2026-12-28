#include "nm.h"

static int process_file(const char *path, bool show_heading)
{
	t_input input;
	const int error = load_input(path, &input);
	if (error)
	{
		report_error(path, error);
		return 1;
	}

	int status = input.size == 0;
	if (input.size && show_heading && print_heading(path) < 0)
		status = 1;
	release_input(&input);
	return status;
}

int run_cli(int argc, char *argv[])
{
	const t_arguments arguments = parse_arguments(argc, argv);
	int failures = 0;

	for (int index = 0; index < arguments.count; index++)
		failures += process_file(arguments.paths[index], arguments.count > 1);
	return failures;
}
