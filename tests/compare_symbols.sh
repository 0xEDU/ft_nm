#!/usr/bin/env bash
set -eu
export LC_ALL=C

tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
candidate=${FT_NM:-./ft_nm}
failed=0
expected="$tmp/expected"
actual="$tmp/actual"
mkdir "$expected" "$actual"

for bits in 32 64; do
    object="$tmp/basic_symbols$bits.o"
    cc -m"$bits" -O0 -fno-pic -fno-pie -c tests/basic_symbols.c -o "$object"
    format=$(file -b "$object")
    printf '\e[1;36m%s-bit\e[0m  %s\n' "$bits" "$format"
    machine="Intel (i386|80386)"
    if [[ $bits == 64 ]]; then
        machine="x86-64"
    fi
    pattern="^ELF $bits-bit LSB relocatable, $machine,.*not stripped"
    if [[ ! $format =~ $pattern ]]; then
        echo "Unexpected object format for -m$bits" >&2
        exit 1
    fi

    if ! nm "$object" >"$expected/stdout" 2>"$expected/stderr" || [[ ! -s $expected/stdout ]]; then
        echo "No usable reference from nm for -m$bits" >&2
        cat "$expected/stderr" >&2
        exit 1
    fi
    echo 0 >"$expected/status"
    status=0
    "$candidate" "$object" >"$actual/stdout" 2>"$actual/stderr" || status=$?
    echo "$status" >"$actual/status"

    if diff -ru --color=always "$expected" "$actual"; then
        printf '\e[1;32mPASS\e[0m\n'
    else
        printf '\e[1;31mFAIL\e[0m\n'
        failed=1
    fi
done

exit "$failed"
