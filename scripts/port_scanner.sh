#!/bin/zsh

# ==============================================================================
# SCRIPT: port_scanner.sh
# DESCRIPTION: High-speed port scanner with Resource Management (Batching).
# CONCEPT: Preventing "Job Table Full" errors by throttling background tasks.
# ==============================================================================

# 1. Target Configuration
IP=$1

# Validation: Ensure an IP was provided.
if [[ -z "$IP" ]]; then
    echo "Usage: $0 [ip_address]"
    echo "Example: $0 127.0.0.1"
    exit 1
fi

# 2. Batch Configuration
# We use BATCH_SIZE to avoid launching too many background processes at once.
# If we try to launch 1024 processes simultaneously, macOS will return 
# a "job table full" error. Throttling ensures system stability.
BATCH_SIZE=100
COUNT=0

echo "--- Starting THROTTLED FAST Scan on $IP ---"
echo "Scanning ports 1 to 1024 in batches of $BATCH_SIZE..."

# 3. The Loop with Batching
for port in {1..1024}; do
    # Launch scan in background
    (
        if nc -z -w 1 "$IP" "$port" > /dev/null 2>&1; then
            echo "[+] Port $port: OPEN"
        fi
    ) &

    # --- BATCH CONTROLLER ---
    ((COUNT++))
    # If the number of running jobs reaches our limit...
    if [[ $COUNT -ge $BATCH_SIZE ]]; then
        # 'wait' pauses the main script until the CURRENT background jobs finish.
        wait
        # Reset the counter for the next batch.
        COUNT=0
    fi
done

# 4. Final Synchronization
# We wait for the last batch (the remainder ports) to finish.
wait

echo "--- Scan Finished ---"

# ==============================================================================
# LEARNING TIP: "Job Table Full"
# Every shell has a limit on how many background jobs (tasks with '&') it 
# can track. By using a 'Batch Controller', you are performing Resource 
# Management. This makes your tool reliable across different computers with 
# different performance limits.
# ==============================================================================
