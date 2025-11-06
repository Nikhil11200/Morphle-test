#!/bin/bash

# Script to generate 3-digit integers (100-999) to a text file
# Target size: approximately 10MB

OUTPUT_FILE="numbers.txt"
TARGET_SIZE=$((10 * 1024 * 1024))  # 10MB in bytes

# Remove existing file if it exists
rm -f "$OUTPUT_FILE"

echo "Generating 3-digit integers to $OUTPUT_FILE..."
echo "Target size: 10MB"

# Function to get file size (works on Linux, macOS, and Git Bash)
get_file_size() {
    if [ -f "$1" ]; then
        # Try different methods to get file size
        if command -v stat >/dev/null 2>&1; then
            # macOS
            if stat -f%z "$1" >/dev/null 2>&1; then
                stat -f%z "$1"
                return
            fi
            # Linux
            if stat -c%s "$1" >/dev/null 2>&1; then
                stat -c%s "$1"
                return
            fi
        fi
        # Fallback: use wc -c
        wc -c < "$1" | tr -d ' '
    else
        echo "0"
    fi
}

# Generate random 3-digit integers until file reaches target size
CURRENT_SIZE=0
COUNTER=0
while [ $CURRENT_SIZE -lt $TARGET_SIZE ]; do
    # Generate a random 3-digit number (100-999)
    number=$((RANDOM % 900 + 100))
    echo "$number" >> "$OUTPUT_FILE"
    
    # Update current size (check every 1000 lines for efficiency)
    COUNTER=$((COUNTER + 1))
    if [ $((COUNTER % 1000)) -eq 0 ] || [ $CURRENT_SIZE -eq 0 ]; then
        CURRENT_SIZE=$(get_file_size "$OUTPUT_FILE")
    fi
done

# Get final file size
SIZE=$(get_file_size "$OUTPUT_FILE")
SIZE_MB=$(awk "BEGIN {printf \"%.2f\", $SIZE / 1024 / 1024}")

echo "Done! File generated: $OUTPUT_FILE"
echo "File size: $SIZE bytes ($SIZE_MB MB)"
echo "Number of lines: $(wc -l < "$OUTPUT_FILE" | tr -d ' ')"

