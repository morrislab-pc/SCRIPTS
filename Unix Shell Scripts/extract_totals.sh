#!/bin/bash

# This script will extract the artefact stats from the "S###_ARJ_SUM.txt" file.
# It will print the SubjID followed by number accepted, percentage accepted, number rejected,
# percentage rejected.

# Define the input folder and output file
input_folder="ARJ_SUM"
output_file="extracted_totals.txt"

# Clear the output file if it exists
> "$output_file"

# Loop through all files matching the pattern in the folder
for file in "$input_folder"/*.txt; do
    # Extract the subject ID from the filename (first 4 characters)
    subject_id=$(basename "$file" | cut -c1-4)

    # Find the line containing "Total" (ignoring blank lines)
    total_line=$(grep "Total" "$file" | tail -n 1)

    # Extract the first 4 numbers after "Total"
    numbers=$(echo "$total_line" | awk '/Total/ {print $2, $3, $4, $5}')

    # Write the subject ID and numbers to the output file if numbers are found
    if [ -n "$numbers" ]; then
        echo "$subject_id $numbers" >> "$output_file"
    else
        echo "No 'Total' line found in $file. Skipping..." >&2
    fi
done

echo "Extraction completed. Results saved to $output_file."
