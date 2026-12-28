#include "nm.h"

int main(int argc, char *argv[])
{
	const t_arguments arguments = parse_arguments(argc, argv);
	int failures = 0;

	for (int index = 0; index < arguments.count; index++)
	{
		const char *path = arguments.paths[index];
		t_input input;
		const int error = load_input(path, &input);
		if (error)
		{
			report_error(path, error);
			failures++;
			continue;
		}

		failures += process_input(&input, path, arguments.count > 1);
		release_input(&input);
	}
	return failures;
}
