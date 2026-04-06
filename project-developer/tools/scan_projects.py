#!/usr/bin/env python3
"""
Enhanced Project Port Discovery Script
Scans projects and extracts actual port configurations from files
"""

import os
import json
import re
from pathlib import Path
from typing import Dict, List, Set

# Base paths to scan
SCAN_PATHS = [
    "/Volumes/FinesseJones1 External/Projects",
]

# Output
OUTPUT_DIR = Path("/Volumes/FinesseJones1 External/Projects/Project Developer")
OUTPUT_FILE = OUTPUT_DIR / "detailed_projects_inventory.md"
CSV_FILE = OUTPUT_DIR / "detailed_projects_inventory.csv"

def extract_ports_from_text(content: str) -> Set[int]:
    """Extract port numbers from text content"""
    ports = set()
    
    # Pattern 1: PORT=5000, port: 3000, "port": 8080
    for match in re.finditer(r'(?:PORT|port|Port)["\s:=]+(\d{4,5})', content):
        try:
            port = int(match.group(1))
            if 1000 <= port <= 65535:
                ports.add(port)
        except:
            pass
    
    # Pattern 2: localhost:3000, 127.0.0.1:8080
    for match in re.finditer(r'(?:localhost|127\.0\.0\.1|0\.0\.0\.0):(\d{4,5})', content):
        try:
            port = int(match.group(1))
            ports.add(port)
        except:
            pass
    
    # Pattern 3: "3000", '5000' (standalone quoted numbers in common port range)
    for match in re.finditer(r'["\'](\d{4,5})["\']', content):
        try:
            port = int(match.group(1))
            if 3000 <= port <= 9999:  # Common dev port range
                ports.add(port)
        except:
            pass
    
    return ports

def analyze_package_json(file_path: Path) -> Dict:
    """Analyze package.json for ports and scripts"""
    try:
        with open(file_path, 'r', encoding='utf-8') as f:
            data = json.load(f)
        
        ports = set()
        scripts = data.get('scripts', {})
        
        # Check all script values
        for script in scripts.values():
            ports.update(extract_ports_from_text(str(script)))
        
        # Check dev dependencies for common frameworks
        deps = {**data.get('dependencies', {}), **data.get('devDependencies', {})}
        framework = None
        if 'next' in deps:
            framework = 'Next.js'
            ports.add(3000)  # Next.js default
        elif 'vite' in deps:
            framework = 'Vite'
            ports.add(5173)  # Vite default
        elif 'react-scripts' in deps:
            framework = 'Create React App'
            ports.add(3000)
        elif 'vue' in deps:
            framework = 'Vue'
            ports.add(8080)
        elif 'express' in deps:
            framework = 'Express'
        
        return {
            'ports': list(ports),
            'framework': framework,
            'scripts': list(scripts.keys())
        }
    except:
        return {}

def analyze_docker_compose(file_path: Path) -> Dict:
    """Analyze docker-compose files for ports"""
    try:
        with open(file_path, 'r', encoding='utf-8') as f:
            content = f.read()
        
        ports = set()
        services = []
        
        # Simple regex-based parsing (good enough for port detection)
        # Find service names (lines ending with :)
        service_matches = re.findall(r'^  (\w+):', content, re.MULTILINE)
        services.extend(service_matches)
        
        # Find port mappings (various formats)
        # Format: - "3000:3000" or - 3000:3000 or ports: ["3000:3000"]
        port_matches = re.findall(r'[\"\']?(\d{4,5}):\d+[\"\']?', content)
        for port_str in port_matches:
            try:
                port = int(port_str)
                if 1000 <= port <= 65535:
                    ports.add(port)
            except:
                pass
        
        return {
            'ports': list(ports),
            'services': services
        }
    except:
        return {}

def analyze_env_file(file_path: Path) -> Dict:
    """Analyze .env files for port configurations"""
    try:
        ports = set()
        with open(file_path, 'r', encoding='utf-8') as f:
            content = f.read()
            ports.update(extract_ports_from_text(content))
        
        return {'ports': list(ports)}
    except:
        return {}

