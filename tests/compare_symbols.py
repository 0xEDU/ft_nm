import os
from pathlib import Path
from subprocess import run
from tempfile import TemporaryDirectory

os.environ["LC_ALL"] = "C"
candidate = os.getenv("FT_NM", "./ft_nm")

with TemporaryDirectory() as tmp:
    for bits in (32, 64):
        print(f"\033[36m{bits}-bit\033[0m", end="  ", flush=True)
        obj = Path(tmp) / "basic_symbols.o"
        flags = [f"-m{bits}", "-O0", "-fno-pic", "-fno-pie"]
        run(["cc", *flags, "-c", "tests/basic_symbols.c", "-o", obj], check=True)

        expected = run(["nm", obj], capture_output=True)
        actual = run([candidate, obj], capture_output=True)

        assert actual.stdout == expected.stdout, (actual.stdout, expected.stdout)
        assert actual.stderr == expected.stderr, (actual.stderr, expected.stderr)
        assert actual.returncode == expected.returncode, (actual.returncode, expected.returncode)
        print("\033[32mPASS\033[0m")
