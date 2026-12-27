import os
from shutil import copyfile
from subprocess import run
from tempfile import TemporaryDirectory

os.environ["LC_ALL"] = "C"
candidate = os.getenv("FT_NM", "./ft_nm")
if "/" in candidate:
    candidate = os.path.abspath(candidate)


def output(program, args):
    result = run([program, *args], cwd=tmp, capture_output=True, text=True)
    headings = [line for line in result.stdout.splitlines() if not line or line.endswith(":")]
    return headings, result.stderr.replace("ft_nm: ", "nm: "), result.returncode


def compare(*args):
    expected = output("nm", args)
    actual = output(candidate, args)
    assert actual == expected, (args, actual, expected)
    print("\033[36mnm", *args, "\033[32mPASS\033[0m")


with TemporaryDirectory() as tmp:
    valid = f"{tmp}/valid.o"
    run(["cc", "-c", "tests/basic_symbols.c", "-o", valid], check=True)

    compare()
    copyfile(valid, f"{tmp}/a.out")
    compare()
    compare("missing")
    compare("missing", "another_missing")
    compare(".")
    compare("valid.o")
    compare("missing", "valid.o")
    compare("valid.o", "a.out")
    compare("valid.o", "missing", "a.out")

    unreadable = copyfile(valid, f"{tmp}/unreadable")
    os.chmod(unreadable, 0)
    if not os.access(unreadable, os.R_OK):
        compare("unreadable")
