#!/bin/bash

# Script to:
# 1. Rename parent directories from S[0-9][0-9][0-9] to S[0-9][0-9][0-9][0-9]
# 2. Rename directories from M18_S[0-9][0-9][0-9] to M18_S[0-9][0-9][0-9][0-9]
# 3. Rename files matching M18_S[0-9][0-9][0-9].* and update .vhdr/.vmrk contents

# Cross-platform sed in-place editing
sedi() {
  if [[ "$OSTYPE" == "darwin"* ]]; then
    sed -i '' "$@"
  else
    sed -i "$@"
  fi
}

# === 1. PARENT DIRECTORY RENAMING (S210 → S0210) ===
# Rename parent directories matching S[0-9][0-9][0-9], processing deepest paths first
find . -depth -type d -name "S[0-9][0-9][0-9]" | while IFS= read -r dir; do
  parent=$(dirname "$dir")
  base=$(basename "$dir")

  # Validate pattern and extract three-digit number
  if [[ "$base" =~ ^S([0-9]{3})$ ]]; then
    number="${BASH_REMATCH[1]}"
    padded=$(printf "%04d" "$number")
    new_dir="${parent}/S${padded}"

    # Check if target directory already exists
    if [[ -e "$new_dir" ]]; then
      echo "Warning: Target directory already exists: $new_dir, skipping"
      continue
    fi

    # Debug: Check for .vmrk files or M18_S* subdirectories/files
    if find "$dir" -type f -name "*.vmrk" | grep -q .; then
      echo "Debug: Found .vmrk files in $dir"
    elif find "$dir" -type d -name "M18_S[0-9][0-9][0-9]" | grep -q .; then
      echo "Debug: Found M18_S* subdirectories in $dir"
    elif find "$dir" -type f -name "M18_S[0-9][0-9][0-9]*" | grep -q .; then
      echo "Debug: Found M18_S* files in $dir"
    else
      echo "Debug: No .vmrk files or M18_S* subdirectories/files found in $dir, but proceeding with rename"
    fi

    echo "Renaming parent directory: $dir → $new_dir"
    mv -n "$dir" "$new_dir" || echo "Error: Failed to rename $dir"

    # List nested files that were affected
    echo "   Nested files in $new_dir:"
    find "$new_dir" -type f -exec echo "      Renamed nested file: {}" \;
  else
    echo "Warning: Directory $dir does not match expected pattern, skipping"
  fi
done

# === 2. M18_S DIRECTORY RENAMING ===
# Rename directories matching M18_S[0-9][0-9][0-9], processing deepest paths first
find . -depth -type d -name "M18_S[0-9][0-9][0-9]" | while IFS= read -r dir; do
  parent=$(dirname "$dir")
  base=$(basename "$dir")

  # Validate pattern and extract three-digit number
  if [[ "$base" =~ ^M18_S([0-9]{3})$ ]]; then
    number="${BASH_REMATCH[1]}"
    padded=$(printf "%04d" "$number")
    new_dir="${parent}/M18_S${padded}"

    # Check if target directory already exists
    if [[ -e "$new_dir" ]]; then
      echo "Warning: Target directory already exists: $new_dir, skipping"
      continue
    fi

    echo "Renaming directory: $dir → $new_dir"
    mv -n "$dir" "$new_dir" || echo "Error: Failed to rename $dir"

    # List nested files that were affected
    echo "   Nested files in $new_dir:"
    find "$new_dir" -type f -exec echo "      Renamed nested file: {}" \;
  else
    echo "Warning: Directory $dir does not match expected pattern, skipping"
  fi
done

# === 3. FILE RENAMING AND CONTENT UPDATES ===
# Rename files matching M18_S[0-9][0-9][0-9].* and update contents of .vhdr/.vmrk files
find . -type f -name "M18_S[0-9][0-9][0-9]*" | while IFS= read -r file; do
  dir=$(dirname "$file")
  base=$(basename "$file")

  # Validate pattern and extract three-digit number
  if [[ "$base" =~ ^M18_S([0-9]{3})\. ]]; then
    number="${BASH_REMATCH[1]}"
    padded=$(printf "%04d" "$number")
    new_base=$(echo "$base" | sed "s/M18_S$number/M18_S$padded/")
    new_path="${dir}/${new_base}"

    # Check if target file already exists
    if [[ -e "$new_path" ]]; then
      echo "Warning: Target file already exists: $new_path, skipping"
      continue
    fi

    echo "Renaming file: $file → $new_path"
    mv -n "$file" "$new_path" || echo "Error: Failed to rename $file"

    # Update .vhdr and .vmrk file contents
    if [[ "$new_path" == *.vhdr ]]; then
      echo "Updating .vhdr content: DataFile=M18_S${number}.eeg → DataFile=M18_S${padded}.eeg"
      sedi "s/DataFile=M18_S${number}.eeg/DataFile=M18_S${padded}.eeg/" "$new_path" || echo "Error: Failed to update $new_path"
      echo "Updating .vhdr content: MarkerFile=M18_S${number}.vmrk → MarkerFile=M18_S${padded}.vmrk"
      sedi "s/MarkerFile=M18_S${number}.vmrk/MarkerFile=M18_S${padded}.vmrk/" "$new_path" || echo "Error: Failed to update $new_path"
    elif [[ "$new_path" == *.vmrk ]]; then
      echo "Updating .vmrk content: DataFile=M18_S${number}.eeg → DataFile=M18_S${padded}.eeg"
      sedi "s/DataFile=M18_S${number}.eeg/DataFile=M18_S${padded}.eeg/" "$new_path" || echo "Error: Failed to update $new_path"
    fi
  else
    echo "Warning: File $base does not match expected pattern, skipping"
  fi
done