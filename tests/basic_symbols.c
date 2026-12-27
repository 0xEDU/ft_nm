extern int external_value;

int initialized_data = 42;
static int local_bss;

int example_function(void)
{
	return initialized_data + local_bss + external_value;
}
