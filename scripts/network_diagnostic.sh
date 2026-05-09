#!/bin/zsh

# ==============================================================================
# SCRIPT: network_diagnostic.sh
# DESCRIPTION: A basic connectivity check using ICMP Echo Requests (ping).
# CONCEPT: Positional parameters ($1), exit codes, and output redirection.
# ==============================================================================

# 1. Colors for better visibility (ANSI Codes)
GREEN='\033[0;32m'
RED='\033[0;31m'
NC='\033[0m' # No Color (Reset)

# 2. Positional Parameters
# $1 captures the first argument passed to the script.
# Example: ./network_diagnostic.sh google.com -> TARGET becomes "google.com".
TARGET=$1

# 3. Validation (Error Handling)
# [[ -z "$TARGET" ]] checks if the variable is "Zero length" (empty).
# This is fundamental to prevent the script from trying to ping "nothing".
if [[ -z "$TARGET" ]]; then
    echo "Usage: $0 [url_or_ip]"
    echo "Example: $0 google.com"
    # exit 1 tells the system that the script finished with an error.
    exit 1
fi

echo "--- Verifying connection with $TARGET ---"

# 4. Execution and Logic (The "Ping")
# ping -c 2: Sends only 2 packets (quick check).
# > /dev/null: The "Black Hole". This operator redirects the verbose output 
#   of the ping command away from your screen, keeping the terminal clean.
# 2>&1: Also redirects error messages to the same place.
# The 'if' statement checks the EXIT STATUS of the 'ping' command:
#   - If ping succeeds (server replies): Exit Status is 0 (TRUE).
#   - If ping fails (no reply): Exit Status is 1 or more (FALSE).
if ping -c 2 "$TARGET" > /dev/null 2>&1; then
    echo "${GREEN}[OK] The target $TARGET is reachable.${NC}"
else
    echo "${RED}[ERROR] Could not contact $TARGET.${NC}"
fi

# ==============================================================================
# LEARNING TIP:
# Redirection (>) is one of the most powerful concepts in Unix.
# - 'command > file' : Saves output to a file.
# - 'command > /dev/null' : Discards output.
# - '2>&1' : Redirects Errors (2) to the same place as Standard Output (1).
# This is how you create "silent" scripts that only show what you want.
# ==============================================================================
