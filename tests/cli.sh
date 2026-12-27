#!/usr/bin/env bash
set -eu
source ./tests/compare.sh

compare() {
    local label
    if (( $# )); then
        label="nm $*"
    elif [[ -e a.out ]]; then
        label='nm (present a.out)'
    else
        label='nm (missing a.out)'
    fi
    printf '%s%-48s%s  ' "$cyan" "$label" "$reset"

    capture_outputs "$@"
    sed -i 's/^ft_nm: /nm: /' ft_nm.stderr
    sed -Ei '/^([[:xdigit:]]{8}|[[:xdigit:]]{16}| {8}| {16}) [[:alpha:]?] /d' \
        nm.stdout ft_nm.stdout

    compare_outputs
}

prepare_fixtures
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
