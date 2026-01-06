#!/usr/bin/env bash
set -euo pipefail

TARGET_DIR="${1:-.}"

echo "Processing WhatsApp media in: $TARGET_DIR"
echo


# WhatsApp images: IMG-YYYYMMDD-WAxxxx #

exiftool -overwrite_original -quiet \
  '-DateTimeOriginal<${Filename;s/^IMG-(\d{4})(\d{2})(\d{2}).*/$1:$2:$3 12:00:00/}' \
  '-CreateDate<DateTimeOriginal' \
  '-ModifyDate<DateTimeOriginal' \
  "$TARGET_DIR"/**/IMG-*.jpg || true


# WhatsApp screenshots                #
# Screenshot_YYYYMMDD_HHMMSS*.jpg     #

exiftool -overwrite_original -quiet \
  '-DateTimeOriginal<${Filename;s/^Screenshot_(\d{4})(\d{2})(\d{2})_(\d{2})(\d{2})(\d{2}).*/$1:$2:$3 $4:$5:$6/}' \
  '-CreateDate<DateTimeOriginal' \
  '-ModifyDate<DateTimeOriginal' \
  "$TARGET_DIR"/**/Screenshot_*.jpg || true


# WhatsApp videos: VID-YYYYMMDD-WAxxxx #

exiftool -overwrite_original -quiet \
  '-FileModifyDate<${Filename;s/^VID-(\d{4})(\d{2})(\d{2}).*/$1:$2:$3 12:00:00/}' \
  "$TARGET_DIR"/**/VID-*.mp4 || true

echo
echo "Done."
echo "EXIF timestamps and filesystem dates normalized."
