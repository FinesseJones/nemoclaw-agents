#!/usr/bin/env bash
set -euo pipefail

# ============================================================================
# COMPREHENSIVE PROJECT DISCOVERY SCRIPT
# Compatible with macOS default bash (3.2+)
# Runs completely autonomously and saves all results to files
# ============================================================================

TIMESTAMP=$(date +%Y%m%d_%H%M%S)
OUTPUT_DIR="/Volumes/FinesseJones1 External/Projects/Project Developer"
REPORT_FILE="${OUTPUT_DIR}/PROJECT_INVENTORY_${TIMESTAMP}.md"
CSV_FILE="${OUTPUT_DIR}/PROJECT_INVENTORY_${TIMESTAMP}.csv"
LOG_FILE="${OUTPUT_DIR}/scan_log_${TIMESTAMP}.txt"
TEMP_TYPES="${OUTPUT_DIR}/.temp_types_${TIMESTAMP}.txt"

# Redirect all output to log file
exec > >(tee -a "$LOG_FILE") 2>&1

echo "========================================================================"
echo "PROJECT DISCOVERY SCAN"
echo "Started: $(date)"
echo "========================================================================"
echo ""

# ============================================================================
# Configuration
# ============================================================================

# Directories to scan
SCAN_DIRS=(
    "$HOME/Documents"
    "$HOME/Desktop"
    "$HOME/Downloads"
    "/Volumes/FinesseJones1 External/Projects"
)

# Directories to skip
SKIP_PATTERNS=(
    "node_modules"
    ".git"
    "__pycache__"
    "venv"
    ".venv"
    "dist"
    "build"
    ".next"
    "target"
    "vendor"
    "Containers"
    ".tools"
    "Library"
    "Cache"
    "tmp"
    "TemporaryItems"
    ".Trash"
    "pnpm"
)

# ============================================================================
# Helper Functions
# ============================================================================

should_skip() {
    local path="$1"
    for pattern in "${SKIP_PATTERNS[@]}"; do
        if [[ "$path" == *"/$pattern"* ]] || [[ "$path" == *"/$pattern" ]]; then
            return 0
        fi
    done
    return 1
}

