#!/bin/bash

# --- CONFIGURATION ---
OVERWRITE=true # Set to 'true' to always overwrite existing WAVs
SR="44100"
BITS="16"
CH="1"
ENC="signed-integer"

echo "---------------------------------------"
echo "  Radio Music RAW -> WAV Converter"
echo "  Overwrite: $OVERWRITE"
echo "---------------------------------------"

# 1. Gather files (ignoring hidden Mac system files/folders)
export RAW_FILES=$(find . -type f -name "*.raw" -not -path '*/.*' -not -name '.*')

if [ -z "$RAW_FILES" ]; then
    echo "No valid .raw files found."
    exit 0
fi

# 2. Conversion Logic
count=0
skipped=0

while read -r file; do
    if [ -n "$file" ]; then
        output="${file%.raw}.wav"
        
        # Check if file exists and if we should skip it
        if [ "$OVERWRITE" = false ] && [ -f "$output" ]; then
            ((skipped++))
            continue
        fi

        # Convert using Sox
        # -L = Little Endian
        sox -t raw -r "$SR" -e "$ENC" -b "$BITS" -c "$CH" -L "$file" "$output" 2>/dev/null
        
        if [ $? -eq 0 ]; then
            ((count++))
            echo "[$count] Converted: $file"
        else
            echo "[!] Error converting: $file"
        fi
    fi
done <<< "$RAW_FILES"

echo "---------------------------------------"
echo "Success: $count new files processed."
if [ "$skipped" -gt 0 ]; then
    echo "Skipped: $skipped files already existed."
fi
