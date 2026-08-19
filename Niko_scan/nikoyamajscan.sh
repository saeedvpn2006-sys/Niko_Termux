#!/bin/bash
# ==============================================
# NikoyamajScan - Ultimate Security Tool
# Version: 5.0 - Multi-Language Security Suite
# Author: Nikoyamaj
# ==============================================
# Languages: Bash + Python + Perl + AWK
# Purpose: Full System Malware Scanner for Termux
# ==============================================

clear
cat << "EOF"
╔═══════════════════════════════════════════════════════╗
║                                                       ║
║   ███╗   ██╗██╗██╗  ██╗ ██████╗ ██╗   ██╗ █████╗   ║
║   ████╗  ██║██║██║ ██╔╝██╔═══██╗╚██╗ ██╔╝██╔══██╗  ║
║   ██╔██╗ ██║██║█████╔╝ ██║   ██║ ╚████╔╝ ███████║  ║
║   ██║╚██╗██║██║██╔═██╗ ██║   ██║  ╚██╔╝  ██╔══██║  ║
║   ██║ ╚████║██║██║  ██╗╚██████╔╝   ██║   ██║  ██║  ║
║   ╚═╝  ╚═══╝╚═╝╚═╝  ╚═╝ ╚═════╝    ╚═╝   ╚═╝  ╚═╝  ║
║                                                       ║
║      NIKOYAMAJ SCAN v5.0                             ║
║      The Ultimate Malware Hunter                    ║
║      ~ Keep Your Device Safe ~                     ║
╚═══════════════════════════════════════════════════════╝
EOF

# ==============================================
# CONFIGURATION
# ==============================================
QUARANTINE_DIR="$HOME/nikoyamaj_quarantine"
LOG_DIR="$HOME/nikoyamaj_logs"
REPORT_FILE="$LOG_DIR/full_scan_$(date +%Y%m%d_%H%M%S).txt"
mkdir -p "$QUARANTINE_DIR" "$LOG_DIR"

# ==============================================
# COLORS FOR OUTPUT
# ==============================================
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
CYAN='\033[0;36m'
NC='\033[0m'

# ==============================================
# LOG FUNCTION
# ==============================================
log() {
    echo -e "[$(date +'%H:%M:%S')] $1" | tee -a "$REPORT_FILE"
}

# ==============================================
# PYTHON MODULE: Deep String Analysis
# ==============================================
python_deep_scan() {
    python3 - "$1" << 'EOF'
import os, sys, re, hashlib, json
from pathlib import Path

file_path = sys.argv[1]
suspicious_patterns = [
    r'eval\s*\(', r'exec\s*\(', r'base64\.b64decode', r'__import__',
    r'os\.system', r'subprocess\.', r'rm -rf', r'chmod 777',
    r'wget\s+.*\|', r'curl\s+.*\|', r'bash\s+-c', r'powershell',
    r'cmd\.exe', r'/bin/sh', r'socket\.', r'requests\.get',
    r'telegram', r'bot', r'token', r'api_key'
]

try:
    with open(file_path, 'r', errors='ignore') as f:
        content = f.read()
    matches = []
    for pattern in suspicious_patterns:
        if re.search(pattern, content, re.IGNORECASE):
            matches.append(pattern)
    if matches:
        print(f"PYTHON-ANALYSIS: Found {len(matches)} suspicious patterns")
        for m in matches:
            print(f"  → {m}")
    hash_md5 = hashlib.md5(content.encode()).hexdigest()
    print(f"MD5: {hash_md5}")
except Exception as e:
    print(f"PYTHON-ERROR: {e}")
EOF
}

# ==============================================
# PERL MODULE: Network & Port Analysis
# ==============================================
perl_network_scan() {
    perl -e '
use strict;
use warnings;
print "PERL-NET-SCAN: Checking network connections...\n";
my @connections = `/system/bin/netstat -tuna 2>/dev/null`;
my $count = 0;
foreach my $line (@connections) {
    if ($line =~ /ESTABLISHED/ && $line !~ /127\.0\.0\.1/ && $line !~ /::1/) {
        $count++;
        print "  → $line";
    }
}
print "Total established connections: $count\n";
'
}

