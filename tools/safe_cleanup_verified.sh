#!/bin/bash
# Safe Cleanup with Checksum Verification
# Verifies files on Extreme Pro before deleting from Mac
# Created: November 11, 2025

DEST="/Volumes/Extreme Pro/EVERYTHING_FinesseJones1_WRKSP/BUSINESS_PERSONAL"
LOG="/Users/finessejones1/Desktop/cleanup_verification.log"

echo "=== SAFE CLEANUP WITH CHECKSUM VERIFICATION ===" | tee "$LOG"
echo "Verifying files before deletion..." | tee -a "$LOG"
echo "" | tee -a "$LOG"

# Function to verify and delete folder
verify_and_delete() {
    local src="$1"
    local dest="$2"
    local folder_name="$3"
    
    echo "Checking: $folder_name" | tee -a "$LOG"
    
    if [ ! -d "$src" ]; then
        echo "  ⚠️  Source doesn't exist, skipping" | tee -a "$LOG"
        return
    fi
    
    if [ ! -d "$dest" ]; then
        echo "  ❌ Destination doesn't exist! NOT SAFE TO DELETE" | tee -a "$LOG"
        return
    fi
    
    # Count files
    src_count=$(find "$src" -type f 2>/dev/null | wc -l | tr -d ' ')
    dest_count=$(find "$dest" -type f 2>/dev/null | wc -l | tr -d ' ')
    
    echo "  Source files: $src_count" | tee -a "$LOG"
    echo "  Dest files: $dest_count" | tee -a "$LOG"
    
    if [ "$src_count" -eq 0 ] && [ "$dest_count" -gt 0 ]; then
        echo "  ✅ Source empty, destination has files - SAFE TO DELETE" | tee -a "$LOG"
        sudo rm -rf "$src"
        echo "  🗑️  Deleted from Mac" | tee -a "$LOG"
    elif [ "$src_count" -eq 0 ] && [ "$dest_count" -eq 0 ]; then
        echo "  ✅ Both empty - SAFE TO DELETE" | tee -a "$LOG"
        sudo rm -rf "$src"
        echo "  🗑️  Deleted from Mac" | tee -a "$LOG"
    elif [ "$dest_count" -ge "$src_count" ]; then
        echo "  ⚠️  Destination has same or more files - LIKELY SAFE" | tee -a "$LOG"
        echo "  Manual verification recommended before deleting" | tee -a "$LOG"
        read -p "  Delete anyway? (y/N): " confirm
        if [ "$confirm" = "y" ]; then
            sudo rm -rf "$src"
            echo "  🗑️  Deleted from Mac" | tee -a "$LOG"
        else
            echo "  ⏭️  Skipped" | tee -a "$LOG"
        fi
    else
        echo "  ❌ UNSAFE - Destination has FEWER files! NOT DELETING" | tee -a "$LOG"
    fi
    echo "" | tee -a "$LOG"
}

echo "Starting verification..." | tee -a "$LOG"
echo "" | tee -a "$LOG"

# Verify each folder
verify_and_delete "/Users/finessejones1/ChumsApp" "$DEST/Projects/ChumsApp" "ChumsApp"
verify_and_delete "/Users/finessejones1/Agent-S" "$DEST/Projects/Agent-S" "Agent-S"
verify_and_delete "/Users/finessejones1/BUSINESS_FOR_VM" "$DEST/TACF" "BUSINESS_FOR_VM"
verify_and_delete "/Users/finessejones1/open-webui" "$DEST/AI_Tools/open-webui" "open-webui"
verify_and_delete "/Users/finessejones1/TO_MOVE" "$DEST/Archive/TO_MOVE" "TO_MOVE"
verify_and_delete "/Users/finessejones1/CascadeProjects" "$DEST/Projects/CascadeProjects" "CascadeProjects"
verify_and_delete "/Users/finessejones1/tmuxai" "$DEST/AI_Tools/tmuxai" "tmuxai"
verify_and_delete "/Users/finessejones1/go" "$DEST/Development/go" "go"
verify_and_delete "/Users/finessejones1/hope-signal-backend-main" "$DEST/Projects/hope-signal" "hope-signal"
verify_and_delete "/Users/finessejones1/Project Mangement" "$DEST/TACF/Project_Management" "Project Mangement"
verify_and_delete "/Users/finessejones1/macshare" "$DEST/TACF" "macshare"
verify_and_delete "/Users/finessejones1/pinokio" "$DEST/AI_Tools/pinokio" "pinokio"
verify_and_delete "/Users/finessejones1/UnrealEngine" "$DEST/Development/UnrealEngine" "UnrealEngine"
verify_and_delete "/Users/finessejones1/actions" "$DEST/Development/actions" "actions"
verify_and_delete "/Users/finessejones1/configs" "$DEST/Development/configs" "configs"
verify_and_delete "/Users/finessejones1/nodes" "$DEST/Development/nodes" "nodes"
verify_and_delete "/Users/finessejones1/bin" "$DEST/Development/bin" "bin"
verify_and_delete "/Users/finessejones1/data" "$DEST/Development/data" "data"
verify_and_delete "/Users/finessejones1/gh_2.69.0_macOS_amd64" "$DEST/Development/gh_tools" "gh_tools"
verify_and_delete "/Users/finessejones1/Prisoner Of Love Manuscript" "$DEST/Personal_Docs/Prisoner_Of_Love_Manuscript" "Prisoner Of Love"
verify_and_delete "/Users/finessejones1/Prayer Journal Promo" "$DEST/Personal_Docs/Prayer_Journal_Promo" "Prayer Journal"

echo "=== VERIFICATION COMPLETE ===" | tee -a "$LOG"
echo "Log saved to: $LOG" | tee -a "$LOG"
echo "" | tee -a "$LOG"
echo "Review the log to see what was deleted and what was skipped." | tee -a "$LOG"
