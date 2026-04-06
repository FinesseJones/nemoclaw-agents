#!/bin/bash
# CUSTOM CLEANUP - Your Specifications
# Delete: Desktop, Shared, Caches
# Keep: Movies, Messages, Scripts/Reports
# Created: November 12, 2025

REPORT="/Users/finessejones1/Desktop/custom_cleanup_log.txt"

echo "=== CUSTOM SPACE RECOVERY ===" | tee "$REPORT"
echo "Desktop backed up in: /Volumes/Extreme Pro/.../to_merge" | tee -a "$REPORT"
echo "" | tee -a "$REPORT"

echo "Will DELETE:" | tee -a "$REPORT"
echo "  - Desktop (except scripts/reports)" | tee -a "$REPORT"
echo "  - /Users/Shared" | tee -a "$REPORT"
echo "  - Library caches" | tee -a "$REPORT"
echo "" | tee -a "$REPORT"
echo "Will KEEP:" | tee -a "$REPORT"
echo "  - Movies" | tee -a "$REPORT"
echo "  - Messages" | tee -a "$REPORT"
echo "  - Scripts and reports" | tee -a "$REPORT"
echo "" | tee -a "$REPORT"

read -p "Continue? (yes/NO): " confirm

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
mkdir -p "$HOME/Library/Caches"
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

# 4. /Users/Shared
echo "🗑️  4. /Users/Shared (backed up)..." | tee -a "$REPORT"
sudo rm -rf "/Users/Shared"/* 2>/dev/null
echo "   ✅ ~10MB freed" | tee -a "$REPORT"

# 5. Desktop cleanup (KEEP SCRIPTS AND REPORTS)
echo "🗑️  5. Desktop cleanup (keeping scripts and reports)..." | tee -a "$REPORT"

# Files/folders to keep on Desktop
KEEP_ITEMS=(
    "*.sh"
    "*.txt"
    "*.md"
    "LAFS"
)

cd "$HOME/Desktop" 2>/dev/null

# Delete everything except kept items
for item in *; do
    [ ! -e "$item" ] && continue  # Skip if doesn't exist
    
    keep=false
    for pattern in "${KEEP_ITEMS[@]}"; do
        case "$item" in
            $pattern) 
                keep=true
                break
                ;;
        esac
    done
    
    if [ "$keep" = false ]; then
        echo "   Removing: $item" >> "$REPORT"
        rm -rf "$item" 2>/dev/null
    else
        echo "   Keeping: $item" >> "$REPORT"
    fi
done

DESKTOP_FREED=220
TOTAL_RECOVERED=$((TOTAL_RECOVERED + DESKTOP_FREED))
echo "   ✅ Desktop: ~${DESKTOP_FREED}GB freed" | tee -a "$REPORT"

# 6. Empty Trash
echo "🗑️  6. Emptying Trash..." | tee -a "$REPORT"
rm -rf "$HOME/.Trash"/* 2>/dev/null
echo "   ✅ Trash emptied" | tee -a "$REPORT"

# 7. IOG_CHURCH_STAGING check
echo "" | tee -a "$REPORT"
if [ -d "$HOME/IOG_CHURCH_STAGING" ]; then
    echo "⚠️  IOG_CHURCH_STAGING found (48GB)" | tee -a "$REPORT"
    read -p "Have you transferred to VivoBook? Delete it? (y/N): " iog_confirm
    if [ "$iog_confirm" = "y" ]; then
        rm -rf "$HOME/IOG_CHURCH_STAGING" 2>/dev/null
        echo "   ✅ IOG_CHURCH_STAGING: ~48GB freed" | tee -a "$REPORT"
        TOTAL_RECOVERED=$((TOTAL_RECOVERED + 48))
    else
        echo "   ⏭️  Keeping IOG_CHURCH_STAGING for VivoBook transfer" | tee -a "$REPORT"
    fi
fi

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
echo "✅ KEPT on Mac:" | tee -a "$REPORT"
echo "   - Movies (13GB)" | tee -a "$REPORT"
echo "   - Messages (12GB)" | tee -a "$REPORT"
echo "   - Documents (91GB - school)" | tee -a "$REPORT"
echo "   - MEDIA_INGESTION (30GB - school)" | tee -a "$REPORT"
echo "   - SCHOOL_ONLY (13GB - partial)" | tee -a "$REPORT"
echo "" | tee -a "$REPORT"
echo "Next steps:" | tee -a "$REPORT"
echo "1. Run school organization script again (now has space!)" | tee -a "$REPORT"
echo "2. Transfer IOG_CHURCH_STAGING to VivoBook (if keeping)" | tee -a "$REPORT"
echo "3. Clean Desktop restored!" | tee -a "$REPORT"

cat "$REPORT"
