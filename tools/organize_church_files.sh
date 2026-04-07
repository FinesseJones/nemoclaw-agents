#!/bin/bash
# Church Files Organization Script (REVISED)
# Stage church OPERATIONS/ADMIN files for VivoBook transfer
# Excludes MEDIA_INGESTION (that's for school)
# Created: November 11, 2025

STAGING="/Users/finessejones1/IOG_CHURCH_STAGING"

echo "=== CHURCH FILES ORGANIZATION ==="
echo "Creating staging folder: $STAGING"
echo ""
echo "NOTE: MEDIA_INGESTION stays on Mac (it's school work)"
echo ""

# Create church folder structure
mkdir -p "$STAGING/Admin"
mkdir -p "$STAGING/Archives/Photos"
mkdir -p "$STAGING/Archives/Videos"
mkdir -p "$STAGING/Sermons/Bro_Chartell"
mkdir -p "$STAGING/Sermons/Bro_Patrick"
mkdir -p "$STAGING/Sermons/Bro_Chris"
mkdir -p "$STAGING/Sermons/Bro_Victor"
mkdir -p "$STAGING/Events/Passover2023"
mkdir -p "$STAGING/Events/We_Are_One"
mkdir -p "$STAGING/Graphics"
mkdir -p "$STAGING/Media_Management"
mkdir -p "$STAGING/Scripts"
mkdir -p "$STAGING/ChurchApp"

echo "✅ Folder structure created!"
echo ""
echo "Press Ctrl+C to cancel, or Enter to start moving files..."
read

# Move ChurchApp
echo "Moving ChurchApp..."
if [ -d "/Users/finessejones1/ChurchApp" ]; then
    rsync -av --remove-source-files "/Users/finessejones1/ChurchApp/" "$STAGING/ChurchApp/"
    echo "✅ ChurchApp moved"
fi

# Move Desktop church folders
echo "Moving church folders from Desktop..."

if [ -d "/Users/finessejones1/Desktop/ISRAEL OF GOD JACKSON PICTURES" ]; then
    rsync -av --remove-source-files "/Users/finessejones1/Desktop/ISRAEL OF GOD JACKSON PICTURES/" "$STAGING/Archives/Photos/"
fi

if [ -d "/Users/finessejones1/Desktop/Bro.Chartell;From Dust Thou Art" ]; then
    rsync -av --remove-source-files "/Users/finessejones1/Desktop/Bro.Chartell;From Dust Thou Art/" "$STAGING/Sermons/Bro_Chartell/From_Dust_Thou_Art/"
fi

if [ -d "/Users/finessejones1/Desktop/Charity Bro. Chartell" ]; then
    rsync -av --remove-source-files "/Users/finessejones1/Desktop/Charity Bro. Chartell/" "$STAGING/Sermons/Bro_Chartell/Charity/"
fi

if [ -d "/Users/finessejones1/Desktop/Kingdom Sanctification Bro. Chris" ]; then
    rsync -av --remove-source-files "/Users/finessejones1/Desktop/Kingdom Sanctification Bro. Chris/" "$STAGING/Sermons/Bro_Chris/Kingdom_Sanctification/"
fi

if [ -d "/Users/finessejones1/Desktop/Patrick Passover2023" ]; then
    rsync -av --remove-source-files "/Users/finessejones1/Desktop/Patrick Passover2023/" "$STAGING/Events/Passover2023/"
fi

if [ -d "/Users/finessejones1/Desktop/Walking with God pt.3 Misconceptions Bro. Chris" ]; then
    rsync -av --remove-source-files "/Users/finessejones1/Desktop/Walking with God pt.3 Misconceptions Bro. Chris/" "$STAGING/Sermons/Bro_Chris/Walking_with_God_pt3/"
fi

if [ -d "/Users/finessejones1/Desktop/The Wicked Soul Shall Die; Bro.Chartell" ]; then
    rsync -av --remove-source-files "/Users/finessejones1/Desktop/The Wicked Soul Shall Die; Bro.Chartell/" "$STAGING/Sermons/Bro_Chartell/The_Wicked_Soul/"
fi

if [ -d "/Users/finessejones1/Desktop/The Righteous Soul Shall Live. Bro. Chartell" ]; then
    rsync -av --remove-source-files "/Users/finessejones1/Desktop/The Righteous Soul Shall Live. Bro. Chartell/" "$STAGING/Sermons/Bro_Chartell/The_Righteous_Soul/"