# ==============================================
# AWK MODULE: Log Analysis
# ==============================================
awk_log_analyzer() {
    find ~ -name "*.log" -type f 2>/dev/null | head -20 | awk '
    BEGIN { print "AWK-LOG-ANALYZER: Scanning logs for errors..." }
    {
        file = $0
        cmd = "strings \"" file "\" 2>/dev/null | grep -iE \"error|fail|malware|virus|hack|exploit|unauthorized\" | head -3"
        while ((cmd | getline line) > 0) {
            print "  [" file "] " line
        }
        close(cmd)
    }
    END { print "AWK-LOG-ANALYZER: Log scan complete." }
    '
}

# ==============================================
# BASH MODULE: Full System Scan
# ==============================================
bash_full_scan() {
    log "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    log "${CYAN}[NIKOYAMAJ-SCANNER] Starting Full System Scan...${NC}"
    log "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"

    # Scan Downloads
    DOWNLOAD_DIR="/storage/emulated/0/Download"
    if [ -d "$DOWNLOAD_DIR" ]; then
        log "${YELLOW}[1/6] Scanning Downloads folder...${NC}"
        find "$DOWNLOAD_DIR" -type f \( -name "*.apk" -o -name "*.sh" -o -name "*.py" -o -name "*.js" -o -name "*.jar" \) 2>/dev/null | while read -r file; do
            size=$(du -h "$file" 2>/dev/null | cut -f1)
            log "${CYAN}  📄 $file (Size: $size)${NC}"
            python_deep_scan "$file" 2>/dev/null
            strings "$file" 2>/dev/null | grep -Ei 'eval|exec|base64|wget|curl|cmd' | head -2 | while read -r line; do
                log "${RED}    ⚠️ Found: $line${NC}"
            done
        done
    fi

    # Scan DCIM
    DCIM_DIR="/storage/emulated/0/DCIM"
    if [ -d "$DCIM_DIR" ]; then
        log "${YELLOW}[2/6] Scanning DCIM folder for hidden files...${NC}"
        find "$DCIM_DIR" -type f -name ".*" 2>/dev/null | while read -r file; do
            log "${RED}  🔍 Hidden file found: $file${NC}"
        done
    fi

    # Scan Termux Home
    log "${YELLOW}[3/6] Scanning Termux home directory...${NC}"
    find ~ -maxdepth 2 -type f \( -name "*.sh" -o -name "*.py" -o -name "*.js" -o -name "*.bin" \) 2>/dev/null | while read -r file; do
        size=$(du -h "$file" 2>/dev/null | cut -f1)
        log "${CYAN}  📄 $file (Size: $size)${NC}"
    done

    # Scan APK files
    log "${YELLOW}[4/6] Searching for APK files...${NC}"
    find /storage/emulated/0 -type f -name "*.apk" 2>/dev/null | while read -r file; do
        hash=$(sha256sum "$file" 2>/dev/null | awk '{print $1}' | cut -c1-16)
        log "${PURPLE}  📦 $file (SHA256: ${hash}...)${NC}"
    done

    # Network Scan (Perl)
    log "${YELLOW}[5/6] Network Analysis (Perl Module)...${NC}"
    perl_network_scan | tee -a "$REPORT_FILE"

    # Log Analysis (AWK)
    log "${YELLOW}[6/6] Log Analysis (AWK Module)...${NC}"
    awk_log_analyzer | tee -a "$REPORT_FILE"

    log "${GREEN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    log "${GREEN}✅ Full Scan Complete!${NC}"
    log "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
}

