#!/bin/sh
# Generate gallery thumbnails for every image in images/fulls.
#
# Uses macOS's built-in `sips`, so nothing needs to be installed.
# Thumbnails are written to images/thumbs with the same filename as the
# full-size image (the gallery in index.html relies on that). Full-size
# images are never modified.
#
# Usage:
#   ./make-thumbs.sh          # only create thumbnails that are missing
#   ./make-thumbs.sh --force  # regenerate every thumbnail

set -e

cd "$(dirname "$0")"

FULLS=images/fulls
THUMBS=images/thumbs
WIDTH=512     # thumbnail width in pixels
QUALITY=80    # JPEG quality, 0-100

FORCE=0
[ "$1" = "--force" ] && FORCE=1

mkdir -p "$THUMBS"

made=0
skipped=0
for full in "$FULLS"/*; do
    [ -f "$full" ] || continue
    name=$(basename "$full")
    thumb="$THUMBS/$name"

    if [ "$FORCE" -eq 0 ] && [ -f "$thumb" ]; then
        skipped=$((skipped + 1))
        continue
    fi

    if sips --resampleWidth "$WIDTH" -s formatOptions "$QUALITY" "$full" --out "$thumb" >/dev/null 2>&1; then
        echo "made $thumb"
        made=$((made + 1))
    else
        echo "FAILED: $full" >&2
    fi
done

# Remove thumbnails whose full-size image no longer exists.
for thumb in "$THUMBS"/*; do
    [ -f "$thumb" ] || continue
    if [ ! -f "$FULLS/$(basename "$thumb")" ]; then
        rm "$thumb"
        echo "removed orphan $thumb"
    fi
done

echo "Done: $made made, $skipped already existed."
