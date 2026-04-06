# Project Organization Data Package for Agent Zero
# Generated: 2026-01-15 22:30
# Model: lfm2-2.6b-exp

## Mission
Organize all development projects on the system, consolidate duplicates, assign unique ports, and prepare for IPFS/Forgejo/ZeroNet deployment.

## System Context

### Storage Configuration
- **Primary External Drive**: /Volumes/FinesseJones1 External
- **Target Organization Folder**: /Volumes/FinesseJones1 External/Projects/Project Developer
- **User Home**: /Users/finessejones1
- **OS**: macOS 14+ (arm64)

### Current State
- **Total Projects Found**: 15
- **Projects Already Organized**: 2 (agent-zero, open-notebook)
- **Projects Needing Organization**: 13
- **Duplicate Projects Detected**: 3 (VisionPad appears 3 times)
- **Total Storage Used**: ~10 GB across all projects

## Complete Project Inventory

### Projects Already in Target Location
```
1. agent-zero
   - Path: /Volumes/FinesseJones1 External/Projects/Project Developer/agent-zero
   - Type: Python
   - Ports: 1234, 2079
   - Size: 2543 MB
   - Status: ACTIVE (modified today)
   - Notes: Current Agent Zero instance

2. open-notebook
   - Path: /Volumes/FinesseJones1 External/Projects/Project Developer/open-notebook
   - Type: Docker Compose
   - Ports: 5055, 8502
   - Size: 5 MB
   - Status: Recently active (Dec 21)
```

### Projects Needing Organization

#### VisionPad Projects (DUPLICATES - CONSOLIDATION REQUIRED)
```
3. VisionPad (nested)
   - Path: /Volumes/FinesseJones1 External/Projects/Projects In Progress/VisionPad/VisionPad
   - Type: Node.js + Vite
   - Port: 8080
   - Size: 282 MB
   - Last Modified: 2025-12-16
   - Notes: Nested copy, older

4. VisionPad (root)
   - Path: /Volumes/FinesseJones1 External/Projects/Projects In Progress/VisionPad
   - Type: Node.js + Vite
   - Port: 8080
   - Size: 564 MB
   - Last Modified: 2026-01-15 (TODAY)
   - Notes: Root copy, MOST RECENT - KEEP THIS ONE

5. VisionPad-main (duplicate in Project Documents)
   - Path: /Volumes/FinesseJones1 External/Projects/Project Documents/VisionPad-main
   - Type: Node.js + Vite
   - Port: none detected
   - Size: 1 MB
   - Last Modified: 2025-12-11
   - Notes: Minimal copy, likely just source without node_modules
```

#### SurfSense Project (Multi-component)
```
6. SurfSense (main docker-compose)
   - Path: /Volumes/FinesseJones1 External/Projects/Projects In Progress/SurfSense
   - Type: Docker Compose
   - Ports: 3000, 5050, 5432, 5433, 6379, 8000
   - Size: 68 MB
   - Components: Full stack application with multiple services
   
7. surfsense_browser_extension
   - Path: /Volumes/FinesseJones1 External/Projects/Projects In Progress/SurfSense/surfsense_browser_extension
   - Type: Node.js
   - Ports: none
   - Size: 1 MB
   
8. surfsense_web (frontend)
   - Path: /Volumes/FinesseJones1 External/Projects/Projects In Progress/SurfSense/surfsense_web
   - Type: Node.js + Next.js
   - Ports: 3000, 8000, 9229
   - Size: 4 MB
   
9. surfsense_backend
   - Path: /Volumes/FinesseJones1 External/Projects/Projects In Progress/SurfSense/surfsense_backend
   - Type: Python Poetry
   - Ports: 3000, 5050, 5432, 5433, 5555, 6379, 8000
   - Size: 3 MB
```

#### Suna Project (Multi-component, LARGEST)
```
10. suna (main docker-compose)
    - Path: /Volumes/FinesseJones1 External/Projects/Projects In Progress/suna
    - Type: Docker Compose
    - Ports: 3000, 6379, 8000
    - Size: 3745 MB (LARGEST PROJECT)
    - Last Modified: 2025-12-03
    
11. suna/frontend
    - Path: /Volumes/FinesseJones1 External/Projects/Projects In Progress/suna/frontend
    - Type: Node.js + Next.js
    - Ports: 3000, 8000
    - Size: 3224 MB
    
12. suna/backend
    - Path: /Volumes/FinesseJones1 External/Projects/Projects In Progress/suna/backend
    - Type: Python Poetry + Docker Compose
    - Ports: 6379, 8000
    - Size: 154 MB
    
13. suna/sdk
    - Path: /Volumes/FinesseJones1 External/Projects/Projects In Progress/suna/sdk
    - Type: Python Poetry
    - Ports: none
    - Size: 1 MB
```

#### Other Projects
```
14. jackson-camp-management
    - Path: /Volumes/FinesseJones1 External/Projects/Project Documents/jackson-camp-management
    - Type: Node.js + Vite
    - Ports: none detected
    - Size: 1 MB
    - Last Modified: 2025-12-11
```

## Port Conflict Analysis

### Heavily Contested Ports (NEED REASSIGNMENT)
- **Port 3000**: Used by 5 projects (SurfSense web, suna frontend, surfsense_backend, SurfSense main, surfsense_web)
- **Port 8000**: Used by 5 projects (SurfSense, suna backend, suna frontend, surfsense_backend, surfsense_web)
- **Port 6379**: Redis - Used by 3 projects (SurfSense, suna, surfsense_backend)

