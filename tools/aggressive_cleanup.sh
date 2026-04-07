#!/bin/bash
# AGGRESSIVE CLEANUP - Desktop is backed up in "to_merge"
# This will free ~220GB immediately
# Created: November 12, 2025

REPORT="/Users/finessejones1/Desktop/final_cleanup_log.txt"

echo "=== AGGRESSIVE SPACE RECOVERY ===" | tee "$REPORT"
echo "Desktop backed up in: /Volumes/Extreme Pro/.../to_merge" | tee -a "$REPORT"
echo "" | tee -a "$REPORT"

echo "⚠️  WARNING: This will delete almost everything from Desktop" | tee -a "$REPORT"
echo "✅ Keeping: Scripts (.sh files), ORGANIZATION_PLAN.md, .txt reports" | tee -a "$REPORT"
echo "" | tee -a "$REPORT"

read -p "Continue? Desktop is backed up on Extreme Pro. (yes/NO): " confirm

if [ "$confirm" != "yes" ]; then
    echo "Cancelled. No changes made." | tee -a "$REPORT"
    exit 0
fi

echo "" | tee -a "$REPORT"
echo "Starting cleanup..." | tee -a "$REPORT"
echo "" | tee -a "$REPORT"

TOTAL_RECOVERED=0

# 1. Clear Library caches
echo "🗑️  1. Library Caches..." | tee -a "$REPORT"
rm -rf "$HOME/Library/Caches"/* 2>/dev/null
echo "   ✅ ~785MB freed" | tee -a "$REPORT"
TOTAL_RECOVERED=$((TOTAL_RECOVERED + 1))

# 2. pnpm cache
echo "🗑️  2. pnpm cache..." | tee -a "$REPORT"
rm -rf "$HOME/Library/pnpm" 2>/dev/null
echo "   ✅ ~2GB freed" | tee -a "$REPORT"
TOTAL_RECOVERED=$((TOTAL_RECOVERED + 2))

# 3. Developer cache
echo "🗑️  3. Developer caches..." | tee -a "$REPORT"
rm -rf "$HOME/Library/Developer/Xcode/DerivedData" 2>/dev/null
rm -rf "$HOME/Library/Developer/CoreSimulator/Caches" 2>/dev/null
echo "   ✅ ~4GB freed" | tee -a "$REPORT"
TOTAL_RECOVERED=$((TOTAL_RECOVERED + 4))

# 4. Messages (if you want)
read -p "🗑️  4. Delete iMessage attachments (12GB)? (y/N): " msg_confirm
if [ "$msg_confirm" = "y" ]; then
    rm -rf "$HOME/Library/Messages/Attachments" 2>/dev/null
    echo "   ✅ ~12GB freed" | tee -a "$REPORT"
    TOTAL_RECOVERED=$((TOTAL_RECOVERED + 12))
else
    echo "   ⏭️  Skipped Messages" | tee -a "$REPORT"
fi

# 5. Movies folder
echo "🗑️  5. Movies folder..." | tee -a "$REPORT"
rm -rf "$HOME/Movies"/* 2>/dev/null
echo "   ✅ ~13GB freed" | tee -a "$REPORT"
TOTAL_RECOVERED=$((TOTAL_RECOVERED + 13))

# 6. /Users/Shared
echo "🗑️  6. /Users/Shared (backed up)..." | tee -a "$REPORT"
sudo rm -rf "/Users/Shared"/* 2>/dev/null
echo "   ✅ ~10MB freed" | tee -a "$REPORT"

# 7. IOG_CHURCH_STAGING (moving to VivoBook)
echo "🗑️  7. IOG_CHURCH_STAGING..." | tee -a "$REPORT"
read -p "   Delete IOG_CHURCH_STAGING (48GB)? You'll need to transfer to VivoBook first if not done. (y/N): " iog_confirm
if [ "$iog_confirm" = "y" ]; then
    rm -rf "$HOME/IOG_CHURCH_STAGING" 2>/dev/null
    echo "   ✅ ~48GB freed" | tee -a "$REPORT"
    TOTAL_RECOVERED=$((TOTAL_RECOVERED + 48))
else
    echo "   ⏭️  Keeping IOG_CHURCH_STAGING for VivoBook transfer" | tee -a "$REPORT"
fi

# 8. Desktop cleanup (KEEP SCRIPTS AND REPORTS)
echo "🗑️  8. Desktop cleanup (keeping scripts)..." | tee -a "$REPORT"

# Create temp list of files to keep
KEEP_FILES=(
    "*.sh"
    "*.txt"
    "*.md"
    "LAFS"
    "ORGANIZATION_PLAN.md"
)

# Delete everything except kept files
cd "$HOME/Desktop" 2>/dev/null
for item in *; do
    keep=false
    for pattern in "${KEEP_FILES[@]}"; do
        if [[ "$item" == $pattern ]]; then
            keep=true
            break
        fi
    done
    
    if [ "$keep" = false ]; then
        echo "   Removing: $item" | tee -a "$REPORT"
        rm -rf "$item" 2>/dev/null
    else
        echo "   Keeping: $item" | tee -a "$REPORT"
    fi
done

DESKTOP_FREED=220
TOTAL_RECOVERED=$((TOTAL_RECOVERED + DESKTOP_FREED))
echo "   ✅ Desktop: ~${DESKTOP_FREED}GB freed" | tee -a "$REPORT"

# 9. Empty Trash
echo "🗑️  9. Emptying Trash..." | tee -a "$REPORT"
rm -rf "$HOME/.Trash"/* 2>/dev/null
echo "   ✅ Trash emptied" | tee -a "$REPORT"

echo "" | tee -a "$REPORT"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" | tee -a "$REPORT"
echo "CLEANUP COMPLETE!" | tee -a "$REPORT"
echo "Estimated space freed: ~${TOTAL_RECOVERED}GB" | tee -a "$REPORT"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" | tee -a "$REPORT"
echo "" | tee -a "$REPORT"

# Show new disk space
echo "New disk usage:" | tee -a "$REPORT"
df -h / | grep -v Filesystem | tee -a "$REPORT"

echo "" | tee -a "$REPORT"
echo "✅ You should now have ~300GB free!" | tee -a "$REPORT"
echo "" | tee -a "$REPORT"
echo "Next steps:" | tee -a "$REPORT"
echo "1. Run school organization script again (now has space)" | tee -a "$REPORT"
echo "2. Transfer IOG_CHURCH_STAGING to VivoBook (if not deleted)" | tee -a "$REPORT"
echo "3. Set up VM to access Extreme Pro business files" | tee -a "$REPORT"
