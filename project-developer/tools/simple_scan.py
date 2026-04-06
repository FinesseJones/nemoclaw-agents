#!/usr/bin/env python3
"""
Simple Project Scanner - Finds development projects and their ports
Handles ADHD-friendly output with clear structure
"""

import os
import json
import re
from pathlib import Path

# Config
PROJECTS_DIR = Path("/Volumes/FinesseJones1 External/Projects")
OUTPUT_MD = PROJECTS_DIR / "Project Developer" / "PROJECT_INVENTORY.md"
OUTPUT_CSV = PROJECTS_DIR / "Project Developer" / "PROJECT_INVENTORY.csv"

# Skip these directories
SKIP_DIRS = {
    'node_modules', '.git', '__pycache__', 'venv', '.venv', 
    'dist', 'build', '.next', 'target', 'vendor', 'Containers',
    '.tools', 'Library', 'Cache', 'tmp', 'TemporaryItems'
}

def extract_ports(text):
    """Extract port numbers from text"""
    ports = set()
    # Match PORT=5000, port: 3000, localhost:8080, etc.
    patterns = [
        r'(?:PORT|port)["\s:=]+(\d{4,5})',
        r'localhost:(\d{4,5})',
        r'127\.0\.0\.1:(\d{4,5})',
        r'0\.0\.0\.0:(\d{4,5})',
    ]
    for pattern in patterns:
        for match in re.finditer(pattern, text):
            try:
                port = int(match.group(1))
                if 1000 <= port <= 65535:
                    ports.add(port)
            except:
                pass
    return sorted(ports)

def scan_project(path):
    """Scan a single project directory"""
    info = {
        'path': str(path),
        'name': path.name,
        'type': [],
        'ports': [],
        'notes': []
    }
    
    try:
        # Detect project type
        if (path / 'package.json').exists():
            info['type'].append('Node.js')
            try:
                with open(path / 'package.json') as f:
                    pkg = json.load(f)
                    # Check for framework
                    deps = {**pkg.get('dependencies', {}), **pkg.get('devDependencies', {})}
                    if 'next' in deps:
                        info['notes'].append('Next.js')
                    elif 'vite' in deps:
                        info['notes'].append('Vite')
                    elif 'react' in deps:
                        info['notes'].append('React')
                    elif 'vue' in deps:
                        info['notes'].append('Vue')
                    
                    # Extract ports from scripts
                    for script in pkg.get('scripts', {}).values():
                        info['ports'].extend(extract_ports(str(script)))
            except:
                pass
        
        if (path / 'requirements.txt').exists() or (path / 'pyproject.toml').exists():
            info['type'].append('Python')
        
        if (path / 'Cargo.toml').exists():
            info['type'].append('Rust')
        
        if (path / 'go.mod').exists():
            info['type'].append('Go')
        
        if (path / 'docker-compose.yml').exists() or (path / 'docker-compose.yaml').exists():
            info['type'].append('Docker')
            # Read docker-compose for ports
            for f in ['docker-compose.yml', 'docker-compose.yaml']:
                dc_path = path / f
                if dc_path.exists():
                    try:
                        with open(dc_path) as dcf:
                            content = dcf.read()
                            info['ports'].extend(extract_ports(content))
                    except:
                        pass
        
        # Check .env files
        for env_file in ['.env', '.env.local', '.env.development']:
            env_path = path / env_file
            if env_path.exists():
                try:
                    with open(env_path) as f:
                        info['ports'].extend(extract_ports(f.read()))
                except:
                    pass
        
        # Check common Python run files
        for pyfile in ['manage.py', 'app.py', 'main.py', 'run.py', 'run_ui.py']:
            if (path / pyfile).exists():
                try:
                    with open(path / pyfile) as f:
                        info['ports'].extend(extract_ports(f.read()))
                except:
                    pass
        
        # Remove duplicates and sort
        info['ports'] = sorted(set(info['ports']))
        
    except Exception as e:
        info['notes'].append(f'Error: {str(e)[:50]}')
    
    return info