detect_project_type() {
    local dir="$1"
    local types=()
    
    [[ -f "$dir/package.json" ]] && types+=("Node.js")
    [[ -f "$dir/requirements.txt" ]] && types+=("Python")
    [[ -f "$dir/Pipfile" ]] && types+=("Python-Pipenv")
    [[ -f "$dir/pyproject.toml" ]] && types+=("Python-Poetry")
    [[ -f "$dir/Cargo.toml" ]] && types+=("Rust")
    [[ -f "$dir/go.mod" ]] && types+=("Go")
    [[ -f "$dir/Gemfile" ]] && types+=("Ruby")
    [[ -f "$dir/composer.json" ]] && types+=("PHP")
    [[ -f "$dir/pom.xml" ]] && types+=("Java-Maven")
    [[ -f "$dir/build.gradle" ]] && types+=("Java-Gradle")
    [[ -f "$dir/docker-compose.yml" ]] || [[ -f "$dir/docker-compose.yaml" ]] && types+=("Docker-Compose")
    
    if [[ ${#types[@]} -eq 0 ]]; then
        echo "Unknown"
    else
        (IFS="|"; echo "${types[*]}")
    fi
}

extract_ports() {
    local dir="$1"
    local ports=""
    
    # Files to check for port numbers
    local check_files=(
        "package.json"
        "docker-compose.yml"
        "docker-compose.yaml"
        ".env"
        ".env.local"
        ".env.development"
        "config.yaml"
        "config.yml"
        "config.json"
        "manage.py"
        "app.py"
        "main.py"
        "server.py"
        "run.py"
        "run_ui.py"
    )
    
    for file in "${check_files[@]}"; do
        if [[ -f "$dir/$file" ]]; then
            # Extract ports using grep, filter to valid range, sort unique
            local file_ports=$(grep -Eho '[0-9]{4,5}' "$dir/$file" 2>/dev/null | \
                awk '$1 >= 1000 && $1 <= 65535' | sort -nu | tr '\n' '|' | sed 's/|$//')
            
            if [[ -n "$file_ports" ]]; then
                if [[ -z "$ports" ]]; then
                    ports="$file_ports"
                else
                    # Merge and deduplicate
                    ports="${ports}|${file_ports}"
                fi
            fi
        fi
    done
    
    # Deduplicate final ports
    if [[ -n "$ports" ]]; then
        ports=$(echo "$ports" | tr '|' '\n' | sort -nu | tr '\n' '|' | sed 's/|$//')
    fi
    
    if [[ -z "$ports" ]]; then
        echo "none"
    else
        echo "$ports"
    fi
}

get_framework_info() {
    local dir="$1"
    local info=""
    
    if [[ -f "$dir/package.json" ]]; then
        if grep -q '"next"' "$dir/package.json" 2>/dev/null; then
            info="Next.js"
        elif grep -q '"vite"' "$dir/package.json" 2>/dev/null; then
            info="Vite"
        elif grep -q '"react-scripts"' "$dir/package.json" 2>/dev/null; then
            info="Create-React-App"
        elif grep -q '"vue"' "$dir/package.json" 2>/dev/null; then
            info="Vue"
        elif grep -q '"@angular' "$dir/package.json" 2>/dev/null; then
            info="Angular"
        elif grep -q '"express"' "$dir/package.json" 2>/dev/null; then
            info="Express"
        fi
    fi
    
    echo "$info"
}

# ============================================================================
# Initialize Reports
# ============================================================================

cat > "$REPORT_FILE" << 'EOF'
# 📁 Development Projects Inventory

**Scan Date:** $(date)

---

## 📊 Quick Stats

Will be updated at end of scan...

---

## 📋 All Projects

EOF

echo "Project Name,Full Path,Type,Framework,Ports,Size (MB),Last Modified" > "$CSV_FILE"
touch "$TEMP_TYPES"

# ============================================================================
# Main Scan Loop
# ============================================================================

echo "🔍 Starting comprehensive scan..."
echo ""

total_projects=0
projects_with_ports=0

for scan_dir in "${SCAN_DIRS[@]}"; do
    if [[ ! -d "$scan_dir" ]]; then
        echo "⚠️  Skipping (not found): $scan_dir"
        continue
    fi
    
    echo "📁 Scanning: $scan_dir"
    
    # Use find with maxdepth to control recursion
    while IFS= read -r project_file; do
        project_dir=$(dirname "$project_file")
        
        # Skip if we should skip this directory
        if should_skip "$project_dir"; then
            continue
        fi
        
        # Skip if we've already processed this directory
        if grep -Fq "\"$project_dir\"" "$CSV_FILE" 2>/dev/null; then
            continue
        fi
        
        # Get project info
        project_name=$(basename "$project_dir")
        project_type=$(detect_project_type "$project_dir")
        ports=$(extract_ports "$project_dir")
        framework=$(get_framework_info "$project_dir")
        
        # Get size and last modified
        if [[ -d "$project_dir" ]]; then
            size_mb=$(du -sm "$project_dir" 2>/dev/null | cut -f1 || echo "0")
            last_modified=$(stat -f "%Sm" -t "%Y-%m-%d %H:%M" "$project_dir" 2>/dev/null || echo "unknown")
        else
            size_mb="0"
            last_modified="unknown"
        fi
        
        # Count projects
        total_projects=$((total_projects + 1))
        
        # Track types (write to temp file instead of associative array)
        echo "$project_type" >> "$TEMP_TYPES"
        
        # Count projects with ports
        if [[ "$ports" != "none" ]]; then
            projects_with_ports=$((projects_with_ports + 1))
        fi
        
        # Write to markdown
        cat >> "$REPORT_FILE" << PROJEOF

### $project_name

- **Path:** \`$project_dir\`
- **Type:** $project_type
$(if [[ -n "$framework" ]]; then echo "- **Framework:** $framework"; fi)
- **Ports:** $ports
- **Size:** ${size_mb} MB
- **Last Modified:** $last_modified

PROJEOF
        
        # Write to CSV
        echo "\"$project_name\",\"$project_dir\",\"$project_type\",\"$framework\",\"$ports\",\"$size_mb\",\"$last_modified\"" >> "$CSV_FILE"
        
        # Progress indicator
        if (( total_projects % 5 == 0 )); then
            echo "  ... found $total_projects projects so far"
        fi
        
    done < <(find "$scan_dir" -maxdepth 4 -type f \( \
        -name "package.json" -o \
        -name "docker-compose.yml" -o \
        -name "docker-compose.yaml" -o \
        -name "requirements.txt" -o \
        -name "pyproject.toml" -o \
        -name "Cargo.toml" -o \
        -name "go.mod" \
        \) 2>/dev/null || true)
    
    echo "  ✅ Completed: $scan_dir"
    echo ""
done

# ============================================================================
# Generate Summary Statistics
# ============================================================================

echo ""
echo "📊 Generating summary statistics..."

# Count unique project types from temp file
type_summary=$(cat "$TEMP_TYPES" | tr '|' '\n' | sort | uniq -c | awk '{print "- **" $2 ":** " $1 " projects"}')
unique_types=$(cat "$TEMP_TYPES" | tr '|' '\n' | sort -u | wc -l | tr -d ' ')

# Update report with stats
cat > "${REPORT_FILE}.tmp" << EOF
# 📁 Development Projects Inventory

**Scan Date:** $(date)

---

## 📊 Quick Stats

- **Total Projects:** $total_projects
- **Projects with Ports:** $projects_with_ports
- **Unique Project Types:** $unique_types

## 📈 Projects by Type

$type_summary

---

## 📋 All Projects

EOF

# Append the projects section
tail -n +10 "$REPORT_FILE" >> "${REPORT_FILE}.tmp"
mv "${REPORT_FILE}.tmp" "$REPORT_FILE"

# ============================================================================
# Generate Port Index
# ============================================================================

cat >> "$REPORT_FILE" << 'EOF'

---

## 🎯 Projects by Port

EOF

# Group projects by port
while IFS=',' read -r name path type framework ports size modified; do
    # Skip header
    if [[ "$name" == "Project Name" ]]; then
        continue
    fi
    
    # Remove quotes
    name="${name//\"/}"
    ports="${ports//\"/}"
    
    if [[ "$ports" != "none" && -n "$ports" ]]; then
        IFS='|' read -ra port_array <<< "$ports"
        for port in "${port_array[@]}"; do
            echo "- Port **$port**: $name"
        done
    fi
done < "$CSV_FILE" | sort -t: -k2 -n >> "$REPORT_FILE"

# ============================================================================
# Final Summary
# ============================================================================

cat >> "$REPORT_FILE" << EOF

---

## 📈 Scan Summary

- **Total Projects Found:** $total_projects
- **Projects with Detected Ports:** $projects_with_ports
- **Unique Project Types:** $unique_types
- **Report Generated:** $(date)
- **CSV Export:** $(basename "$CSV_FILE")

---

## 🚀 Next Steps

1. Review this report to identify all your projects
2. Check the CSV file for easy sorting and filtering
3. Decide which projects to consolidate into your Project Developer folder
4. Note the ports to avoid conflicts when running multiple projects
5. Prepare for IPFS/Forgejo/ZeroNet deployment

EOF

# Cleanup
rm -f "$TEMP_TYPES"

echo ""
echo "========================================================================"
echo "SCAN COMPLETE!"
echo "========================================================================"
echo ""
echo "📊 Summary:"
echo "  • Total projects found: $total_projects"
echo "  • Projects with ports: $projects_with_ports"
echo "  • Project types: $unique_types"
echo ""
echo "📄 Reports saved to:"
echo "  • Markdown: $REPORT_FILE"
echo "  • CSV: $CSV_FILE"
echo "  • Log: $LOG_FILE"
echo ""
echo "✅ All done! No timeouts, no token limits - everything is saved."
echo ""
echo "Next: Review the reports and decide which projects to consolidate."
echo ""
echo "========================================================================"
