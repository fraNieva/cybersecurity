#!/bin/zsh

# ==============================================================================
# SCRIPT: network_scanner.sh
# DESCRIPTION: Professional Host Discovery tool with Auto-Detection.
# CONCEPT: Network math, subshells, and temporary file communication.
# ==============================================================================

# 1. Colors for a professional CLI look
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

# 2. Dynamic Network Detection
# This complex command chain does the following:
# - 'ifconfig': Gets all network interface info.
# - 'grep "inet "': Filters for IPv4 lines.
# - 'grep -v 127.0.0.1': Ignores your own computer's local loopback.
# - 'awk': Picks the IP address column.
# - 'cut': Takes only the first 3 parts (e.g., 192.168.1).
DETECTED_NET=$(ifconfig | grep "inet " | grep -v 127.0.0.1 | awk '{print $2}' | head -n 1 | cut -d '.' -f 1-3)

# Logic: Use Argument $1 IF provided. IF NOT, use Detected Network. IF THAT fails, use 192.168.1.
NETWORK=${1:-${DETECTED_NET:-"192.168.1"}}

# 3. The Counter Challenge
# In Bash/Zsh, when you run a command in the background with '&', it runs in a 
# "Subshell". Subshells cannot change variables in the main script.
# To count found hosts, we use a temporary file as a shared "scoreboard".
TEMP_FILE=$(mktemp)

echo "${YELLOW}--- STARTING NETWORK SCAN ---${NC}"
echo "Scanning Network: ${GREEN}$NETWORK.0/24${NC}"
echo "Detection Method: $([[ -n "$1" ]] && echo "Manual" || echo "Auto-Detected")"
echo "Please wait... (Approx. 2 seconds)"

# 4. Parallel Scanning Loop
for i in {1..254}; do
    (
        # We try to ping the host once
        if ping -c 1 -t 1 "$NETWORK.$i" > /dev/null 2>&1; then
            echo "${GREEN}[+] Host Found: $NETWORK.$i${NC}"
            # Because we are in a subshell, we write to the file to "count"
            echo "$NETWORK.$i" >> "$TEMP_FILE"
        fi
    ) &
done

# We must wait for all 254 background processes to finish!
wait

# 5. Final Results
# We count how many lines (IPs) are in our temporary file.
TOTAL_FOUND=$(wc -l < "$TEMP_FILE")

echo "---------------------------------------"
if [[ "$TOTAL_FOUND" -gt 0 ]]; then
    echo "${GREEN}[SUCCESS] Scan complete! Found $TOTAL_FOUND active hosts.${NC}"
else
    echo "${RED}[!] Scan complete. No hosts found. Check your range.${NC}"
fi

# 6. Cleanup
# It is a good practice to delete temporary files when done.
rm "$TEMP_FILE"

# ==============================================================================
# LEARNING TIP:
# Using 'mktemp' is safer than 'echo > temp.txt' because it creates a unique 
# name that won't conflict with other scripts running at the same time.
# ==============================================================================
