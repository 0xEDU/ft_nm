#!/usr/bin/env bash
set -eu
export LC_ALL=C

tmp=$(mktemp -d)
tmp=$(realpath "$tmp")
trap 'rm -rf -- "$tmp"' EXIT
candidate=${FT_NM:-./ft_nm}
failed=0

cyan=$'\e[1;36m'
green=$'\e[1;32m'
red=$'\e[1;31m'
reset=$'\e[0m'

if [[ $candidate == */* && $candidate != /* ]]; then
    candidate="$PWD/$candidate"
fi

compare() {
    local mode=$1 expected=0 actual=0 mismatch=0 stream
    shift

    nm "$@" >"$tmp/nm.stdout" 2>"$tmp/nm.stderr" || expected=$?
    if [[ $mode == symbols ]] && [[ $expected != 0 || ! -s $tmp/nm.stdout ]]; then
        echo "No usable reference from nm for $1" >&2
        cat "$tmp/nm.stderr" >&2
        exit 1
    fi
    "$candidate" "$@" >"$tmp/ft_nm.stdout" 2>"$tmp/ft_nm.stderr" || actual=$?

    sed -i 's/^ft_nm: /nm: /' "$tmp/ft_nm.stderr"
    if [[ $mode == cli ]]; then
        # Ignore symbol rows, preserving headings and blank lines.
        sed -Ei '/^([[:xdigit:]]{8}|[[:xdigit:]]{16}| {8}| {16}) [[:alpha:]?] /d' \
            "$tmp/nm.stdout" "$tmp/ft_nm.stdout"
    fi

    for stream in stdout stderr; do
        diff -u --color=always --label "nm.$stream" --label "ft_nm.$stream" \
            "$tmp/nm.$stream" "$tmp/ft_nm.$stream" || mismatch=1
    done
    if [[ $actual != "$expected" ]]; then
        echo "Exit status: nm=$expected ft_nm=$actual" >&2
        mismatch=1
    fi

    if (( mismatch )); then
        printf '\n%sFAIL%s\n' "$red" "$reset"
        failed=1
    else
        printf '%sPASS%s\n' "$green" "$reset"
    fi
}

for bits in 32 64; do
    object="$tmp/basic_symbols$bits.o"
    cc -m"$bits" -O0 -fno-pic -fno-pie -c tests/basic_symbols.c -o "$object"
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

    compare symbols "$object"
done

cd "$tmp"
printf '\n%sFile operands%s\n' "$cyan" "$reset"
compare_cli() {
    printf 'nm %s  ' "$*"
    compare cli "$@"
}

printf "nm (missing a.out)  "
compare cli
cp basic_symbols64.o a.out
printf "nm (present a.out)  "
compare cli
compare_cli missing
compare_cli missing another-missing
compare_cli .
cp a.out unreadable
chmod 000 unreadable
if [[ -r unreadable ]]; then
    echo "SKIP unreadable (still readable)"
else
    compare_cli unreadable
fi
compare_cli basic_symbols32.o
compare_cli missing basic_symbols64.o
compare_cli basic_symbols32.o basic_symbols64.o
compare_cli basic_symbols32.o missing basic_symbols64.o

exit "$failed"