# ==============================================
# QUARANTINE MANAGER
# ==============================================
manage_quarantine() {
    echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${YELLOW}📦 QUARANTINE MANAGER${NC}"
    echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    
    if [ -z "$(ls -A $QUARANTINE_DIR 2>/dev/null)" ]; then
        echo -e "${GREEN}✅ Quarantine is empty. All clean!${NC}"
    else
        echo -e "${RED}⚠️ Files in quarantine:${NC}"
        ls -lah "$QUARANTINE_DIR"
        echo ""
        read -p "Do you want to delete all quarantined files? (y/n): " clear_q
        if [[ "$clear_q" == "y" ]]; then
            rm -rf "$QUARANTINE_DIR"/*
            echo -e "${GREEN}✅ Quarantine cleared!${NC}"
        fi
    fi
}

# ==============================================
# SHOW REPORT
# ==============================================
show_report() {
    if [ -f "$REPORT_FILE" ]; then
        echo -e "${CYAN}📄 Last Scan Report:${NC}"
        echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
        cat "$REPORT_FILE"
    else
        echo -e "${YELLOW}No scan report found. Run a scan first!${NC}"
    fi
}

# ==============================================
# MAIN MENU
# ==============================================
while true; do
    echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${GREEN}NIKOYAMAJ SCAN - MAIN MENU${NC}"
    echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo "1. 🔍 Full System Scan (Comprehensive)"
    echo "2. 🚀 Quick Scan (Downloads only)"
    echo "3. 📦 Manage Quarantine"
    echo "4. 📄 View Last Report"
    echo "5. 🗑️ Clear All Logs"
    echo "6. ℹ️ About This Tool"
    echo "7. ❌ Exit"
    echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    read -p "Choose an option [1-7]: " main_choice

    case $main_choice in
        1)
            bash_full_scan
            echo -e "${GREEN}✅ Scan completed! Report saved to: $REPORT_FILE${NC}"
            read -p "Press Enter to continue..."
            ;;
        2)
            log "${YELLOW}Quick Scan Mode...${NC}"
            DOWNLOAD_DIR="/storage/emulated/0/Download"
            if [ -d "$DOWNLOAD_DIR" ]; then
                find "$DOWNLOAD_DIR" -type f \( -name "*.apk" -o -name "*.sh" -o -name "*.py" -o -name "*.js" \) 2>/dev/null | while read -r file; do
                    echo -e "${CYAN}📄 $file${NC}"
                    strings "$file" 2>/dev/null | grep -Ei 'eval|exec|wget|curl|base64' | head -3 | while read -r line; do
                        echo -e "${RED}  ⚠️ $line${NC}"
                    done
                done
            else
                echo -e "${RED}Downloads folder not accessible!${NC}"
            fi
            read -p "Press Enter to continue..."
            ;;
        3)
            manage_quarantine
            read -p "Press Enter to continue..."
            ;;
        4)
            show_report
            read -p "Press Enter to continue..."
            ;;
        5)
            rm -rf "$LOG_DIR"/*.txt
            echo -e "${GREEN}✅ Logs cleared!${NC}"
            read -p "Press Enter to continue..."
            ;;
        6)
            echo -e "${CYAN}"
            echo "╔═══════════════════════════════════════╗"
            echo "║  NIKOYAMAJ SCAN v5.0               ║"
            echo "║  Languages: Bash + Python + Perl    ║"
            echo "║           + AWK                    ║"
            echo "║  Purpose: Ultimate Malware Scanner ║"
            echo "║  For Termux on Android             ║"
            echo "║  Created by Nikoyamaj              ║"
            echo "╚═══════════════════════════════════════╝"
            echo -e "${NC}"
            read -p "Press Enter to continue..."
            ;;
        7)
            echo -e "${GREEN}Exiting... Stay Safe, Nikoyamaj! 🛡️${NC}"
            exit 0
            ;;
        *)
            echo -e "${RED}Invalid option!${NC}"
            sleep 1
            ;;
    esac
done
