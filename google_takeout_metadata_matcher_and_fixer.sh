#!/usr/bin/env bash

set -euo pipefail
shopt -s globstar nullglob

EXTENSIONS="jpg jpeg png mp4 3gp mov mod mpg"

process_folder() {
    local folder="$1"

    find "$folder" -type f | while read -r f; do
        [[ "$f" == *.* ]] && continue

        type=$(file -b --mime-type "$f")

        case "$type" in
            image/jpeg) ext="jpg" ;;
            image/png)  ext="png" ;;
            video/mp4)  ext="mp4" ;;
            video/quicktime) ext="mov" ;;
            video/mpeg) ext="mpg" ;;
            video/3gpp) ext="3gp" ;;
            *)
                echo " Unsupported format (skipped): $f"
                continue ;;
        esac

        newname="${f}.${ext}"
        echo "🔹 Adding extension: $f → $newname"
        mv -- "$f" "$newname"
    done

    find "$folder" -type f -name "*.json" | while read -r json; do
        base="$json"
        base="${base%.json}"
        base="${base%.supplemental-metadata}"
        base="$(echo "$base" | sed -E 's/\.supplemental-metadata\([0-9]+\)$//')"

        matched=""
        for ext in $EXTENSIONS; do
            candidate="${base}.${ext}"
            if [ -f "$candidate" ]; then
                matched="$candidate"
                break
            fi
        done

        if [ -z "$matched" ]; then
            echo " No match for: $json"
            continue
        fi

        echo " Applying metadata: $json → $matched"
        exiftool -overwrite_original -json="$json" "$matched" >/dev/null
    done
}

ROOT="${1:-.}"
process_folder "$ROOT"

echo " Metadata and extensions processing complete."
