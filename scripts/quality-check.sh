#!/usr/bin/env bash
# Memeriksa sintaks dan baris pertama setiap file PHP.
# Pemakaian: bash scripts/quality-check.sh
set -u

failed=0
total=0

while IFS= read -r file; do
    total=$((total + 1))

    if ! output=$(php -l "$file" 2>&1); then
        echo "FAIL sintaks      : $file"
        echo "$output"
        failed=$((failed + 1))
        continue
    fi

    # Karakter sebelum <?php ikut terkirim ke browser dan dapat merusak redirect.
    first_line=$(head -n 1 "$file" | tr -d '\r')
    case "$first_line" in
        '<?php'* | '<!DOCTYPE'* | '<!--'* | '<?='*) ;;
        *)
            echo "FAIL baris pertama: $file -> $first_line"
            failed=$((failed + 1))
            ;;
    esac
done < <(find careerpath -name '*.php' | sort)

echo "File diperiksa: $total, gagal: $failed"
if [ "$total" -eq 0 ] || [ "$failed" -gt 0 ]; then
    exit 1
fi
