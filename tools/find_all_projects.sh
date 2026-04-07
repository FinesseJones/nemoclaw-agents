#!/usr/bin/env bash
set -euo pipefail

# Project Discovery Script
# Finds all development projects and their configured localhost ports

OUTPUT_FILE="/Volumes/FinesseJones1 External/Projects/Project Developer/projects_inventory.txt"
CSV_FILE="/Volumes/FinesseJones1 External/Projects/Project Developer/projects_inventory.csv"

echo "🔍 Scanning for development projects across all drives..."
echo "This may take several minutes..."
echo ""

# Create/clear output files
cat > "$OUTPUT_FILE" << 'HEADER'
================================================================================
PROJECT INVENTORY - Development Projects & Localhost Ports
================================================================================
Scan Date: $(date)
================================================================================

HEADER

echo "Project Path,Project Type,Port(s),Config Files" > "$CSV_FILE"

# ============================================================================
# Helper Functions
# ============================================================================

detect_project_type() {
    local dir="$1"
    local types=()
    
    [[ -f "$dir/package.json" ]] && types+=("Node.js")
    [[ -f "$dir/requirements.txt" ]] && types+=("Python")
    [[ -f "$dir/Pipfile" ]] && types+=("Python/Pipenv")
    [[ -f "$dir/pyproject.toml" ]] && types+=("Python/Poetry")
    [[ -f "$dir/Gemfile" ]] && types+=("Ruby")
    [[ -f "$dir/Cargo.toml" ]] && types+=("Rust")
    [[ -f "$dir/go.mod" ]] && types+=("Go")
    [[ -f "$dir/composer.json" ]] && types+=("PHP")
    [[ -f "$dir/pom.xml" ]] && types+=("Java/Maven")
    [[ -f "$dir/build.gradle" ]] && types+=("Java/Gradle")
    [[ -f "$dir/Dockerfile" ]] && types+=("Docker")
    [[ -f "$dir/docker-compose.yml" || -f "$dir/docker-compose.yaml" ]] && types+=("Docker Compose")
    [[ -f "$dir/.env" ]] && types+=("Has .env")
    [[ -f "$dir/config.yaml" || -f "$dir/config.yml" ]] && types+=("Has config")
    
    if [[ ${#types[@]} -eq 0 ]]; then
        echo "Unknown"
    else
        printf '%s, ' "${types[@]}" | sed 's/, $//'
    fi
}

find_ports() {
    local dir="$1"
    local ports=()
    
    # Common port patterns to search for
    # Search in various config files
    local search_files=(
        "package.json"
        "docker-compose.yml"
        "docker-compose.yaml"
        ".env"
        "config.yaml"
        "config.yml"
        "config.json"
        "*.config.js"
        "vite.config.*"
        "next.config.*"
        "nuxt.config.*"
        "webpack.config.*"
        "gulpfile.js"
        "Gruntfile.js"
        "manage.py"
        "settings.py"
        "app.py"
        "server.py"
        "main.py"
        "run.py"
        "run_ui.py"
        "*.toml"
        "Makefile"
    )
    
    # Search for port patterns
    for pattern in "${search_files[@]}"; do
        while IFS= read -r file; do
            [[ -f "$file" ]] || continue
            
            # Look for various port patterns
            grep -Eho '(PORT|port|Port)["\s:=]*[0-9]{4,5}' "$file" 2>/dev/null | \
                grep -Eo '[0-9]{4,5}' | while read -r port; do
                    [[ ! " ${ports[@]} " =~ " ${port} " ]] && ports+=("$port")
                done
            
            grep -Eho 'localhost:[0-9]{4,5}' "$file" 2>/dev/null | \
                grep -Eo '[0-9]{4,5}' | while read -r port; do
                    [[ ! " ${ports[@]} " =~ " ${port} " ]] && ports+=("$port")
                done
            
            grep -Eho '127\.0\.0\.1:[0-9]{4,5}' "$file" 2>/dev/null | \
                grep -Eo '[0-9]{4,5}' | while read -r port; do
                    [[ ! " ${ports[@]} " =~ " ${port} " ]] && ports+=("$port")
                done
            
            grep -Eho '"[0-9]{4,5}"' "$file" 2>/dev/null | \
                grep -Eo '[0-9]{4,5}' | while read -r port; do
                    if [[ $port -ge 3000 && $port -le 9999 ]]; then
                        [[ ! " ${ports[@]} " =~ " ${port} " ]] && ports+=("$port")
                    fi
                done
        done < <(find "$dir" -maxdepth 2 -name "$pattern" 2>/dev/null)
    done
    
    if [[ ${#ports[@]} -eq 0 ]]; then
        echo "None found"
    else
        printf '%s, ' "${ports[@]}" | sed 's/, $//' | sort -u
    fi
}

scan_directory() {
    local base_path="$1"
    local drive_name="$2"
    
    echo "" | tee -a "$OUTPUT_FILE"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" | tee -a "$OUTPUT_FILE"
    echo "Scanning: $drive_name" | tee -a "$OUTPUT_FILE"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" | tee -a "$OUTPUT_FILE"
    
    if [[ ! -d "$base_path" ]]; then
        echo "⚠️  Directory not found: $base_path" | tee -a "$OUTPUT_FILE"
        return
    fi
    
    local count=0
    
    # Look for project indicators
    while IFS= read -r -d '' project_dir; do
        project_dir=$(dirname "$project_dir")
        
        # Skip node_modules, .git, venv, etc.
        if echo "$project_dir" | grep -Eq '/(node_modules|\.git|venv|__pycache__|\.venv|dist|build)/'; then
            continue
        fi
        
        # Get relative path
        local rel_path="${project_dir#$base_path/}"
        
        # Detect project type
        local proj_type=$(detect_project_type "$project_dir")
        
        # Find ports
        local ports=$(find_ports "$project_dir")
        
        # Find config files
        local configs=$(find "$project_dir" -maxdepth 2 \( \
            -name "package.json" -o \
            -name "docker-compose.yml" -o \
            -name "docker-compose.yaml" -o \
            -name ".env" -o \
            -name "config.yaml" -o \
            -name "config.yml" -o \
            -name "requirements.txt" -o \
            -name "Pipfile" -o \
            -name "pyproject.toml" \
            \) 2>/dev/null | wc -l | tr -d ' ')
        
        echo "" | tee -a "$OUTPUT_FILE"
        echo "Project: $rel_path" | tee -a "$OUTPUT_FILE"
        echo "  Full Path: $project_dir" | tee -a "$OUTPUT_FILE"
        echo "  Type: $proj_type" | tee -a "$OUTPUT_FILE"
        echo "  Port(s): $ports" | tee -a "$OUTPUT_FILE"
        echo "  Config Files: $configs found" | tee -a "$OUTPUT_FILE"
        
        # Add to CSV
        echo "\"$project_dir\",\"$proj_type\",\"$ports\",\"$configs\"" >> "$CSV_FILE"
        
        ((count++))
    done < <(find "$base_path" -maxdepth 4 \( \
        -name "package.json" -o \
        -name "docker-compose.yml" -o \
        -name "docker-compose.yaml" -o \
        -name "requirements.txt" -o \
        -name "Pipfile" -o \
        -name "pyproject.toml" -o \
        -name "Cargo.toml" -o \
        -name "go.mod" -o \
        -name "Gemfile" -o \
        -name "pom.xml" \
        \) -print0 2>/dev/null)
    
    echo "" | tee -a "$OUTPUT_FILE"
    echo "Found $count projects in $drive_name" | tee -a "$OUTPUT_FILE"
}

# ============================================================================
# Main Scan
# ============================================================================

# Scan local home directory projects
scan_directory "$HOME/Projects" "Local ~/Projects" 2>/dev/null || true
scan_directory "$HOME/Developer" "Local ~/Developer" 2>/dev/null || true
scan_directory "$HOME/Documents" "Local ~/Documents" 2>/dev/null || true
scan_directory "$HOME/Desktop" "Local ~/Desktop" 2>/dev/null || true

# Scan external drives
scan_directory "/Volumes/FinesseJones1 External/Projects" "FinesseJones1 External - Projects"
scan_directory "/Volumes/FinesseJones1 External" "FinesseJones1 External - Root"
scan_directory "/Volumes/FinesseJones1" "FinesseJones1 - Root"

# ============================================================================
# Summary
# ============================================================================

echo "" | tee -a "$OUTPUT_FILE"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" | tee -a "$OUTPUT_FILE"
echo "SCAN COMPLETE" | tee -a "$OUTPUT_FILE"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" | tee -a "$OUTPUT_FILE"
echo "" | tee -a "$OUTPUT_FILE"
echo "📊 Results saved to:" | tee -a "$OUTPUT_FILE"
echo "   Text: $OUTPUT_FILE" | tee -a "$OUTPUT_FILE"
echo "   CSV:  $CSV_FILE" | tee -a "$OUTPUT_FILE"
echo "" | tee -a "$OUTPUT_FILE"

# Count total projects
total_projects=$(grep -c "^Project:" "$OUTPUT_FILE" || echo "0")
echo "Total projects found: $total_projects" | tee -a "$OUTPUT_FILE"

# Show common ports
echo "" | tee -a "$OUTPUT_FILE"
echo "Common ports detected:" | tee -a "$OUTPUT_FILE"
grep -Eho '[0-9]{4,5}' "$OUTPUT_FILE" | sort | uniq -c | sort -rn | head -20 | tee -a "$OUTPUT_FILE"

echo ""
echo "✅ Done! Open the files above to review all projects."
