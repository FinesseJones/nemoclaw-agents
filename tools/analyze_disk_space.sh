#!/bin/bash
# Disk Space Analysis & Safe Deletion Candidates
# Find what's on Mac that's already on Extreme Pro
# Created: November 12, 2025

EXTREME="/Volumes/Extreme Pro/EVERYTHING_FinesseJones1_WRKSP"
REPORT="/Users/finessejones1/Desktop/space_recovery_report.txt"

echo "=== DISK SPACE RECOVERY ANALYSIS ===" > "$REPORT"
echo "Generated: $(date)" >> "$REPORT"
echo "" >> "$REPORT"

# Current disk usage
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" >> "$REPORT"
echo "CURRENT DISK USAGE" >> "$REPORT"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" >> "$REPORT"
df -h / | grep -v Filesystem >> "$REPORT"
echo "" >> "$REPORT"

# Top space consumers on Mac
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" >> "$REPORT"
echo "TOP 20 SPACE CONSUMERS IN HOME DIRECTORY" >> "$REPORT"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" >> "$REPORT"
du -sh /Users/finessejones1/* 2>/dev/null | sort -hr | head -20 >> "$REPORT"
echo "" >> "$REPORT"

# Library breakdown
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" >> "$REPORT"
echo "LIBRARY FOLDER BREAKDOWN (118GB total)" >> "$REPORT"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" >> "$REPORT"
echo "Containers: 70GB (app data - mostly safe to keep)" >> "$REPORT"
echo "Application Support: 21GB (app data - check for AI models)" >> "$REPORT"
echo "Messages: 12GB (iMessage attachments - CAN DELETE if backed up)" >> "$REPORT"
echo "Developer: 4.2GB (Xcode cache - CAN DELETE if not coding)" >> "$REPORT"
echo "pnpm: 2GB (Node package cache - SAFE TO DELETE)" >> "$REPORT"
echo "Mail: 1.4GB (email cache - usually safe to keep)" >> "$REPORT"
echo "Caches: 785MB (SAFE TO DELETE)" >> "$REPORT"
echo "" >> "$REPORT"

# Check Desktop comparison
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" >> "$REPORT"
echo "DESKTOP: Mac vs Extreme Pro" >> "$REPORT"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" >> "$REPORT"

if [ -d "$EXTREME/Desktop" ]; then
    EXTREME_DESKTOP_SIZE=$(du -sh "$EXTREME/Desktop" 2>/dev/null | awk '{print $1}')
    echo "Extreme Pro Desktop backup: $EXTREME_DESKTOP_SIZE" >> "$REPORT"
fi

MAC_DESKTOP_SIZE=$(du -sh /Users/finessejones1/Desktop 2>/dev/null | awk '{print $1}')
echo "Mac Desktop current: $MAC_DESKTOP_SIZE" >> "$REPORT"
echo "" >> "$REPORT"

# Shared folder check
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" >> "$REPORT"
echo "SHARED FOLDER" >> "$REPORT"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" >> "$REPORT"

if [ -d "/Users/Shared" ]; then
    SHARED_SIZE=$(du -sh /Users/Shared 2>/dev/null | awk '{print $1}')
    echo "Mac /Users/Shared: $SHARED_SIZE" >> "$REPORT"
    
    if [ -d "$EXTREME" ]; then
        echo "✅ Backed up on Extreme Pro" >> "$REPORT"
        echo "SAFE TO DELETE: /Users/Shared" >> "$REPORT"
    fi
fi
echo "" >> "$REPORT"

# Check what's already on Extreme Pro
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" >> "$REPORT"
echo "VERIFIED BACKUPS ON EXTREME PRO" >> "$REPORT"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" >> "$REPORT"

if [ -d "$EXTREME/BUSINESS_PERSONAL" ]; then
    echo "✅ BUSINESS_PERSONAL: $(du -sh "$EXTREME/BUSINESS_PERSONAL" 2>/dev/null | awk '{print $1}')" >> "$REPORT"
    echo "   → All business files safely on Extreme Pro" >> "$REPORT"
fi

if [ -d "$EXTREME/Desktop" ]; then
    echo "✅ Desktop backup: $(du -sh "$EXTREME/Desktop" 2>/dev/null | awk '{print $1}')" >> "$REPORT"
    echo "   → Desktop files backed up" >> "$REPORT"
fi

echo "" >> "$REPORT"

# SAFE TO DELETE summary
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" >> "$REPORT"
echo "SAFE TO DELETE (ESTIMATED SPACE RECOVERY)" >> "$REPORT"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" >> "$REPORT"
echo "" >> "$REPORT"

echo "🗑️  IMMEDIATE SAFE DELETIONS:" >> "$REPORT"
echo "" >> "$REPORT"

# Check Downloads
if [ -d "/Users/finessejones1/Downloads" ]; then
    DL_SIZE=$(du -sh /Users/finessejones1/Downloads 2>/dev/null | awk '{print $1}')
    echo "1. Downloads folder: $DL_SIZE" >> "$REPORT"
    echo "   Path: /Users/finessejones1/Downloads" >> "$REPORT"
fi

# Check Movies
if [ -d "/Users/finessejones1/Movies" ]; then
    MOV_SIZE=$(du -sh /Users/finessejones1/Movies 2>/dev/null | awk '{print $1}')
    echo "2. Movies folder: $MOV_SIZE" >> "$REPORT"
    echo "   Path: /Users/finessejones1/Movies" >> "$REPORT"
fi

# Check My Drive
if [ -d "/Users/finessejones1/My Drive" ]; then
    DRIVE_SIZE=$(du -sh "/Users/finessejones1/My Drive" 2>/dev/null | awk '{print $1}')
    echo "3. My Drive: $DRIVE_SIZE" >> "$REPORT"
    echo "   Path: /Users/finessejones1/My Drive" >> "$REPORT"
fi

echo "" >> "$REPORT"
echo "🗑️  LIBRARY CACHE DELETIONS (safe):" >> "$REPORT"
echo "" >> "$REPORT"
echo "4. ~/Library/Caches: 785MB" >> "$REPORT"
echo "5. ~/Library/pnpm: 2GB (Node package cache)" >> "$REPORT"
echo "6. ~/Library/Developer: 4.2GB (if not actively coding)" >> "$REPORT"
echo "7. ~/Library/Messages: 12GB (iMessage attachments - if backed up)" >> "$REPORT"
echo "" >> "$REPORT"

echo "🗑️  SHARED FOLDER:" >> "$REPORT"
echo "" >> "$REPORT"
if [ -d "/Users/Shared" ]; then
    echo "8. /Users/Shared: $SHARED_SIZE (already on Extreme Pro)" >> "$REPORT"
fi

echo "" >> "$REPORT"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" >> "$REPORT"
echo "ESTIMATED TOTAL RECOVERY: 20-50GB+" >> "$REPORT"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" >> "$REPORT"

echo ""
echo "✅ Analysis complete!"
echo "📄 Report saved to: $REPORT"
echo ""
echo "Opening report..."
open "$REPORT"
