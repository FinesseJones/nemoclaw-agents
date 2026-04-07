#!/bin/bash
# Final Cleanup - Remove empty source folders
# School files successfully moved to SCHOOL_ONLY
# Created: November 12, 2025

echo "=== FINAL CLEANUP: Remove Empty Folders ==="
echo ""

# Remove empty Documents/LAFS
if [ -d "/Users/finessejones1/Documents/LAFS" ]; then
    echo "Removing empty: Documents/LAFS"
    rm -rf "/Users/finessejones1/Documents/LAFS"
fi

# Remove empty MEDIA_INGESTION
if [ -d "/Users/finessejones1/MEDIA_INGESTION" ]; then
    echo "Removing empty: MEDIA_INGESTION"
    rm -rf "/Users/finessejones1/MEDIA_INGESTION"
fi

# Remove empty DaVinci Resolve Media
if [ -d "/Users/finessejones1/DaVinci Resolve Media" ]; then
    echo "Removing empty: DaVinci Resolve Media"
    rm -rf "/Users/finessejones1/DaVinci Resolve Media"
fi

echo ""
echo "✅ Cleanup complete!"
echo ""
echo "Current disk usage:"
df -h / | grep -v Filesystem
