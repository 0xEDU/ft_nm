#!/usr/bin/env bash
set -eu
export LC_ALL=C

tmp=$(mktemp -d)
tmp=$(realpath "$tmp")
trap 'rm -rf -- "$tmp"' EXIT
candidate=${FT_NM:-./ft_nm}
if [[ $candidate == */* && $candidate != /* ]]; then
    candidate="$PWD/$candidate"
fi
failed=0

cyan=$'\e[1;36m'
green=$'\e[1;32m'
red=$'\e[1;31m'
yellow=$'\e[1;33m'
reset=$'\e[0m'

compare() {
    local expected=0 actual=0 mismatch=0 stream
    local label
    if (( $# )); then
        label="nm $*"
    elif [[ -e a.out ]]; then
        label='nm (present a.out)'
    else
        label='nm (missing a.out)'
    fi
    printf '%s%-48s%s  ' "$cyan" "$label" "$reset"

    nm "$@" >nm.stdout 2>nm.stderr || expected=$?
    "$candidate" "$@" >ft_nm.stdout 2>ft_nm.stderr || actual=$?

    sed -i 's/^ft_nm: /nm: /' ft_nm.stderr
    sed -Ei '/^([[:xdigit:]]{8}|[[:xdigit:]]{16}| {8}| {16}) [[:alpha:]?] /d' \
        nm.stdout ft_nm.stdout

    for stream in stdout stderr; do
        diff -u --color=always --label "nm.$stream" --label "ft_nm.$stream" \
            "nm.$stream" "ft_nm.$stream" || mismatch=1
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
    cc -m"$bits" -O0 -fno-pic -fno-pie -c tests/basic_symbols.c -o "$tmp/basic_symbols$bits.o"
done

cd "$tmp"
compare
cp basic_symbols64.o a.out
compare
compare missing
compare missing another-missing
compare .
cp a.out unreadable
chmod 000 unreadable
if [[ -r unreadable ]]; then
    printf '%s%-48s%s  %sSKIP%s (still readable)\n' "$cyan" 'nm unreadable' "$reset" "$yellow" "$reset"
else
    compare unreadable
fi
compare basic_symbols32.o
compare missing basic_symbols64.o
compare basic_symbols32.o basic_symbols64.o
compare basic_symbols32.o missing basic_symbols64.o

exit "$failed"
