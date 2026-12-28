import os
from pathlib import Path
from subprocess import run
from tempfile import TemporaryDirectory

os.environ["LC_ALL"] = "C"
candidate = os.getenv("FT_NM", "./ft_nm")


def check_valid(path):
    expected = run(["nm", path], capture_output=True, check=True)
    actual = run([candidate, path], capture_output=True, check=True)
    assert actual.stderr == expected.stderr, (path, actual.stderr, expected.stderr)


def check_invalid(path, data, strict=False):
    path.write_bytes(data)
    expected = run(["nm", path], capture_output=True, text=True)
    if strict and expected.returncode == 0 and candidate == "nm":
        print(f"GNU nm accepts {path.name}, M04 requires rejection")
        return
    actual = run([candidate, path], capture_output=True, text=True)
    assert actual.returncode == 1, (path, actual.returncode)
    assert all(line.startswith("bfd plugin: ") for line in actual.stdout.splitlines()), path
    if strict and expected.returncode == 0:
        diagnostic = f"nm: {path}: file format not recognized\n"
    else:
        assert expected.returncode == 1, (path, expected.returncode)
        diagnostic = expected.stderr
    assert actual.stderr.replace("ft_nm: ", "nm: ") == diagnostic, (path, actual.stderr, diagnostic)


def test_headers(directory, bits):
    obj = directory / "test.o"
    executable = directory / "test"
    shared = directory / "test.so"
    machine = "elf_i386" if bits == 32 else "elf_x86_64"
    run(["as", f"--{bits}", "-o", obj], input=b".globl _start\n_start: ret\n", check=True)
    run(["ld", "-m", machine, "-o", executable, obj], check=True)
    run(["ld", "-m", machine, "-shared", "-o", shared, obj], check=True)

    for path, file_type in ((obj, 1), (executable, 2), (shared, 3)):
        data = path.read_bytes()
        assert data[4] == bits // 32 and data[16:18] == file_type.to_bytes(2, "little")
        check_valid(path)

    original = obj.read_bytes()
    header_size = 52 if bits == 32 else 64
    check_invalid(directory / "short-ident", original[:15])
    check_invalid(directory / "short-header", original[:header_size - 1], strict=True)

    for name, offset, value, strict in (
        ("magic", 0, 0, False),
        ("class", 4, 0, True),
        ("encoding", 5, 2, False),
        ("ident-version", 6, 0, False),
        ("type", 16, 4, False),
        ("machine", 18, 40, True),
        ("class-machine", 18, 62 if bits == 32 else 3, True),
        ("version", 20, 0, True),
        ("header-size", 40 if bits == 32 else 52, 0, True),
    ):
        data = bytearray(original)
        data[offset] = value
        check_invalid(directory / name, data, strict)

    print(f"ELF{bits} headers PASS")


with TemporaryDirectory() as workdir:
    for bits in (32, 64):
        test_headers(Path(workdir), bits)
