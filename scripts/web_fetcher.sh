#!/bin/zsh

# ==============================================================================
# SCRIPT: web_fetcher.sh
# DESCRIPTION: A simple tool to download the HTML source code of a website.
# CONCEPT: Using HTTP GET requests for automation, analysis, and OSINT.
# ==============================================================================

# 1. Input & Validation
# We capture the URL from the first positional parameter ($1).
URL=$1

# This line says: "Assign to OUTPUT the value of $2, 
# but if $2 is empty or not set, use 'web_content.html' instead."
#:-: This is the magic operator. It means: "If the variable on the left is null or unset, use what follows on the right."
OUTPUT=${2:-"web_content.html"}

# Validation: If the variable is empty (-z), we show the usage and exit.
if [[ -z "$URL" ]]; then
    echo "Usage: $0 [url]"
    echo "Example: $0 https://www.google.com"
    exit 1
fi

echo "Downloading information from: $URL..."

# 2. Making the Request (The "GET")
# curl (Client URL) is the standard tool for interacting with servers.
# -s (silent): Hides the progress bar and statistics.
# -L (location): Follows redirects. Vital if a site moves from http to https.
# -o (output): Saves the result into a specific file instead of printing to screen.
curl -s -L "$URL" -o "$OUTPUT"

# 3. Validation with the Exit Status ($?)
# In Unix, every command returns a number when it finishes:
# 0 = Success | Any other number = Error.
# The variable $? always holds the result of the VERY LAST command executed.
if [[ $? -eq 0 ]]; then
    echo "[SUCCESS] Content saved to $OUTPUT"
    
    # 4. Previewing Results
    # We use 'head -n 10' to show only the first 10 lines of the file.
    # This is a good habit to avoid flooding the terminal with thousands of lines of HTML.
    echo "First 10 lines of the source code:"
    echo "------------------------------------"
    head -n 10 "$OUTPUT"
else
    echo "[ERROR] Could not fetch data from the web. Check the URL or your connection."
fi

# ==============================================================================
# HACKER TIP:
# You can use this script to start "Web Scraping" or "OSINT" (Open Source Intelligence).
# For example, you could pipe the result to 'grep' to find hidden comments, 
# email addresses, or specific software versions used by the server.
# ==============================================================================
