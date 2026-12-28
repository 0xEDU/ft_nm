#include "nm.h"

void report_error(const char *path, int error)
{
	if (error == ENOENT)
		fprintf(stderr, "ft_nm: '%s': No such file\n", path);
	else if (error == EISDIR)
		fprintf(stderr, "ft_nm: Warning: '%s' is a directory\n", path);
	else
		fprintf(stderr, "ft_nm: %s: %s\n", path, strerror(error));
}

int print_heading(const char *path)
{
	if (printf("\n%s:\n", path) < 0)
	{
		report_error(path, errno);
		return -1;
	}
	return 0;
}

void report_invalid_format(const char *path)
{
	fprintf(stderr, "ft_nm: %s: file format not recognized\n", path);
}
