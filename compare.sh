#!/usr/bin/env bash
set -eu
export LC_ALL=C

tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
candidate=${FT_NM:-./ft_nm}
failed=0

for bits in 32 64; do
    object="$tmp/basic_symbols$bits.o"
    cc -m"$bits" -O0 -fno-pic -fno-pie -c tests/basic_symbols.c -o "$object"
    machine="Intel (i386|80386)"
    if [[ $bits == 64 ]]; then
        machine="x86-64"
    fi
    format=$(file -b "$object")
    echo "$bits-bit: $format"
    pattern="^ELF $bits-bit LSB relocatable, $machine,.*not stripped"
    if [[ ! $format =~ $pattern ]]; then
        echo "Unexpected object format for -m$bits" >&2
        exit 1
    fi

    expected=0
    actual=0
    nm "$object" >"$tmp/nm.stdout" 2>"$tmp/nm.stderr" || expected=$?
    if (( expected != 0 )) || [[ ! -s $tmp/nm.stdout ]]; then
        echo "No usable reference from nm for -m$bits" >&2
        cat "$tmp/nm.stderr" >&2
        exit 1
    fi
    "$candidate" "$object" >"$tmp/ft_nm.stdout" 2>"$tmp/ft_nm.stderr" || actual=$?

    for stream in stdout stderr; do
        diff -u "$tmp/nm.$stream" "$tmp/ft_nm.$stream" || failed=1
    done
    if [[ $actual != "$expected" ]]; then
        echo "Exit status: nm=$expected ft_nm=$actual" >&2
        failed=1
    fi
done

exit "$failed"
