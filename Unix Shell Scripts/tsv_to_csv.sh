#!/bin/bash

# List of files to process
files=(
    "m21_vsl2_mea_050150_050050_2.txt"
	"m21_vsl2_mea_050150_050050_1.txt"
	"m21_vsl2_mea_075125_050050_1.txt"
	"m21_vsl2_mea_075125_050050_2.txt"
	)
# Loop through each file and process
for file in "${files[@]}"; do
    # Use sed to remove spaces and replace tabs with commas
    sed -e 's/ //g' -e 's/\t/,/g' "$file" > "processed_$file"
    echo "Processed $file -> processed_$file"
done
