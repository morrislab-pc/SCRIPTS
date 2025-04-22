#!/bin/bash

# Check if two files are identical
if diff "$1" "$2" > /dev/null; then
  echo "The files are identical."
else
  echo "The files are different. Listing differences:"
  diff "$1" "$2"
fi
