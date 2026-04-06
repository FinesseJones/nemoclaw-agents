#!/bin/bash
# Detailed Comparison Report
# Shows what's on Mac vs Extreme Pro before any deletion
# Created: November 11, 2025

DEST="/Volumes/Extreme Pro/EVERYTHING_FinesseJones1_WRKSP/BUSINESS_PERSONAL"
REPORT="/Users/finessejones1/Desktop/detailed_comparison_report.txt"

echo "=== DETAILED COMPARISON REPORT ===" > "$REPORT"
echo "Generated: $(date)" >> "$REPORT"
echo "" >> "$REPORT"

# Function to compare folders
compare_folders() {
    local src="$1"
    local dest="$2"
    local name="$3"
    
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" >> "$REPORT"
    echo "📁 $name" >> "$REPORT"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" >> "$REPORT"
    
    # Check if folders exist
    if [ ! -d "$src" ]; then
        echo "  Mac: ❌ Folder doesn't exist" >> "$REPORT"
    else
        src_size=$(du -sh "$src" 2>/dev/null | awk '{print $1}')
        src_count=$(find "$src" -type f 2>/dev/null | wc -l | tr -d ' ')
        echo "  Mac: ✅ $src_count files, $src_size" >> "$REPORT"
        
        # Show first 5 files as sample
        if [ "$src_count" -gt 0 ]; then
            echo "    Sample files on Mac:" >> "$REPORT"
            find "$src" -type f 2>/dev/null | head -5 | while read file; do
                echo "      - $(basename "$file")" >> "$REPORT"
            done
        fi
    fi
    
    echo "" >> "$REPORT"
    
    if [ ! -d "$dest" ]; then
        echo "  Extreme Pro: ❌ Folder doesn't exist" >> "$REPORT"
    else
        dest_size=$(du -sh "$dest" 2>/dev/null | awk '{print $1}')
        dest_count=$(find "$dest" -type f 2>/dev/null | wc -l | tr -d ' ')
        echo "  Extreme Pro: ✅ $dest_count files, $dest_size" >> "$REPORT"
        
        # Show first 5 files as sample
        if [ "$dest_count" -gt 0 ]; then
            echo "    Sample files on Extreme Pro:" >> "$REPORT"
            find "$dest" -type f 2>/dev/null | head -5 | while read file; do
                echo "      - $(basename "$file")" >> "$REPORT"
            done
        fi
    fi
    
    echo "" >> "$REPORT"
    
    # Safety assessment
    if [ -d "$src" ] && [ -d "$dest" ]; then
        if [ "$src_count" -eq 0 ] && [ "$dest_count" -gt 0 ]; then
            echo "  ✅ SAFE TO DELETE: Mac is empty, files on Extreme Pro" >> "$REPORT"
        elif [ "$src_count" -eq 0 ] && [ "$dest_count" -eq 0 ]; then
            echo "  ✅ SAFE TO DELETE: Both empty" >> "$REPORT"
        elif [ "$dest_count" -ge "$src_count" ]; then
            echo "  ⚠️  LIKELY SAFE: Extreme Pro has same or more files" >> "$REPORT"
        else
            echo "  ❌ NOT SAFE: Mac has MORE files than Extreme Pro!" >> "$REPORT"
        fi
    fi
    
    echo "" >> "$REPORT"
    echo "" >> "$REPORT"
}

echo "Generating detailed comparison..." 

# Compare all folders
compare_folders "/Users/finessejones1/ChumsApp" "$DEST/Projects/ChumsApp" "ChumsApp"
compare_folders "/Users/finessejones1/Agent-S" "$DEST/Projects/Agent-S" "Agent-S"
compare_folders "/Users/finessejones1/BUSINESS_FOR_VM" "$DEST/TACF" "BUSINESS_FOR_VM"
compare_folders "/Users/finessejones1/open-webui" "$DEST/AI_Tools/open-webui" "open-webui"
compare_folders "/Users/finessejones1/TO_MOVE" "$DEST/Archive/TO_MOVE" "TO_MOVE"
compare_folders "/Users/finessejones1/CascadeProjects" "$DEST/Projects/CascadeProjects" "CascadeProjects"
compare_folders "/Users/finessejones1/tmuxai" "$DEST/AI_Tools/tmuxai" "tmuxai"
compare_folders "/Users/finessejones1/go" "$DEST/Development/go" "go"
compare_folders "/Users/finessejones1/hope-signal-backend-main" "$DEST/Projects/hope-signal" "hope-signal-backend"
compare_folders "/Users/finessejones1/Project Mangement" "$DEST/TACF/Project_Management" "Project Mangement"
compare_folders "/Users/finessejones1/macshare" "$DEST/TACF" "macshare"
compare_folders "/Users/finessejones1/pinokio" "$DEST/AI_Tools/pinokio" "pinokio"
compare_folders "/Users/finessejones1/UnrealEngine" "$DEST/Development/UnrealEngine" "UnrealEngine"
compare_folders "/Users/finessejones1/actions" "$DEST/Development/actions" "actions"
compare_folders "/Users/finessejones1/configs" "$DEST/Development/configs" "configs"
compare_folders "/Users/finessejones1/nodes" "$DEST/Development/nodes" "nodes"
compare_folders "/Users/finessejones1/bin" "$DEST/Development/bin" "bin"
compare_folders "/Users/finessejones1/data" "$DEST/Development/data" "data"
compare_folders "/Users/finessejones1/gh_2.69.0_macOS_amd64" "$DEST/Development/gh_tools" "gh_tools"
compare_folders "/Users/finessejones1/Prisoner Of Love Manuscript" "$DEST/Personal_Docs/Prisoner_Of_Love_Manuscript" "Prisoner Of Love Manuscript"
compare_folders "/Users/finessejones1/Prayer Journal Promo" "$DEST/Personal_Docs/Prayer_Journal_Promo" "Prayer Journal Promo"

echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" >> "$REPORT"
echo "REPORT COMPLETE" >> "$REPORT"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" >> "$REPORT"

echo ""
echo "✅ Report generated!"
echo "📄 Opening report: $REPORT"
echo ""

# Open the report
open "$REPORT"
