#!/bin/bash
set -e

echo "Packaging hermes-portable for distribution..."

SOURCE="$(cd "$(dirname "$0")/.." && pwd)/hermes-portable"
OUTPUT="$(cd "$(dirname "$0")/.." && pwd)/hermes-portable.zip"

if [ ! -d "$SOURCE" ]; then
    echo "ERROR: $SOURCE not found. Run build.sh first."
    exit 1
fi

# Clean old package
rm -f "$OUTPUT"

# Create ZIP excluding unnecessary files
echo "Creating hermes-portable.zip..."
cd "$SOURCE"
zip -r "$OUTPUT" . \
    -x "*.pyc" \
    -x "*/__pycache__/*" \
    -x "*/.git/*" \
    -x "*/.env" \
    -x "*.log" \
    -x "*/.pytest_cache/*" \
    -x "*/.mypy_cache/*"

echo ""
echo "=========================================="
echo "   Package Created!"
echo "=========================================="
echo "Output: $OUTPUT"
echo "Size: $(du -h "$OUTPUT" | cut -f1)"
echo ""
