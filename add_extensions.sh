#!/usr/bin/env bash

set -euo pipefail

for f in *; do
    [[ -f "$f" ]] || continue

    if [[ "$f" == *.* ]]; then
        continue
    fi

    mime=$(file --mime-type -b -- "$f")

    case "$mime" in
        # Images
        image/jpeg)      ext="jpg" ;;
        image/png)       ext="png" ;;
        image/webp)      ext="webp" ;;
        image/heic)      ext="heic" ;;
        image/heif)      ext="heic" ;;
        image/gif)       ext="gif" ;;
        image/bmp)       ext="bmp" ;;
        image/tiff)      ext="tif" ;;
        image/x-adobe-dng) ext="dng" ;;
        image/x-canon-cr2) ext="cr2" ;;
        image/x-nikon-nef) ext="nef" ;;
        image/x-sony-arw)  ext="arw" ;;

        # Videos
        video/mp4)        ext="mp4" ;;
        video/quicktime)  ext="mov" ;;
        video/x-matroska) ext="mkv" ;;
        video/webm)       ext="webm" ;;
        video/avi)        ext="avi" ;;
        video/x-msvideo)  ext="avi" ;;
        video/3gpp)       ext="3gp" ;;
        video/3gpp2)      ext="3g2" ;;

        # Audio
        audio/mpeg)       ext="mp3" ;;
        audio/mp4)        ext="m4a" ;;
        audio/ogg)        ext="ogg" ;;
        audio/x-wav)      ext="wav" ;;
        audio/flac)       ext="flac" ;;

        *) continue ;;
    esac

    new="${f}.${ext}"

    if [[ -e "$new" ]]; then
        echo "Skipping (exists): $new"
        continue
    fi

    mv -- "$f" "$new"
    echo "Renamed: $f → $new"
done
