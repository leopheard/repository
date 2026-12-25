#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
REPO_DIR="$SCRIPT_DIR/repo"

# Add any future add-on folders here
ADDON_DIRS=(
    "/home/leopheard/Documents/Coding/kodi/repository/repository.leopheard"
    "/home/leopheard/Documents/Coding/kodi/plugin.video.okru"
)

mkdir -p "$REPO_DIR"

# Start combined addons.xml
{
    echo '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
    echo '<addons>'
} > "$REPO_DIR/addons.xml"

for SRC_DIR in "${ADDON_DIRS[@]}"; do
    if [ ! -f "$SRC_DIR/addon.xml" ]; then
        echo "Skipping $SRC_DIR (no addon.xml found)"
        continue
    fi

    # Extract id and version from addon.xml
    read -r ADDON_ID VERSION < <(python3 -c "
import xml.etree.ElementTree as ET
root = ET.parse('$SRC_DIR/addon.xml').getroot()
print(root.attrib['id'], root.attrib['version'])
")

    echo "Packaging $ADDON_ID v$VERSION..."
    mkdir -p "$REPO_DIR/$ADDON_ID"

    # Build clean zip with <addon_id>/ at the root (excludes git, pycache, local scripts)
    STAGE_DIR=$(mktemp -d)
    rsync -a \
        --exclude='.git' \
        --exclude='__pycache__' \
        --exclude='*.pyc' \
        --exclude='*.sh' \
        "$SRC_DIR/" "$STAGE_DIR/$ADDON_ID/"
    (cd "$STAGE_DIR" && zip -qr "$REPO_DIR/$ADDON_ID/$ADDON_ID-$VERSION.zip" "$ADDON_ID")
    rm -rf "$STAGE_DIR"

    # Append addon.xml (minus its XML declaration line) to combined addons.xml
    sed -e 's/\r$//' -e '/^[[:space:]]*<?xml/d' "$SRC_DIR/addon.xml" >> "$REPO_DIR/addons.xml"
    echo "" >> "$REPO_DIR/addons.xml"
done

echo '</addons>' >> "$REPO_DIR/addons.xml"

# Generate MD5 checksum
md5sum "$REPO_DIR/addons.xml" | awk '{print $1}' > "$REPO_DIR/addons.xml.md5"

echo "Done! Updated:"
echo "  $REPO_DIR/addons.xml"
echo "  $REPO_DIR/addons.xml.md5"
