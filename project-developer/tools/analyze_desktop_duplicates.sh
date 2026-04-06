#!/bin/bash
# Analyze Desktop: Find what's extra (not on Extreme Pro)
# Mac Desktop: 223GB vs Extreme Pro backup: 111GB = 112GB to find
# Created: November 12, 2025

EXTREME_DESKTOP="/Volumes/Extreme Pro/EVERYTHING_FinesseJones1_WRKSP/Desktop"
MAC_DESKTOP="/Users/finessejones1/Desktop"
REPORT="/Users/finessejones1/Desktop/desktop_cleanup_candidates.txt"

echo "=== DESKTOP CLEANUP ANALYSIS ===" > "$REPORT"
echo "Mac Desktop: 223GB" >> "$REPORT"
echo "Extreme Pro backup: 111GB" >> "$REPORT"
echo "Difference to investigate: 112GB" >> "$REPORT"
echo "" >> "$REPORT"

echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" >> "$REPORT"
echo "LARGEST FOLDERS ON MAC DESKTOP" >> "$REPORT"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" >> "$REPORT"
du -sh "$MAC_DESKTOP"/* 2>/dev/null | sort -hr | head -30 >> "$REPORT"

echo "" >> "$REPORT"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" >> "$REPORT"
echo "FOLDERS ONLY ON MAC (not on Extreme Pro backup)" >> "$REPORT"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" >> "$REPORT"

# Find folders only on Mac
if [ -d "$EXTREME_DESKTOP" ]; then
    for folder in "$MAC_DESKTOP"/*; do
        basename_folder=$(basename "$folder")
        if [ ! -e "$EXTREME_DESKTOP/$basename_folder" ]; then
            size=$(du -sh "$folder" 2>/dev/null | awk '{print $1}')
            echo "📁 $basename_folder: $size" >> "$REPORT"
            echo "   Path: $folder" >> "$REPORT"
        fi
    done
else
    echo "⚠️  Extreme Pro not mounted or Desktop backup not found" >> "$REPORT"
fi

echo "" >> "$REPORT"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" >> "$REPORT"
echo "LARGE FILES (>500MB) ON DESKTOP" >> "$REPORT"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" >> "$REPORT"
find "$MAC_DESKTOP" -type f -size +500M 2>/dev/null | while read file; do
    size=$(du -sh "$file" 2>/dev/null | awk '{print $1}')
    echo "$size - $(basename "$file")" >> "$REPORT"
    echo "   Path: $file" >> "$REPORT"
done

echo "" >> "$REPORT"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" >> "$REPORT"
echo "RECOMMENDED ACTIONS" >> "$REPORT"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" >> "$REPORT"
echo "" >> "$REPORT"
echo "1. Review folders listed as 'only on Mac'" >> "$REPORT"
echo "2. Identify which are:" >> "$REPORT"
echo "   - Temporary/working files (can delete)" >> "$REPORT"
echo "   - Need to backup to Extreme Pro first" >> "$REPORT"
echo "   - Should stay on Mac (active work)" >> "$REPORT"
echo "" >> "$REPORT"
echo "3. Check large files - are they:" >> "$REPORT"
echo "   - Duplicates?" >> "$REPORT"
echo "   - Old exports/renders?" >> "$REPORT"
echo "   - Backed up elsewhere?" >> "$REPORT"

echo ""
echo "✅ Analysis complete!"
echo "📄 Opening report: $REPORT"
open "$REPORT"