### Port Assignment Recommendations
```
Project: agent-zero
  Keep: 1234, 2079 (no conflicts)

Project: open-notebook
  Keep: 5055, 8502 (no conflicts)

Project: VisionPad (consolidated)
  Assign: 3100 (currently uses 8080, but that's available)

Project: SurfSense
  Web: 3200
  API: 8200
  PostgreSQL: 5432, 5433 (keep - standard)
  Redis: 6379 (keep - standard)
  Debug: 9229 (keep)

Project: suna
  Frontend: 3300
  Backend: 8300
  Redis: 6380 (change from 6379 to avoid SurfSense conflict)

Project: jackson-camp-management
  Assign: 3400
```

## Recommended Organization Structure

```
/Volumes/FinesseJones1 External/Projects/Project Developer/
├── agent-zero/              # ✅ Already here
├── open-notebook/           # ✅ Already here
├── visionpad/              # Consolidated from 3 copies
├── surfsense/              # Move entire folder
│   ├── browser_extension/
│   ├── web/
│   └── backend/
├── suna/                   # Move entire folder
│   ├── frontend/
│   ├── backend/
│   └── sdk/
└── jackson-camp-management/ # Move here
```

## Required Actions

### 1. Deduplication Tasks
```bash
# VisionPad - Keep the most recent root version
ACTION: Move /Volumes/FinesseJones1 External/Projects/Projects In Progress/VisionPad 
     TO: /Volumes/FinesseJones1 External/Projects/Project Developer/visionpad

ACTION: DELETE /Volumes/FinesseJones1 External/Projects/Projects In Progress/VisionPad/VisionPad
        (nested, older copy)

ACTION: DELETE /Volumes/FinesseJones1 External/Projects/Project Documents/VisionPad-main
        (minimal copy, outdated)
```

### 2. Multi-Component Project Moves
```bash
# SurfSense - Move entire project folder
ACTION: Move /Volumes/FinesseJones1 External/Projects/Projects In Progress/SurfSense
     TO: /Volumes/FinesseJones1 External/Projects/Project Developer/surfsense

# Suna - Move entire project folder
ACTION: Move /Volumes/FinesseJones1 External/Projects/Projects In Progress/suna
     TO: /Volumes/FinesseJones1 External/Projects/Project Developer/suna
```

### 3. Simple Moves
```bash
# jackson-camp-management
ACTION: Move /Volumes/FinesseJones1 External/Projects/Project Documents/jackson-camp-management
     TO: /Volumes/FinesseJones1 External/Projects/Project Developer/jackson-camp-management
```

### 4. Port Configuration Updates

For each project after moving, update configuration files:

**VisionPad** (vite.config.js or package.json):
```javascript
// Change port to 3100
server: {
  port: 3100
}
```

**SurfSense** (docker-compose.yml):
```yaml
# Update port mappings
web:
  ports:
    - "3200:3000"  # Changed from 3000:3000
api:
  ports:
    - "8200:8000"  # Changed from 8000:8000
```

**Suna** (docker-compose.yaml):
```yaml
frontend:
  ports:
    - "3300:3000"  # Changed from 3000:3000
backend:
  ports:
    - "8300:8000"  # Changed from 8000:8000
redis:
  ports:
    - "6380:6379"  # Changed from 6379:6379
```

**jackson-camp-management** (vite.config.js):
```javascript
server: {
  port: 3400
}
```

## Post-Organization Verification

After completing moves and updates:

1. **Verify all projects are in place**:
   ```bash
   ls -la "/Volumes/FinesseJones1 External/Projects/Project Developer/"
   ```

2. **Check disk space saved**:
   ```bash
   du -sh "/Volumes/FinesseJones1 External/Projects/Project Developer/"
   ```

3. **Test each project can start**:
   - agent-zero: `python run_ui.py --port 5100`
   - visionpad: `npm run dev` (should use port 3100)
   - surfsense: `docker-compose up`
   - suna: `docker-compose up`
   - jackson-camp: `npm run dev`

4. **Create project inventory file**:
   ```bash
   cat > PROJECT_REGISTRY.md << 'EOF'
   # Project Registry
   
   ## Active Projects
   
   | Project | Port(s) | Type | Start Command |
   |---------|---------|------|---------------|
   | agent-zero | 5100, 1234, 2079 | Python | python run_ui.py --port 5100 |
   | open-notebook | 5055, 8502 | Docker | docker-compose up |
   | visionpad | 3100 | Node.js/Vite | npm run dev |
   | surfsense | 3200, 8200, 5432, 6379 | Full Stack | docker-compose up |
   | suna | 3300, 8300, 6380 | Full Stack | docker-compose up |
   | jackson-camp | 3400 | Node.js/Vite | npm run dev |
   EOF
   ```

## Deployment Preparation Checklist

### For IPFS
- [ ] Identify static assets in each project
- [ ] Create IPFS deployment configs
- [ ] Document IPFS CIDs for each project

### For Forgejo
- [ ] Initialize git repositories for each project (if not already)
- [ ] Create .gitignore files
- [ ] Set up Forgejo remote URLs
- [ ] Push all projects to Forgejo

### For ZeroNet
- [ ] Identify which projects are suitable for ZeroNet
- [ ] Create ZeroNet site configurations
- [ ] Prepare static builds where needed

## Summary Stats

- **Total Projects**: 15
- **After Deduplication**: 9 unique projects
- **Total Size**: ~10 GB
- **Disk Space to Reclaim**: ~850 MB (from duplicates)
- **Port Conflicts Resolved**: 10 conflicts → 0 conflicts
- **Organization Status**: 2/9 complete (22%) → Will be 9/9 (100%)

## User Preferences Note
User has ADHD - maintain clear, structured output with:
- ✅ Checkboxes for tracking progress
- 📊 Clear summaries and statistics
- 🎯 One step at a time approach
- 📁 Visual file tree representations
- ⚠️ Clear warnings before destructive operations
