#!/usr/bin/env bash
set -eu
source ./tests/compare.sh

prepare_fixtures
for bits in 32 64; do
    object="basic_symbols$bits.o"
    machine="Intel (i386|80386)"
    if [[ $bits == 64 ]]; then
        machine="x86-64"
    fi
    format=$(file -b "$object")
    printf '\n%s%s-bit%s  %s\n\n' "$cyan" "$bits" "$reset" "$format"
    pattern="^ELF $bits-bit LSB relocatable, $machine,.*not stripped"
    if [[ ! $format =~ $pattern ]]; then
        echo "Unexpected object format for -m$bits" >&2
        exit 1
    fi

    capture_outputs "$object"
    if (( expected != 0 )) || [[ ! -s nm.stdout ]]; then
        echo "No usable reference from nm for -m$bits" >&2
        cat "nm.stderr" >&2
        exit 1
    fi
    compare_outputs
done

exit "$failed"
