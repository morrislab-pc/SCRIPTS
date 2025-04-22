#!/bin/bash

# This Bash script automates the process of running an R script (dprime.R) that processes a CSV file (m21_bincounts_1b.csv) and generates an output file (m21_bincounts_1b_dprime.csv).

# Check if R is installed
if ! command -v Rscript &> /dev/null
then
    echo "Rscript could not be found, please install R."
    exit
fi

# Set input file and output directory (adjust paths as needed)
input_file="m21_bincounts_1b.csv"
output_file="m21_bincounts_1b_dprime.csv"

# Check if input file exists
if [ ! -f "$input_file" ]; then
    echo "Input file $input_file not found!"
    exit 1
fi

# Run the R script
Rscript dprime.R

# Check if the output file was generated
if [ -f "$output_file" ]; then
    echo "Output file $output_file generated successfully."
else
    echo "Output file was not generated. Please check for errors."
fi
