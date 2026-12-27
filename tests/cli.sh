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

compare() {
    local expected=0 actual=0 mismatch=0 stream
    if (( $# )); then
        printf 'nm %s  ' "$*"
    elif [[ -e a.out ]]; then
        printf 'nm (present a.out)  '
    else
        printf 'nm (missing a.out)  '
    fi

    nm "$@" >nm.stdout 2>nm.stderr || expected=$?
    "$candidate" "$@" >ft_nm.stdout 2>ft_nm.stderr || actual=$?

    sed -i 's/^ft_nm: /nm: /' ft_nm.stderr
    sed -Ei '/^([[:xdigit:]]{8}|[[:xdigit:]]{16}| {8}| {16}) [[:alpha:]?] /d' \
        nm.stdout ft_nm.stdout

    for stream in stdout stderr; do
        diff -u --color=always "nm.$stream" "ft_nm.$stream" || mismatch=1
    done
    if [[ $actual != "$expected" ]]; then
        echo "Exit status: nm=$expected ft_nm=$actual" >&2
        mismatch=1
    fi

    if (( mismatch )); then
        printf '\e[1;31mFAIL\e[0m\n'
        failed=1
    else
        printf '\e[1;32mPASS\e[0m\n'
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
    echo "SKIP unreadable (still readable)"
else
    compare unreadable
fi
compare basic_symbols32.o
compare missing basic_symbols64.o
compare basic_symbols32.o basic_symbols64.o
compare basic_symbols32.o missing basic_symbols64.o

exit "$failed"
