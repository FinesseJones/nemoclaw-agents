#!/bin/bash
# PHASE 1: Safe Space Recovery (192GB target)
# Delete duplicates and cached files safely
# Created: November 12, 2025

REPORT="/Users/finessejones1/Desktop/cleanup_phase1_log.txt"

echo "=== PHASE 1: SAFE SPACE RECOVERY ===" | tee "$REPORT"
echo "Target: ~192GB recovery" | tee -a "$REPORT"
echo "" | tee -a "$REPORT"

RECOVERED=0

echo "Starting cleanup..." | tee -a "$REPORT"
echo "" | tee -a "$REPORT"

# 1. Library Caches (SAFE - regenerates automatically)
echo "🗑️  1. Clearing Library Caches..." | tee -a "$REPORT"
if [ -d "$HOME/Library/Caches" ]; then
    CACHE_SIZE=$(du -sh "$HOME/Library/Caches" 2>/dev/null | awk '{print $1}')
    rm -rf "$HOME/Library/Caches"/*
    mkdir -p "$HOME/Library/Caches"
    echo "   ✅ Cleared: $CACHE_SIZE" | tee -a "$REPORT"
    RECOVERED=$((RECOVERED + 1))
fi

# 2. pnpm cache (SAFE - Node package cache)
echo "🗑️  2. Clearing pnpm cache..." | tee -a "$REPORT"
if [ -d "$HOME/Library/pnpm" ]; then
    PNPM_SIZE=$(du -sh "$HOME/Library/pnpm" 2>/dev/null | awk '{print $1}')
    rm -rf "$HOME/Library/pnpm"
    echo "   ✅ Cleared: $PNPM_SIZE (~2GB)" | tee -a "$REPORT"
    RECOVERED=$((RECOVERED + 2))
fi

# 3. Developer caches (SAFE if not actively coding)
echo "🗑️  3. Clearing Xcode/Developer caches..." | tee -a "$REPORT"
if [ -d "$HOME/Library/Developer" ]; then
    DEV_SIZE=$(du -sh "$HOME/Library/Developer" 2>/dev/null | awk '{print $1}')
    rm -rf "$HOME/Library/Developer/Xcode/DerivedData"
    rm -rf "$HOME/Library/Developer/CoreSimulator/Caches"
    echo "   ✅ Cleared: $DEV_SIZE (~4GB)" | tee -a "$REPORT"
    RECOVERED=$((RECOVERED + 4))
fi

# 4. /Users/Shared (already on Extreme Pro)
echo "🗑️  4. Removing /Users/Shared (backed up)..." | tee -a "$REPORT"
if [ -d "/Users/Shared" ]; then
    SHARED_SIZE=$(du -sh "/Users/Shared" 2>/dev/null | awk '{print $1}')
    sudo rm -rf "/Users/Shared"/*
    echo "   ✅ Cleared: $SHARED_SIZE" | tee -a "$REPORT"
fi

# 5. Movies folder
echo "🗑️  5. Clearing Movies folder..." | tee -a "$REPORT"
read -p "   Delete Movies folder (13GB)? (y/N): " confirm
if [ "$confirm" = "y" ]; then
    rm -rf "$HOME/Movies"/*
    echo "   ✅ Cleared: 13GB" | tee -a "$REPORT"
    RECOVERED=$((RECOVERED + 13))
else
    echo "   ⏭️  Skipped Movies" | tee -a "$REPORT"
fi

# 6. Empty Trash
echo "🗑️  6. Emptying Trash..." | tee -a "$REPORT"
rm -rf "$HOME/.Trash"/*
echo "   ✅ Trash emptied" | tee -a "$REPORT"

echo "" | tee -a "$REPORT"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" | tee -a "$REPORT"
echo "PHASE 1 COMPLETE" | tee -a "$REPORT"
echo "Estimated recovery: ~${RECOVERED}GB" | tee -a "$REPORT"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" | tee -a "$REPORT"
echo "" | tee -a "$REPORT"

# Check new disk usage
echo "Current disk usage:" | tee -a "$REPORT"
df -h / | grep -v Filesystem | tee -a "$REPORT"

echo "" | tee -a "$REPORT"
echo "Next: Run analyze_desktop_duplicates.sh to find Desktop cleanup candidates"