fi

if [ -d "/Users/finessejones1/Desktop/The God of the Old Testament. Bro.Vic" ]; then
    rsync -av --remove-source-files "/Users/finessejones1/Desktop/The God of the Old Testament. Bro.Vic/" "$STAGING/Sermons/Bro_Victor/The_God_of_OT/"
fi

if [ -d "/Users/finessejones1/Desktop/Our Expected End. Bro, Victor" ]; then
    rsync -av --remove-source-files "/Users/finessejones1/Desktop/Our Expected End. Bro, Victor/" "$STAGING/Sermons/Bro_Victor/Our_Expected_End/"
fi

# Move church video files from Desktop
echo "Moving church video files..."
if [ -f "/Users/finessejones1/Desktop/THE ISRAEL OF GOD, JACKSON ELDERS.mp4" ]; then
    rsync -av --remove-source-files "/Users/finessejones1/Desktop/THE ISRAEL OF GOD, JACKSON ELDERS.mp4" "$STAGING/Archives/Videos/"
fi

# Move MMData (church media management)
echo "Moving MMData..."
if [ -d "/Users/finessejones1/MMData" ]; then
    rsync -av --remove-source-files "/Users/finessejones1/MMData/" "$STAGING/Media_Management/"
    echo "✅ MMData moved"
fi

# Move My Drive church folders
echo "Moving church content from My Drive..."
if [ -d "/Users/finessejones1/My Drive/IOG JACKSON GRAPHICS MEDIA" ]; then
    rsync -av --remove-source-files "/Users/finessejones1/My Drive/IOG JACKSON GRAPHICS MEDIA/" "$STAGING/Graphics/"
fi

if [ -d "/Users/finessejones1/My Drive/IOG JACKSON PHOTOS VIDEOS" ]; then
    rsync -av --remove-source-files "/Users/finessejones1/My Drive/IOG JACKSON PHOTOS VIDEOS/" "$STAGING/Archives/"
fi

if [ -d "/Users/finessejones1/My Drive/Bro. Chartell- Media- Israel Of God-Jackson" ]; then
    rsync -av --remove-source-files "/Users/finessejones1/My Drive/Bro. Chartell- Media- Israel Of God-Jackson/" "$STAGING/Sermons/Bro_Chartell/Media/"
fi

if [ -d "/Users/finessejones1/My Drive/Bro. Patrick- Israel Of God-Jackson-Ms." ]; then
    rsync -av --remove-source-files "/Users/finessejones1/My Drive/Bro. Patrick- Israel Of God-Jackson-Ms./" "$STAGING/Sermons/Bro_Patrick/"
fi

# Move admin documents
echo "Moving admin files..."
if [ -f "/Users/finessejones1/Israel_of_God_Visitor_Form_Updated.docx" ]; then
    rsync -av --remove-source-files "/Users/finessejones1/Israel_of_God_Visitor_Form_Updated.docx" "$STAGING/Admin/"
fi

# Move scripts
echo "Moving church scripts..."
if [ -f "/Users/finessejones1/Desktop/iog_media_workbook.py" ]; then
    rsync -av --remove-source-files "/Users/finessejones1/Desktop/iog_media_workbook.py" "$STAGING/Scripts/"
fi

# Move We Are One agenda files
echo "Moving We Are One event files..."
rsync -av --remove-source-files "/Users/finessejones1/We Are One Agenda"* "$STAGING/Events/We_Are_One/" 2>/dev/null

# Move any other church videos from Desktop (excluding school work)
echo "Moving additional church archive videos..."
find "/Users/finessejones1/Desktop" -maxdepth 1 -name "*Israel*" -type f -exec rsync -av --remove-source-files {} "$STAGING/Archives/Videos/" \; 2>/dev/null

echo ""
echo "=== CHURCH FILES ORGANIZED ==="
echo "All church operational files staged at: $STAGING"
echo ""
echo "Next steps:"
echo "1. Review the organized files in $STAGING"
echo "2. Transfer entire $STAGING folder to your VivoBook"
echo "3. On VivoBook: mv ~/IOG_CHURCH_STAGING ~/IOG_CHURCH"
echo ""
echo "NOTE: MEDIA_INGESTION stayed on Mac (it's your school work)"
