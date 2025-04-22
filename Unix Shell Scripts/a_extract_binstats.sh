#!/bin/bash

# This script will get the numbers of trials in each bin. from the `ELS_BIN` files

# Check if the argument (text file) is provided
if [ "$#" -ne 1 ]; then
  echo "Usage: $0 filename_with_base_names.txt"
  exit 1
fi

# Check if the file with base names exists
if [ ! -f "$1" ]; then
  echo "File $1 not found!"
  exit 1
fi

# Loop through each line in the file
while IFS= read -r base_name; do
  # Skip empty lines
  if [ -z "$base_name" ]; then
    continue
  fi

  # Construct the directory and filename paths
  directory="${base_name}"
  file="${directory}/${base_name}_VSL2_ELS_BIN.txt"

  # Check if the directory exists
  if [ ! -d "$directory" ]; then
    echo "Directory $directory not found!"
    continue
  fi

  # Check if the file exists in the directory
  if [ -f "$file" ]; then
    # Create a new output file in the subject's directory with the desired name format: ${base_name}_binstats.txt
    new_file="${directory}/${base_name}_binstats.txt"

    # Use awk to extract lines starting with "bin" and save to the new file
    awk '/^	bin/ {print}' "$file" > "$new_file"

    # Print a message indicating the process
    echo "Extracted lines from $file into $new_file"
  else
    echo "File $file not found in directory $directory!"
  fi
done < "$1"
