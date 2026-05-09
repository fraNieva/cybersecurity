#!/bin/zsh

# 1. Variables
# We store the extension we want to search for and the name of the output file.
EXTENSION=$1
OUTPUT=$2

# Validation
if [[ -z "$EXTENSION" || -z "$OUTPUT" ]]; then
    echo "Usage: $0 [extension] [output_file.txt]"
    exit 1
fi

echo "Searching for $EXTENSION files in the current directory..."

# 2. Search and Redirection
# ls lists files. The * is a wildcard (meaning "anything").
# The > operator redirects the output to the file defined in $OUTPUT.
ls *"$EXTENSION" > "$OUTPUT"

# 3. Confirmation
echo "Process finished. Results saved in $OUTPUT"
echo "--- Content of $OUTPUT ---"
cat "$OUTPUT"
