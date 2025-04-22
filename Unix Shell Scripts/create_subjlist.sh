#!/bin/bash


# this script creates a file called "subjlist.txt" containing a list of subject IDs 
# from S201 to S245, each on a new line.

printf "S%s\n" {201..245} > subjlist.txt