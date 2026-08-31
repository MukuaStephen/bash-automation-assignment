#!/bin/bash

# ============================================================
# Name: encode_base64.sh
# Description:
#   This script reads plaintext passwords from an input file,
#   encodes each non-empty password using Base64, and writes
#   the encoded passwords to an output file.
#
# Usage:
#   ./encode_base64.sh
#
#   The script will prompt for:
#   1. Input file containing plaintext passwords
#   2. Output file for Base64-encoded passwords
#
# Requirements:
#   - Bash
#   - base64 command (GNU/Linux or macOS)
#   - Python3 as a fallback if base64 is unavailable
#
# Features:
#   - Skips empty lines
#   - Preserves the order of non-empty passwords
#   - Provides clear error messages
#   - Exits with a non-zero status on fatal errors
# ============================================================


# ------------------------------------------------------------
# Function: encode_base64
# Purpose:
#   Encodes a single password using Base64.
#
#   The standard 'base64' command is used first.
#   If it is unavailable, Python3 is used as a fallback.
# ------------------------------------------------------------
encode_base64() {

    local text="$1"

    # Check whether the base64 command is available.
    if command -v base64 >/dev/null 2>&1; then

        # printf prevents an additional newline from being
        # included in the password before encoding.
        printf '%s' "$text" | base64 | tr -d '\n'

        return 0

    # Use Python3 if the base64 command is unavailable.
    elif command -v python3 >/dev/null 2>&1; then

        printf '%s' "$text" | python3 -c \
        'import sys, base64; print(base64.b64encode(sys.stdin.buffer.read()).decode(), end="")'

        return 0

    else
        echo "Error: Neither base64 nor Python3 is available." >&2
        return 1
    fi
}


# ------------------------------------------------------------
# Ask the user for the input file.
# ------------------------------------------------------------
read -r -p "Enter input file containing plaintext passwords: " input_file


# Check that the user entered an input filename.
if [ -z "$input_file" ]; then
    echo "Error: No input file was provided." >&2
    exit 1
fi


# Check that the input file exists.
if [ ! -f "$input_file" ]; then
    echo "Error: Input file '$input_file' does not exist." >&2
    exit 1
fi


# Check that the input file can be read.
if [ ! -r "$input_file" ]; then
    echo "Error: Input file '$input_file' is not readable." >&2
    exit 1
fi


# ------------------------------------------------------------
# Ask the user for the output file.
# ------------------------------------------------------------
read -r -p "Enter output file for Base64-encoded passwords: " output_file


# Check that the user entered an output filename.
if [ -z "$output_file" ]; then
    echo "Error: No output file was provided." >&2
    exit 1
fi


# Check that the output path is not a directory.
if [ -d "$output_file" ]; then
    echo "Error: '$output_file' is a directory." >&2
    exit 1
fi


# ------------------------------------------------------------
# Create or clear the output file.
# ------------------------------------------------------------
if ! : > "$output_file"; then
    echo "Error: Could not create or write to '$output_file'." >&2
    exit 1
fi


# ------------------------------------------------------------
# Read the input file line by line.
# ------------------------------------------------------------
while IFS= read -r password || [ -n "$password" ]; do

    # Skip empty lines.
    if [ -z "$password" ]; then
        continue
    fi

    # Encode the password using the Base64 function.
    encoded_password=$(encode_base64 "$password")

    # Check whether encoding was successful.
    if [ $? -ne 0 ]; then
        echo "Error: Failed to encode password." >&2
        exit 1
    fi

    # Write the encoded password to the output file.
    printf '%s\n' "$encoded_password" >> "$output_file"

    # Check whether writing was successful.
    if [ $? -ne 0 ]; then
        echo "Error: Failed to write to '$output_file'." >&2
        exit 1
    fi

done < "$input_file"


# ------------------------------------------------------------
# Display a success message.
# ------------------------------------------------------------
echo "Success: Base64 encoding completed."
echo "Input file : $input_file"
echo "Output file: $output_file"

exit 0