#include "nm.h"

static void report_error(const char *path, int error)
{
	if (error == ENOENT)
	{
		fputs("ft_nm: '", stderr);
		fputs(path, stderr);
		fputs("': No such file\n", stderr);
	}
	else if (error == EISDIR)
	{
		fputs("ft_nm: Warning: '", stderr);
		fputs(path, stderr);
		fputs("' is a directory\n", stderr);
	}
	else
	{
		fputs("ft_nm: ", stderr);
		errno = error;
		perror(path);
	}
}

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
	if (input.size && show_heading && printf("\n%s:\n", path) < 0)
	{
		report_error(path, errno);
		status = 1;
	}
	release_input(&input);
	return status;
}

int run_cli(int argc, char *argv[])
{
	if (argc <= 1)
		return process_file("a.out", false);

	const bool show_heading = argc > 2;
	int failures = 0;

	for (int index = 1; index < argc; index++)
		failures += process_file(argv[index], show_heading);
	return failures;
}
