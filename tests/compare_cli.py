import atexit
import os
from pathlib import Path
from shutil import copyfile, rmtree
from subprocess import run

os.environ["LC_ALL"] = "C"
candidate = os.getenv("FT_NM", "./ft_nm")
if "/" in candidate:
    candidate = os.path.abspath(candidate)


def output(program, args):
    result = run([program, *args], cwd=workdir, capture_output=True, text=True)
    headings = [line for line in result.stdout.splitlines() if not line or line.endswith(":")]
    return headings, result.stderr.replace("ft_nm: ", "nm: "), result.returncode


def compare(*args):
    expected = output("nm", args)
    actual = output(candidate, args)
    assert actual == expected, (args, actual, expected)
    print("\033[36mnm", *args, "\033[32mPASS\033[0m")


workdir = "tests/.cli"
os.mkdir(workdir)
atexit.register(rmtree, workdir)

valid = f"{workdir}/valid.o"
run(["cc", "-c", "tests/basic_symbols.c", "-o", valid], check=True)

compare()
copyfile(valid, f"{workdir}/a.out")
compare()
compare("missing")
compare("missing", "another_missing")
compare(".")
compare("valid.o")
compare("missing", "valid.o")
compare("valid.o", "a.out")
compare("valid.o", "missing", "a.out")

unreadable = copyfile(valid, f"{workdir}/unreadable")
os.chmod(unreadable, 0)
if not os.access(unreadable, os.R_OK):
    compare("unreadable")

Path(workdir, "empty").touch()

compare("empty")
compare("empty", "valid.o")
compare("valid.o", "empty", "a.out")
compare("empty", "empty")
compare(".", "valid.o")
compare("missing", "empty", "valid.o")

Path(workdir, "invalid").write_bytes(b"not an ELF file\n")
compare("valid.o", "invalid", "a.out")
compare("invalid", "invalid")
compare("invalid", "valid.o")
compare("missing", "invalid")
