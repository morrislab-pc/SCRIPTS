#!/bin/bash

# This script will get the binstats from each individual's `binstat` file and put then
# all into one `bincounts` file


# Clear the terminal
clear

# Check if the subject list file is provided as an argument
if [ $# -eq 0 ]; then
    echo "No subject list file provided. Usage: $0 <subjlist.txt>"
    exit 1
fi

# Get the subject list file from the first argument
SUBJECT_LIST=$1

# Define the current working directory
DIR=$(pwd)

# Read subject list and count the number of subjects
SUBJECTS=($(cat "$SUBJECT_LIST"))
NSUBJ=${#SUBJECTS[@]}

# Output CSV file
OUTPUT_FILE="$DIR/m21_bincounts.csv"

# Write the header to the CSV file
echo "SubjID,bin1,bin2,bin3,bin4,bin5,bin6,bin7,bin8,bin9,bin10,bin11,bin12,bin13,bin14,bin15,bin16,bin17,bin18,bin19,bin20,bin21,bin22,bin23,bin24" > "$OUTPUT_FILE"

# Loop through each subject
for (( i=0; i<$NSUBJ; i++ )); do
    SUBJECT=${SUBJECTS[$i]}
    BIN_FILE="$DIR/$SUBJECT/${SUBJECT}_binstats.txt"

    # Check if the file exists in the subject-specific directory
    if [[ -f "$BIN_FILE" ]]; then
        echo "Processing $BIN_FILE"
    else
        echo "File not found: $BIN_FILE"
        continue
    fi

    # Read bin counts from the file
    bin_counts=($(awk -F, '{gsub(/# /, "", $2); print $2}' "$BIN_FILE"))

    # Write the subject ID and bin counts to the CSV file
    echo -n "$SUBJECT" >> "$OUTPUT_FILE"
    for (( j=0; j<24; j++ )); do
        echo -n ",${bin_counts[$j]}" >> "$OUTPUT_FILE"
    done
    echo "" >> "$OUTPUT_FILE"  # Newline after each subject's row
done
