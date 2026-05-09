#!/bin/zsh

# ==============================================================================
# SCRIPT: fuzzer.sh
# DESCRIPTION: A basic directory fuzzer (Mini-Gobuster) for web reconnaissance.
# CONCEPT: Brute-forcing the structure of a web server using a wordlist.
# ==============================================================================

# 1. Parameters & Dynamic Naming
URL=$1
DICTIONARY=$2

# 'sed' cleans the URL to create a safe filename for the report.
# It removes everything that is NOT a letter or a number.
REPORT="findings_$(echo $URL | sed 's/[^a-zA-Z0-9]//g').txt"

# 2. Validation (Error Handling)
# -z checks if a variable is empty. This prevents the script from running without data.
if [[ -z "$URL" || -z "$DICTIONARY" ]]; then
    echo "Usage: $0 [url] [dictionary.txt]"
    echo "Example: $0 https://google.com wordlist.txt"
    exit 1
fi

# ! -f checks if the dictionary file actually exists in the system.
if [[ ! -f "$DICTIONARY" ]]; then
    echo "[ERROR] The dictionary file $DICTIONARY does not exist."
    exit 1
fi

echo "--- Starting Fuzzing on $URL ---"
# > Redirects output to a NEW file, overwriting any previous content.
echo "--- Report: $REPORT ---" > "$REPORT"

# 3. Reading the file line by line
# 'IFS=' ensures spaces in lines aren't ignored.
# 'read -r' prevents backslashes from being interpreted.
# This loop is the most efficient way to process large wordlists in Bash/Zsh.
while IFS= read -r line; do
    # We construct the target URL for this specific attempt.
    TARGET_URL="$URL/$line"
    
    # 4. The Request (The core of the tool)
    # -s: Silent mode (hides progress bars).
    # -L: Follow redirects (important if a site moves from http to https).
    # -I: Only fetch headers (much faster than downloading the whole page).
    # -A: User-Agent. This disguises the script as a real browser (Chrome) 
    #     to avoid basic bot detection systems.
    # 2>/dev/null: Sends any connection errors to the "black hole" (dev/null).
    STATUS=$(curl -s -L -I -A "Mozilla/5.0" "$TARGET_URL" 2>/dev/null | grep "HTTP/" | awk '{print $2}')

    # 5. Filtering & Reporting
    # [[ -n "$STATUS" ]] checks if we actually got a response.
    # We only care about responses that are NOT 404 (Not Found), as those indicate the resource doesn't exist.
    # the -n option checks if the variable is not empty, ensuring we only process valid responses.
    # We ignore 404 (Not Found) codes to keep the output clean.
    if [[ -n "$STATUS" && "$STATUS" != "404" ]]; then
        RESULT="[+] $STATUS -> $TARGET_URL"
        
        # Display the finding in the terminal.
        echo "$RESULT"
        
        # >> Appends the result to the END of the report file without overwriting.
        echo "$RESULT" >> "$REPORT"
    fi

# < "$DICTIONARY" tells the loop to read from the specified wordlist file.
done < "$DICTIONARY"

echo "--- Finished. Results saved in $REPORT ---"
