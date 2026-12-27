#!/usr/bin/env bash
export LC_ALL=C

failed=0

cyan=$'\e[1;36m'
green=$'\e[1;32m'
red=$'\e[1;31m'
yellow=$'\e[1;33m'
reset=$'\e[0m'

prepare_fixtures() {
    local bits
    tmp=$(mktemp -d)
    tmp=$(realpath "$tmp")
    trap 'rm -rf -- "$tmp"' EXIT
    candidate=${FT_NM:-./ft_nm}
    if [[ $candidate == */* && $candidate != /* ]]; then
        candidate="$PWD/$candidate"
    fi

    for bits in 32 64; do
        cc -m"$bits" -O0 -fno-pic -fno-pie -c tests/basic_symbols.c -o "$tmp/basic_symbols$bits.o"
    done
    cd "$tmp"
}

capture_outputs() {
    expected=0
    actual=0
    nm "$@" >nm.stdout 2>nm.stderr || expected=$?
    "$candidate" "$@" >ft_nm.stdout 2>ft_nm.stderr || actual=$?
}

compare_outputs() {
    local mismatch=0 stream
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
