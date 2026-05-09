#!/bin/zsh

# ==============================================================================
# SCRIPT: file_watcher.sh
# DESCRIPTION: Dynamic File/Directory Integrity Monitor with Logging.
# CONCEPT: Using parameters, functions, and audit logging (>>).
# ==============================================================================

# 1. Dynamic Parameter Handling
# We take the first argument ($1) as our target.
TARGET=$1
# We define a log file to store the history of changes (the "Audit Trail").
LOG_FILE="watcher_audit.log"

# Validation: Check if the user provided a target.
if [[ -z "$TARGET" ]]; then
    echo "Usage: $0 [path_to_file_or_directory]"
    echo "Example: $0 ./my_secret_folder"
    exit 1
fi

# 2. Function to Generate Fingerprint
# Functions allow us to reuse logic. This block determines how to hash the target.
get_fingerprint() {
    if [[ -f "$TARGET" ]]; then
        # If it's a file, hash its content directly.
        shasum -a 256 "$TARGET" | awk '{print $1}'
    elif [[ -d "$TARGET" ]]; then
        # If it's a directory, hash its structure (files, sizes, dates).
        # ls -lR performs a recursive listing; if anything changes inside, the hash changes.
        ls -lR "$TARGET" | shasum -a 256 | awk '{print $1}'
    else
        echo "[ERROR] Target '$TARGET' not found or is not a valid file/directory."
        exit 1
    fi
}

# 3. Setting the Baseline
# We record the initial state so we have something to compare against.
echo "--- MONITORING START: $TARGET ---"
echo "Log file: $LOG_FILE"
LAST_HASH=$(get_fingerprint)

# 4. Monitoring Loop
# This loop runs forever (while true) until you press Ctrl+C.
while true; do
    # Get the current state
    CURRENT_HASH=$(get_fingerprint)
    
    # Compare current state with the last known good state
    if [[ "$CURRENT_HASH" != "$LAST_HASH" ]]; then
        # Prepare the alert message with a timestamp
        MESSAGE="$(date): [ALERT] Change detected in: $TARGET"
        
        # ACTION 1: Show the alert in the terminal
        echo "$MESSAGE"
        
        # ACTION 2: Write the alert to our audit log (>> appends to the file)
        echo "$MESSAGE" >> "$LOG_FILE"
        
        # ACTION 3: macOS System Notification
        osascript -e 'display notification "Integrity Breach detected!" with title "Watcher Alert"'
        
        # Update the baseline to the new state
        LAST_HASH=$CURRENT_HASH
    fi
    
    # Wait 5 seconds to avoid high CPU usage (Throttling)
    sleep 5
done
