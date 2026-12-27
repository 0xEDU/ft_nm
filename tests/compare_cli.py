import os
from pathlib import Path
from shutil import copyfile
from subprocess import run
from tempfile import TemporaryDirectory

os.environ["LC_ALL"] = "C"
candidate = os.getenv("FT_NM", "./ft_nm")
if "/" in candidate:
    candidate = os.path.abspath(candidate)


def headings(output):
    return [line for line in output.splitlines() if not line or line.endswith(":")]


def compare(*args):
    label = " ".join(args) or ("(present a.out)" if default.exists() else "(missing a.out)")
    print(f"\033[36mnm {label}\033[0m", end="  ", flush=True)
    expected = run(["nm", *args], cwd=tmp, capture_output=True, text=True)
    actual = run([candidate, *args], cwd=tmp, capture_output=True, text=True)

    assert headings(actual.stdout) == headings(expected.stdout), (actual.stdout, expected.stdout)
    stderr = actual.stderr.replace("ft_nm: ", "nm: ")
    assert stderr == expected.stderr, (stderr, expected.stderr)
    assert actual.returncode == expected.returncode, (actual.returncode, expected.returncode)
    print("\033[32mPASS\033[0m")


with TemporaryDirectory() as tmp:
    default = Path(tmp) / "a.out"
    valid = Path(tmp) / "valid.o"
    run(["cc", "-c", "tests/basic_symbols.c", "-o", valid], check=True)
    copyfile(valid, Path(tmp) / "another.o")

    compare()
    copyfile(valid, default)
    compare()
    compare("missing")
    compare("missing", "another_missing")
    compare(".")
    compare("valid.o")
    compare("missing", "valid.o")
    compare("valid.o", "another.o")
    compare("valid.o", "missing", "another.o")

    unreadable = copyfile(valid, Path(tmp) / "unreadable")
    unreadable.chmod(0)
    if not os.access(unreadable, os.R_OK):
        compare("unreadable")
