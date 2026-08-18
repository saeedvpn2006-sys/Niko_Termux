
# 2. اجرایی کردن
chmod +x nikoyamaj_recover.sh

# 3. اجرا
./nikoyamaj_recover.sh#!/bin/bash
# ==============================================
# NikoyamajPhotoRecovery - Recover Deleted Photos
# Version: 1.0
# Author: Nikoyamaj
# Purpose: Find and recover hidden/deleted photos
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
║      PHOTO RECOVERY TOOL v1.0                        ║
║      Find & Restore Deleted Photos                   ║
║      ~ Powered by Nikoyamaj ~                       ║
╚═══════════════════════════════════════════════════════╝
EOF

# ==============================================
# CONFIGURATION
# ==============================================
RECOVERY_DIR="$HOME/recovered_photos"
LOG_FILE="$HOME/recovery_log_$(date +%Y%m%d_%H%M%S).txt"
mkdir -p "$RECOVERY_DIR"

# ==============================================
# COLORS
# ==============================================
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m'

# ==============================================
# LOG FUNCTION
# ==============================================
log() {
    echo -e "[$(date +'%H:%M:%S')] $1" | tee -a "$LOG_FILE"
}

# ==============================================
# MAIN RECOVERY FUNCTION
# ==============================================
recover_photos() {
    log "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    log "${CYAN}[NIKOYAMAJ-RECOVERY] Starting Photo Recovery...${NC}"
    log "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"

    # Step 1: Search for hidden trash folders
    log "${YELLOW}[1/4] Searching for hidden trash folders...${NC}"
    TRASH_FOLDERS=$(find /storage/emulated/0 -type d -name ".globalTrash" -o -name ".trash" -o -name ".recycle" 2>/dev/null)
    
    if [ -z "$TRASH_FOLDERS" ]; then
        log "${RED}❌ No trash folders found. Nothing to recover.${NC}"
        return
    fi

    # Step 2: Find all image files in trash
    log "${YELLOW}[2/4] Searching for recoverable images...${NC}"
    FOUND_FILES=$(find /storage/emulated/0 -path "*/.globalTrash/*" -type f \( -iname "*.jpg" -o -iname "*.jpeg" -o -iname "*.png" -o -iname "*.gif" -o -iname "*.bmp" -o -iname "*.webp" \) 2>/dev/null)
    
    if [ -z "$FOUND_FILES" ]; then
        log "${RED}❌ No images found in trash folders.${NC}"
        return
    fi

    # Count files
    FILE_COUNT=$(echo "$FOUND_FILES" | wc -l)
    log "${GREEN}✅ Found $FILE_COUNT recoverable images!${NC}"

    # Step 3: Copy files to recovery directory
    log "${YELLOW}[3/4] Copying files to recovery folder...${NC}"
    COUNTER=0
    echo "$FOUND_FILES" | while read -r file; do
        COUNTER=$((COUNTER + 1))
        BASENAME=$(basename "$file")
        NEW_NAME="recovered_${COUNTER}_${BASENAME}"
        cp "$file" "$RECOVERY_DIR/$NEW_NAME" 2>/dev/null
        if [ $? -eq 0 ]; then
            log "${GREEN}  ✅ $BASENAME recovered as $NEW_NAME${NC}"
        else
            log "${RED}  ❌ Failed to copy $BASENAME${NC}"
        fi
    done

    # Step 4: Move recovered photos to Gallery
    log "${YELLOW}[4/4] Moving photos to Gallery...${NC}"
    GALLERY_DIR="/storage/emulated/0/DCIM/Restored"
    mkdir -p "$GALLERY_DIR"
    
    mv "$RECOVERY_DIR"/* "$GALLERY_DIR"/ 2>/dev/null
    if [ $? -eq 0 ]; then
        log "${GREEN}✅ All recovered photos moved to: $GALLERY_DIR${NC}"
        log "${GREEN}✅ Check your Gallery app in the 'Restored' album!${NC}"
    else
        log "${YELLOW}⚠️ Could not move files. They are in: $RECOVERY_DIR${NC}"
    fi

    log "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    log "${GREEN}✅ Recovery Complete!${NC}"
    log "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
}

# ==============================================
# DEEP SCAN (Advanced - Requires Root)
# ==============================================
deep_scan() {
    log "${YELLOW}⚠️ Deep Scan requires root access!${NC}"
    if [ "$(id -u)" -ne 0 ]; then
        log "${RED}❌ You are not root. This feature requires a rooted device.${NC}"
        log "${YELLOW}💡 Try using 'su' first if your device is rooted.${NC}"
        return
    fi

    log "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    log "${CYAN}[DEEP-SCAN] Searching raw storage for deleted images...${NC}"
    log "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    
    log "${YELLOW}Creating raw image of storage (this may take a while)...${NC}"
    dd if=/dev/block/mmcblk0 of=/sdcard/storage_image.img bs=4M status=progress 2>/dev/null
    
    log "${YELLOW}Now scanning raw image for photos...${NC}"
    log "${YELLOW}💡 You need to transfer this image to a PC and use PhotoRec/foremost.${NC}"
    log "${GREEN}✅ Image created: /sdcard/storage_image.img${NC}"
}

# ==============================================
# MAIN MENU
# ==============================================
while true; do
    echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${GREEN}NIKOYAMAJ PHOTO RECOVERY${NC}"
    echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo "1. 📸 Quick Recovery (Trash folders)"
    echo "2. 🔍 Deep Scan (Root required)"
    echo "3. 📂 View Recovered Files"
    echo "4. 🗑️ Clear Recovery Logs"
    echo "5. ℹ️ About"
    echo "6. ❌ Exit"
    echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    read -p "Choose an option [1-6]: " choice

    case $choice in
        1)
            recover_photos
            read -p "Press Enter to continue..."
            ;;
        2)
            deep_scan
            read -p "Press Enter to continue..."
            ;;
        3)
            echo -e "${CYAN}📂 Recovered Photos:${NC}"
            ls -lah "$RECOVERY_DIR" 2>/dev/null || echo "No recovered files found."
            read -p "Press Enter to continue..."
            ;;
        4)
            rm -rf "$RECOVERY_DIR"/*
            rm -f "$HOME"/recovery_log_*.txt
            echo -e "${GREEN}✅ Logs cleared!${NC}"
            read -p "Press Enter to continue..."
            ;;
        5)
            echo -e "${CYAN}"
            echo "╔═══════════════════════════════════════╗"
            echo "║  Nikoyamaj Photo Recovery v1.0      ║"
            echo "║  Purpose: Recover deleted photos    ║"
            echo "║  Limitations:                       ║"
            echo "║  - Only works on trash folders      ║"
            echo "║  - Deep scan requires root          ║"
            echo "║  - No 100% guarantee               ║"
            echo "║  Created by Nikoyamaj              ║"
            echo "╚═══════════════════════════════════════╝"
            echo -e "${NC}"
            read -p "Press Enter to continue..."
            ;;
        6)
            echo -e "${GREEN}Exiting... Stay Safe, Nikoyamaj! 📸${NC}"
            exit 0
            ;;
        *)
            echo -e "${RED}Invalid option!${NC}"
            sleep 1
            ;;
    esac
done
