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

cc -c tests/basic_symbols.c -o "$tmp/valid.o"
cd "$tmp"
mkdir expected actual
cp valid.o another.o
cp valid.o unreadable
chmod 000 unreadable

compare() {
    local label="nm $*" expected=0 actual=0
    if (( $# == 0 )); then
        label='nm (missing a.out)'
        [[ -e a.out ]] && label='nm (present a.out)'
    fi
    printf '\e[1;36m%-32s\e[0m  ' "$label"

    nm "$@" >expected/stdout 2>expected/stderr || expected=$?
    "$candidate" "$@" >actual/stdout 2>actual/stderr || actual=$?
    echo "$expected" >expected/status
    echo "$actual" >actual/status

    sed -i 's/^ft_nm: /nm: /' actual/stderr
    sed -ni '/^$/p; /:$/p' expected/stdout actual/stdout

    if diff -ru --color=always expected actual; then
        printf '\e[1;32mPASS\e[0m\n'
    else
        printf '\e[1;31mFAIL\e[0m\n'
        failed=1
    fi
}

compare
cp valid.o a.out
compare
compare missing
compare missing another_missing
compare .
if [[ -r unreadable ]]; then
    printf '\e[1;33mSKIP\e[0m unreadable (still readable)\n'
else
    compare unreadable
fi
compare valid.o
compare missing valid.o
compare valid.o another.o
compare valid.o missing another.o

exit "$failed"