def find_projects():
    """Find all project directories"""
    projects = []
    seen_paths = set()
    
    # Manually walk directories to control depth
    def walk_dir(dir_path, depth=0):
        if depth > 3:  # Limit depth
            return
        
        try:
            for item in os.listdir(dir_path):
                if item.startswith('.') or item in SKIP_DIRS:
                    continue
                
                item_path = Path(dir_path) / item
                
                if not item_path.is_dir():
                    continue
                
                # Check if this is a project
                is_project = any([
                    (item_path / 'package.json').exists(),
                    (item_path / 'docker-compose.yml').exists(),
                    (item_path / 'docker-compose.yaml').exists(),
                    (item_path / 'requirements.txt').exists(),
                    (item_path / 'pyproject.toml').exists(),
                    (item_path / 'Cargo.toml').exists(),
                    (item_path / 'go.mod').exists(),
                ])
                
                if is_project and str(item_path) not in seen_paths:
                    seen_paths.add(str(item_path))
                    project_info = scan_project(item_path)
                    if project_info['type']:  # Only add if we detected a type
                        projects.append(project_info)
                        print(f"  Found: {item_path.name}")
                
                # Recurse
                walk_dir(item_path, depth + 1)
        
        except (PermissionError, OSError, TimeoutError):
            pass  # Skip directories we can't read
    
    print(f"🔍 Scanning {PROJECTS_DIR}...")
    walk_dir(PROJECTS_DIR)
    
    return projects

def generate_reports(projects):
    """Generate markdown and CSV reports"""
    
    # Sort projects by name
    projects.sort(key=lambda x: x['name'].lower())
    
    # Markdown
    with open(OUTPUT_MD, 'w') as f:
        f.write("# 📁 Development Projects Inventory\n\n")
        f.write(f"**Total Projects:** {len(projects)}\n\n")
        f.write("---\n\n")
        
        # Group by type
        by_type = {}
        for p in projects:
            for ptype in p['type']:
                if ptype not in by_type:
                    by_type[ptype] = []
                by_type[ptype].append(p)
        
        f.write("## 📊 Summary\n\n")
        for ptype in sorted(by_type.keys()):
            f.write(f"- **{ptype}:** {len(by_type[ptype])} projects\n")
        f.write("\n---\n\n")
        
        f.write("## 📋 All Projects\n\n")
        
        for proj in projects:
            f.write(f"### {proj['name']}\n\n")
            f.write(f"- **Path:** `{proj['path']}`\n")
            f.write(f"- **Type:** {', '.join(proj['type'])}\n")
            
            if proj['ports']:
                ports_str = ', '.join([f"`{p}`" for p in proj['ports']])
                f.write(f"- **Ports:** {ports_str}\n")
            
            if proj['notes']:
                f.write(f"- **Notes:** {', '.join(proj['notes'])}\n")
            
            f.write("\n")
    
    # CSV
    with open(OUTPUT_CSV, 'w') as f:
        f.write("Name,Path,Type,Ports,Notes\n")
        for proj in projects:
            name = proj['name'].replace('"', '""')
            path = str(proj['path']).replace('"', '""')
            types = ' | '.join(proj['type'])
            ports = ' | '.join(map(str, proj['ports'])) if proj['ports'] else 'None'
            notes = ' | '.join(proj['notes']) if proj['notes'] else ''
            f.write(f'"{name}","{path}","{types}","{ports}","{notes}"\n')

def main():
    print("\n" + "="*60)
    print("  PROJECT DISCOVERY TOOL")
    print("="*60 + "\n")
    
    projects = find_projects()
    
    print(f"\n✅ Found {len(projects)} projects\n")
    
    # Show summary
    types = {}
    ports_found = 0
    for p in projects:
        for t in p['type']:
            types[t] = types.get(t, 0) + 1
        if p['ports']:
            ports_found += 1
    
    print("📊 Summary:")
    for ptype, count in sorted(types.items(), key=lambda x: x[1], reverse=True):
        print(f"  • {ptype}: {count}")
    print(f"  • Projects with ports detected: {ports_found}\n")
    
    generate_reports(projects)
    
    print(f"📄 Reports generated:")
    print(f"  • Markdown: {OUTPUT_MD}")
    print(f"  • CSV: {OUTPUT_CSV}\n")
    print("="*60 + "\n")

if __name__ == '__main__':
    main()
