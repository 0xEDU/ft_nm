import os
from shutil import rmtree
from subprocess import run

os.environ["LC_ALL"] = "C"
candidate = os.getenv("FT_NM", "./ft_nm")

workdir = "tests/.symbols"
os.mkdir(workdir)
try:
    for bits in (32, 64):
        obj = f"{workdir}/basic_symbols.o"
        flags = [f"-m{bits}", "-O0", "-fno-pic", "-fno-pie"]
        run(["cc", *flags, "-c", "tests/basic_symbols.c", "-o", obj], check=True)
        expected = run(["nm", obj], capture_output=True, check=True)
        actual = run([candidate, obj], capture_output=True, check=True)
        assert actual.stdout == expected.stdout, (bits, actual.stdout, expected.stdout)
        assert actual.stderr == expected.stderr, (bits, actual.stderr, expected.stderr)
        print(f"\033[36m{bits}-bit \033[32mPASS\033[0m")
finally:
    rmtree(workdir)
