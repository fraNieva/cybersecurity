#!/bin/zsh

# ==============================================================================
# SCRIPT: log_analyzer.sh
# DESCRIPTION: Advanced log auditor with colors and dynamic target selection.
# CONCEPT: Pattern highlighting, parameter defaults, and filtered monitoring.
# ==============================================================================

# 1. Colors (ANSI Escape Codes)
# These allow us to print text in different colors in the terminal.
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color (Reset)

# 2. Dynamic Log Selection
# We use the ${1:-"default"} syntax we discussed. 
# If you run: ./log_analyzer.sh /var/log/wifi.log -> it uses that file.
# If you run: ./log_analyzer.sh -> it defaults to system.log.
LOG_FILE=${1:-"/var/log/system.log"}
REPORT="security_findings.txt"

# 3. Validation: Check if the file exists and we can read it
if [[ ! -f "$LOG_FILE" ]]; then
    echo "${RED}[ERROR] File $LOG_FILE not found.${NC}"
    exit 1
fi

# 4. Search Patterns
KEYWORDS="failed|error|denied|invalid|unauthorized"

echo "${YELLOW}--- STARTING SECURITY LOG ANALYSIS ---${NC}"
echo "Target: $LOG_FILE"
echo "Patterns: ($KEYWORDS)"

# 5. Static Analysis
# We use grep to count occurrences.
HITS=$(grep -Ei "$KEYWORDS" "$LOG_FILE" 2>/dev/null | wc -l)

if [[ "$HITS" -gt 0 ]]; then
    echo "${RED}[!] Found $HITS suspicious events.${NC}"
    echo "Generating report: $REPORT..."
    
    # Create report with header
    echo "--- SECURITY LOG REPORT ($(date)) ---" > "$REPORT"
    echo "Source: $LOG_FILE" >> "$REPORT"
    echo "--------------------------------------" >> "$REPORT"
    
    # Append findings
    grep -Ei "$KEYWORDS" "$LOG_FILE" >> "$REPORT"
    echo "${GREEN}[SUCCESS] Report saved.${NC}"
else
    echo "${GREEN}[OK] No suspicious events found in the logs.${NC}"
fi

# 6. Real-Time Monitoring with Highlighting
echo "\n${YELLOW}--- SWITCHING TO LIVE MONITORING ---${NC}"
echo "Highlighting: ${RED}$KEYWORDS${NC}"
echo "Press [Ctrl+C] to exit."

# TRICK: We pipe 'tail' into 'grep' with '--color=always'.
# We add '|$' to the regex. The '$' matches the end of EVERY line.
# This means: "Show every line, but if you see a keyword, color it RED."
tail -f "$LOG_FILE" | grep --color=always -Ei "$KEYWORDS|$"

# ==============================================================================
# LEARNING TIP:
# The '|' in the regex means 'OR'.
# The '$' trick is a secret among terminal power users. It allows you to 
# keep the context of the whole file while still highlighting what's important.
# ==============================================================================
