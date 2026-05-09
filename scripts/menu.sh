#!/bin/zsh

# ==============================================================================
# SCRIPT: menu.sh
# DESCRIPTION: The central hub for your Security and Automation toolkit.
# CONCEPT: User Interface (UI) design in terminal, Case statements, and loops.
# ==============================================================================

# 1. Visual Configuration (ANSI Colors)
# Using colors makes the menu much more intuitive and professional.
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color (Reset)

# 2. Function: show_menu
# We put the text of the menu in a function so we can easily "refresh" it.
show_menu() {
    clear # Cleans the screen every time the menu is shown
    echo "${BLUE}=================================================="
    echo "         CYBERSECURITY LEARNING TOOLKIT V2.0      "
    echo "==================================================${NC}"
    
    echo "${YELLOW}[ RECONNAISSANCE & SCANNING ]${NC}"
    echo " 1) Network Diagnostic (Ping Target)"
    echo " 2) Network Scanner (Ping Sweep /24)"
    echo " 3) Port Scanner (High-Speed Batching)"
    
    echo "\n${YELLOW}[ WEB SECURITY ]${NC}"
    echo " 4) Web Content Fetcher (Curl GET)"
    echo " 5) Directory Fuzzer (Recon / SecLists)"
    
    echo "\n${YELLOW}[ MONITORING & LOGS ]${NC}"
    echo " 6) File/Directory Watcher (Integrity)"
    echo " 7) System Log Analyzer (Security Audit)"
    
    echo "\n${YELLOW}[ SYSTEM & AUTOMATION ]${NC}"
    echo " 8) File Finder (Search by Extension)"
    echo " 9) Organize Downloads Folder"
    echo "10) Create System Backup (.tar.gz)"
    
    echo "\n${RED} 0) Exit Toolkit${NC}"
    echo "${BLUE}--------------------------------------------------${NC}"
    echo -n "Select an option [0-10]: "
}

# 3. Main Operational Loop
# We use 'while true' so the menu keeps reappearing after a tool finishes.
# The only way to stop this loop is by selecting option 0 (exit 0).
while true; do
    show_menu
    # 'read' pauses the script and waits for your input.
    read option

    # 4. The 'case' Statement
    # This is like a professional "switch" that routes your choice to the right script.
    case $option in
        1)
            echo -n "Enter URL or IP: "
            read target
            ./network_diagnostic.sh "$target"
            echo "\nPress Enter to return..."; read
            ;;
        2)
            echo -n "Enter Network Prefix (e.g. 192.168.1) or leave empty for Auto: "
            read net
            ./network_scanner.sh "$net"
            echo "\nPress Enter to return..."; read
            ;;
        3)
            echo -n "Enter Target IP: "
            read ip
            ./port_scanner.sh "$ip"
            echo "\nPress Enter to return..."; read
            ;;
        4)
            echo -n "Enter URL: "
            read url
            echo -n "Optional: Enter Output Filename (Default: web_content.html): "
            read output
            ./web_fetcher.sh "$url" "$output"
            echo "\nPress Enter to return..."; read
            ;;
        5)
            echo -n "Enter Target URL: "
            read url
            echo -n "Enter Wordlist Path: "
            read dict
            ./fuzzer.sh "$url" "$dict"
            echo "\nPress Enter to return..."; read
            ;;
        6)
            echo -n "Enter File or Directory to Watch: "
            read target
            ./file_watcher.sh "$target"
            ;;
        7)
            echo -n "Optional: Enter Log Path (Default: /var/log/system.log): "
            read logfile
            ./log_analyzer.sh "$logfile"
            ;;
        8)
            # Note: For file_finder, we could improve it to take parameters too.
            ./file_finder.sh
            echo "\nPress Enter to return..."; read
            ;;
        9)
            echo "${GREEN}Organizing downloads...${NC}"
            ./organizer.sh
            sleep 2
            ;;
        10)
            echo "${GREEN}Starting Backup process...${NC}"
            ./backup.sh
            echo "\nPress Enter to return..."; read
            ;;
        0)
            echo "${BLUE}Exiting Toolkit. Happy Hacking!${NC}"
            exit 0
            ;;
        *)
            # This is the "fallback" if the user types something invalid.
            echo "${RED}Invalid option: $option${NC}"
            sleep 1
            ;;
    esac
done

# ==============================================================================
# LEARNING TIP:
# The 'case' statement is more efficient and easier to read than 10 'if/else' 
# blocks. By grouping your scripts into categories (Recon, Web, System), 
# you are thinking like a developer who builds "Productive Tools" (UX).
# ==============================================================================
