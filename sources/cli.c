#include "nm.h"

static void report_error(const char *path, int error)
{
	if (error == ENOENT)
		fprintf(stderr, "ft_nm: '%s': No such file\n", path);
	else if (error == EISDIR)
		fprintf(stderr, "ft_nm: Warning: '%s' is a directory\n", path);
	else
		fprintf(stderr, "ft_nm: %s: %s\n", path, strerror(error));
}

static bool process_file(const char *path, bool show_heading)
{
	FILE *file = fopen(path, "rb");
	if (!file)
	{
		report_error(path, errno);
		return false;
	}

	// Linux allows opening a directory, but reading it fails.
	int error = 0;
	if (fgetc(file) == EOF && ferror(file))
		error = errno;
	if (fclose(file) == EOF && !error)
		error = errno;
	if (error)
	{
		report_error(path, error);
		return false;
	}

	if (show_heading && printf("\n%s:\n", path) < 0)
	{
		report_error(path, errno);
		return false;
	}
	return true;
}

int run_cli(int argc, char *argv[])
{
	if (argc <= 1)
		return !process_file("a.out", false);

	const bool show_heading = argc > 2;
	int failures = 0;
	for (int index = 1; index < argc; index++)
	{
		if (!process_file(argv[index], show_heading))
			failures++;
	}
	return failures;
}
