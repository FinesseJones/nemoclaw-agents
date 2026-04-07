#!/bin/bash
# Organize School Files on MacBook
# Keep everything school-related in one clean structure
# Created: November 11, 2025

SCHOOL="/Users/finessejones1/SCHOOL_ONLY"

echo "=== ORGANIZING SCHOOL FILES ==="
echo "Creating structure: $SCHOOL"
echo ""

# Create school folder structure
mkdir -p "$SCHOOL/LAFS"
mkdir -p "$SCHOOL/Media_Projects"
mkdir -p "$SCHOOL/DaVinci_Projects"
mkdir -p "$SCHOOL/Coursework"
mkdir -p "$SCHOOL/Resources"

echo "✅ Folder structure created!"
echo ""
echo "Moving school files..."

# Move LAFS (main film school work)
if [ -d "/Users/finessejones1/Documents/LAFS" ]; then
    echo "Moving LAFS coursework..."
    rsync -av --remove-source-files "/Users/finessejones1/Documents/LAFS/" "$SCHOOL/LAFS/"
    echo "✅ LAFS moved"
fi

# Move MEDIA_INGESTION (your active school projects)
if [ -d "/Users/finessejones1/MEDIA_INGESTION" ]; then
    echo "Moving MEDIA_INGESTION..."
    rsync -av --remove-source-files "/Users/finessejones1/MEDIA_INGESTION/" "$SCHOOL/Media_Projects/"
    echo "✅ MEDIA_INGESTION moved"
fi

# Move any DaVinci Resolve Media on Desktop
if [ -d "/Users/finessejones1/DaVinci Resolve Media" ]; then
    echo "Moving DaVinci Resolve Media..."
    rsync -av --remove-source-files "/Users/finessejones1/DaVinci Resolve Media/" "$SCHOOL/DaVinci_Projects/"
    echo "✅ DaVinci Media moved"
fi

# Move school-related documents from Desktop
if [ -f "/Users/finessejones1/Desktop/Statics.pptx" ]; then
    mv "/Users/finessejones1/Desktop/Statics.pptx" "$SCHOOL/Coursework/" 2>/dev/null
fi

if [ -f "/Users/finessejones1/Desktop/Script Breakdown Sheets"* ]; then
    mv "/Users/finessejones1/Desktop/Script Breakdown Sheets"* "$SCHOOL/Coursework/" 2>/dev/null
fi

if [ -f "/Users/finessejones1/Chronological Course Order by Month.docx" ]; then
    mv "/Users/finessejones1/Chronological Course Order by Month.docx" "$SCHOOL/Resources/" 2>/dev/null
fi

echo ""
echo "=== SCHOOL ORGANIZATION COMPLETE ==="
echo "All school files at: $SCHOOL"
echo ""
echo "Structure:"
echo "  📁 SCHOOL_ONLY/"
echo "     ├── LAFS/              (film school coursework)"
echo "     ├── Media_Projects/    (MEDIA_INGESTION - your active projects)"
echo "     ├── DaVinci_Projects/  (editing work)"
echo "     ├── Coursework/        (assignments, presentations)"
echo "     └── Resources/         (references, planning)"
echo ""
echo "Note: A023 external drive remains your school media storage"
