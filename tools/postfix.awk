# Check simple increments whose result is discarded in formatted C code.
/^[[:space:]]*\+\+[[:space:]]*[[:alpha:]_][[:alnum:]_]*[[:space:]]*;/ ||
/^[[:space:]]*for[[:space:]]*\([^;]*;[^;]*;[[:space:]]*\+\+[[:space:]]*[[:alpha:]_][[:alnum:]_]*[[:space:]]*\)/ {
    printf "%s:%d: use postfix increment (name++)\n", FILENAME, FNR
    failed = 1
}
END { exit failed }