def scan_project(project_path: Path) -> Dict:
    """Scan a single project directory"""
    info = {
        'path': str(project_path),
        'name': project_path.name,
        'type': [],
        'ports': set(),
        'framework': None,
        'services': []
    }
    
    # Check for project type indicators
    if (project_path / 'package.json').exists():
        info['type'].append('Node.js')
        pkg_info = analyze_package_json(project_path / 'package.json')
        if pkg_info:
            info['ports'].update(pkg_info.get('ports', []))
            if pkg_info.get('framework'):
                info['framework'] = pkg_info['framework']
    
    if (project_path / 'requirements.txt').exists():
        info['type'].append('Python')
    if (project_path / 'Pipfile').exists():
        info['type'].append('Python/Pipenv')
    if (project_path / 'pyproject.toml').exists():
        info['type'].append('Python/Poetry')
    
    # Check docker-compose
    for compose_file in ['docker-compose.yml', 'docker-compose.yaml']:
        compose_path = project_path / compose_file
        if compose_path.exists():
            info['type'].append('Docker Compose')
            compose_info = analyze_docker_compose(compose_path)
            if compose_info:
                info['ports'].update(compose_info.get('ports', []))
                info['services'].extend(compose_info.get('services', []))
    
    # Check .env files
    for env_file in ['.env', '.env.local', '.env.development']:
        env_path = project_path / env_file
        if env_path.exists():
            env_info = analyze_env_file(env_path)
            if env_info:
                info['ports'].update(env_info.get('ports', []))
    
    # Check Python run files
    for py_file in ['manage.py', 'app.py', 'main.py', 'run.py', 'run_ui.py', 'server.py']:
        py_path = project_path / py_file
        if py_path.exists():
            try:
                with open(py_path, 'r', encoding='utf-8') as f:
                    content = f.read()
                    info['ports'].update(extract_ports_from_text(content))
            except:
                pass
    
    info['ports'] = sorted(list(info['ports']))
    return info

def find_all_projects() -> List[Dict]:
    """Find all project directories"""
    projects = []
    
    for base_path in SCAN_PATHS:
        base = Path(base_path)
        if not base.exists():
            continue
        
        # Find project indicators
        for indicator in ['package.json', 'docker-compose.yml', 'docker-compose.yaml', 
                         'requirements.txt', 'Pipfile', 'pyproject.toml']:
            for file_path in base.rglob(indicator):
                project_dir = file_path.parent
                
                # Skip node_modules and other irrelevant dirs
                if any(skip in str(project_dir) for skip in 
                      ['node_modules', '.git', '__pycache__', 'venv', '.venv', 'dist', 'build']):
                    continue
                
                # Only scan up to depth 4
                try:
                    depth = len(project_dir.relative_to(base).parts)
                    if depth > 4:
                        continue
                except:
                    continue
                
                # Check if already scanned
                if any(p['path'] == str(project_dir) for p in projects):
                    continue
                
                project_info = scan_project(project_dir)
                if project_info['type']:  # Only add if we detected a project type
                    projects.append(project_info)
    
    return projects

def generate_report(projects: List[Dict]):
    """Generate markdown and CSV reports"""
    
    # Markdown report
    with open(OUTPUT_FILE, 'w', encoding='utf-8') as f:
        f.write(f"# Development Projects Inventory\n\n")
        f.write(f"**Total Projects Found:** {len(projects)}\n\n")
        f.write(f"**Scan Date:** {Path.cwd()}\n\n")
        f.write("---\n\n")
        
        for proj in sorted(projects, key=lambda x: x['name'].lower()):
            f.write(f"## {proj['name']}\n\n")
            f.write(f"- **Path:** `{proj['path']}`\n")
            f.write(f"- **Type:** {', '.join(proj['type'])}\n")
            
            if proj['framework']:
                f.write(f"- **Framework:** {proj['framework']}\n")
            
            if proj['ports']:
                f.write(f"- **Ports:** {', '.join(map(str, proj['ports']))}\n")
            else:
                f.write(f"- **Ports:** None detected\n")
            
            if proj['services']:
                f.write(f"- **Docker Services:** {', '.join(proj['services'])}\n")
            
            f.write("\n")
    
    # CSV report
    with open(CSV_FILE, 'w', encoding='utf-8') as f:
        f.write("Project Name,Path,Type,Framework,Ports,Docker Services\n")
        for proj in sorted(projects, key=lambda x: x['name'].lower()):
            name = proj['name']
            path = proj['path']
            types = ' | '.join(proj['type'])
            framework = proj['framework'] or ''
            ports = ' | '.join(map(str, proj['ports'])) if proj['ports'] else 'None'
            services = ' | '.join(proj['services']) if proj['services'] else ''
            f.write(f'"{name}","{path}","{types}","{framework}","{ports}","{services}"\n')

def main():
    print("🔍 Scanning for development projects...")
    print(f"📁 Scan paths: {', '.join(SCAN_PATHS)}")
    print()
    
    projects = find_all_projects()
    
    print(f"✅ Found {len(projects)} projects\n")
    
    # Show summary
    print("Summary by type:")
    type_counts = {}
    for proj in projects:
        for ptype in proj['type']:
            type_counts[ptype] = type_counts.get(ptype, 0) + 1
    
    for ptype, count in sorted(type_counts.items(), key=lambda x: x[1], reverse=True):
        print(f"  {ptype}: {count}")
    
    print(f"\nProjects with ports detected: {sum(1 for p in projects if p['ports'])}")
    
    # Generate reports
    generate_report(projects)
    
    print(f"\n📊 Reports generated:")
    print(f"  📄 Markdown: {OUTPUT_FILE}")
    print(f"  📊 CSV: {CSV_FILE}")

if __name__ == '__main__':
    main()
