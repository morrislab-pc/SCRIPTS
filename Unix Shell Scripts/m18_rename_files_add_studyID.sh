#!/bin/bash

# Renames files with no study ID to add one like "M18"

# Find all files in subdirectories matching the pattern and rename them
find . -type f \( -name "S*.eeg" -o -name "S*.vhdr" -o -name "S*.vmrk" \) | while read -r file; do
  # Extract the subject number from the file name (e.g., 101 from S101.eeg)
  subject_number=$(echo "$file" | sed -E 's/.*(S[0-9]{3}).*/\1/')

  # Get the directory where the file is located
  dir=$(dirname "$file")

  # Create the new filename with the desired pattern (e.g., M18_S101.eeg)
  new_file="${dir}/M18_${subject_number}.${file##*.}"

  # Rename the file
  mv "$file" "$new_file"

  # Print the rename action
  echo "Renamed $file to $new_file"

  # If the file is a .vhdr or .vmrk file, modify its content
  if [[ "$new_file" == *.vhdr ]]; then
    # Update lines 6 and 7 in the .vhdr file to the new file names
    sed -i "" -e "6s|DataFile=.*|DataFile=M18_${subject_number}.eeg|" \
               -e "7s|MarkerFile=.*|MarkerFile=M18_${subject_number}.vmrk|" "$new_file"
    echo "Updated $new_file contents for DataFile and MarkerFile."
  elif [[ "$new_file" == *.vmrk ]]; then
    # Update line 5 in the .vmrk file to the new file name
    sed -i "" "5s|DataFile=.*|DataFile=M18_${subject_number}.eeg|" "$new_file"
    echo "Updated $new_file contents for DataFile."
  fi
done
