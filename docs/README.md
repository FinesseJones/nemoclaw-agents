# Agent Zero — Project Developer README

This README documents the Agent Zero project, local RAG setup, LM Studio integration, models used, troubleshooting steps, and security recommendations.

Contents
- Overview
- Prerequisites
- Repository layout
- Local RAG (gather, build, query)
- Local LM (LM Studio) configuration
- Models inventory
- Troubleshooting & fixes (RFC, dependency pins)
- Backup & revert commands
- Security checklist (prioritized)
- Maintenance & monitoring
- License & contacts

---

Overview

Agent Zero is a local-first assistant / agent orchestration project. This repo hosts the UI, helpers, and tools to run local models (LM Studio), perform retrieval-augmented generation (RAG) over your local documents, and manage agent workflows.

This documentation assumes macOS (arm64) and a Python development venv located at `.venv` inside the repo.

Prerequisites

System packages (install via Homebrew):
- brew install poppler tesseract ffmpeg

Python (inside .venv):
- sentence-transformers, faiss-cpu (or platform-appropriate FAISS wheel)
- transformers, accelerate, huggingface_hub (pinned versions recommended)
- pandas, openpyxl, PyMuPDF (fitz), Pillow, pytesseract
- whisper (for audio/video transcription)

See Troubleshooting for exact pinned versions used during development.

Repository layout

Key files and folders (project root = /Volumes/FinesseJones1 External/Projects/Project Developer):
- agent-zero/ — main repo (this folder)
  - python/helpers/ — helper modules (settings.py, runtime.py, rfc.py, files.py, etc.)
  - tmp/ — runtime settings, logs, faiss index output
  - rag_local.py — local RAG indexer & query tool (extracts from PDFs, spreadsheets, images, audio/video)
  - run_ui.py / initialize.py — start UI server
- START_HERE.txt, AGENT_ZERO_INSTRUCTIONS.txt, AGENT_ZERO_ORGANIZATION_BRIEF.md — organizational docs

Local RAG: gather → build → query

1) Gather files into a vetted list (skips symlinks, Containers, TemporaryItems, .venv, .git, node_modules):

```bash
python rag_local.py gather
# reviews /tmp/docs_to_index.txt
wc -l /tmp/docs_to_index.txt
sed -n '1,200p' /tmp/docs_to_index.txt
```

2) Build FAISS index (uses sentence-transformers/all-MiniLM-L6-v2 by default):

```bash
python rag_local.py build /tmp/docs_to_index.txt
```

3) Query using local LM (set LOCAL_LM_API to your LM server):

```bash
export LOCAL_LM_API="http://127.0.0.1:1234/v1"
python rag_local.py query "How is VisionPad organized?"
```

Notes:
- The index file and meta are written to `tmp/faiss_index.ivf` and `tmp/faiss_meta.json`.
- The script supports .txt/.md/.html/.json, spreadsheets (.csv/.xls/.xlsx), PDFs (PyMuPDF), images (pytesseract), and audio/video (ffmpeg->whisper).
- For scanned PDFs you will need OCR (Tesseract) — ensure Tesseract is installed.

Local LM (LM Studio) configuration

- LM Studio (local model host) runs on ports such as 11434 or 1234 depending on your setup. Configure `LOCAL_LM_API` accordingly.
- Recommended model for RAG generation: LiquidAI/LFM2-1.2B-RAG or similar LFM2 RAG builds (local quantized GGUF or via LM Studio).
- If running LM Studio, ensure models are available locally and LM Studio is running before querying.

Models inventory (examples used/tested)

- sentence-transformers/all-MiniLM-L6-v2 — embedder used for indexing.
- LiquidAI/LFM2-1.2B-RAG — recommended generator for RAG; available on Hugging Face / LiquidAI.
- lmstudio-community/NVIDIA-Nemotron-3-Nano-30B-A3B-MLX-4bit — large model; may support massive contexts (check model card before use).

Troubleshooting & fixes (common issues)

- Invalid JSON in tmp/settings.json
  - Symptom: jq parse error.
  - Fix: restore the comma after the offending field or run:
    ```bash
    cp tmp/settings.json tmp/settings.json.bak
    jq '.rfc_auto_docker=false | .rfc_url=""' tmp/settings.json > tmp/settings.json.new && mv tmp/settings.json.new tmp/settings.json
    ```

- RFC connection attempts (app tries to call RFC on localhost:55080)
  - Symptom: "Failed to pause job loop by development instance" and connection errors to localhost:55080
  - Root cause: default settings or other helper files set rfc_url/rfc_port_http; some code concatenates them producing invalid URLs.
  - Quick fix: set rfc_server_enabled=false and clear rfc_url in tmp/settings.json (or set via environment variables) and restart UI.
  - Example command used during debugging:
    ```bash
    cp tmp/settings.json tmp/settings.json.bak && jq '.rfc_server_enabled=false | .rfc_auto_docker=false | .rfc_url="" | del(.rfc_port_http, .rfc_port_ssh)' tmp/settings.json > tmp/settings.json.new && mv tmp/settings.json.new tmp/settings.json
    ```

- Dependency mismatches (huggingface_hub / transformers / accelerate / sentence-transformers)
  - Symptom: ImportError: cannot import name 'cached_download' or 'split_torch_state_dict_into_shards'
  - Fix: install compatible pinned versions. Example that worked during debugging:
    ```bash
    python -m pip install "huggingface_hub==0.16.4" "transformers==4.33.2" "accelerate==0.20.3"
    python -m pip install "sentence-transformers==2.2.2" faiss-cpu requests pandas openpyxl PyMuPDF Pillow pytesseract whisper
    ```
  - If faiss-cpu fails on Apple Silicon, install an appropriate wheel (ask for help and paste the error output).

- Runtime patches applied during debugging
  - We created backups for files we patched: python/helpers/runtime.py.bak*, python/helpers/settings.py.bak, python/helpers/rfc.py.bak
  - To revert a patch: `mv python/helpers/runtime.py.bak python/helpers/runtime.py` (adjust filename)

Backup & revert commands

- Always make a backup before editing critical helper files (settings.py, runtime.py, rfc.py):
```bash
cp python/helpers/settings.py python/helpers/settings.py.bak
```
- Revert by restoring the backup:
```bash
mv python/helpers/settings.py.bak python/helpers/settings.py
```

Security checklist (prioritized)

1) Network isolation
   - Run local model services bound to localhost only (127.0.0.1), not 0.0.0.0.
   - Use OS firewall (macOS Application Firewall) and PF rules to restrict inbound traffic.
2) Least privilege
   - Run model services under a dedicated non-admin user account when possible.
   - Limit file access to only necessary directories (use ACLs)
3) Secrets management
   - Never hard-code API keys or passwords in settings.json. Use environment variables and an encrypted store (macOS Keychain or a secrets manager).
4) Authentication & authorization
   - When exposing any API, require token-based auth (JWT or API keys) and validate origins.
5) Logging & detection
   - Centralize logs (tmp/logs) and rotate. Monitor for suspicious activity (unexpected outbound connections).
6) Container hardening
   - If using Docker/Colima, ensure images are minimal, keep capabilities limited, and mount only needed volumes.
7) Model safety
   - Sandbox untrusted code execution. Disable runtime features that auto-execute tools unless explicitly enabled.

Maintenance & monitoring

- Rebuild index after adding significant documents
- Keep dependency pins in a requirements-dev.txt or constraints file
- Periodically check for model updates and test locally before rolling into workflow

License & contacts

- Add your preferred license file to the project root (e.g., MIT or proprietary note)
- Contact: finessejones1 (local machine owner) — add preferred contact/email in this section

---


---

## CI and Automation Examples

These are optional patterns you can adapt when you add Git-based CI or local automation.

### Example: Local-style check script (lint + tests)

Create `scripts/dev_check.sh`:

```bash
#!/usr/bin/env bash
set -euo pipefail

source .venv/bin/activate
python -m pip install -r requirements.txt || true

# fast checks
python -m compileall .
pytest -q || echo "Tests failed; see output above"
```

You can wire this into:
- Git pre-push hook (`.git/hooks/pre-push`), or
- A CI system (GitHub Actions, GitLab CI) that runs on a remote mirror of this repo.

### Example: Minimal GitHub Actions workflow (if you ever push this repo)

```yaml
name: dev-checks

on:
  push:
    branches: [ main ]
  pull_request:

jobs:
  test:
    runs-on: macos-latest
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-python@v5
        with:
          python-version: '3.11'
      - name: Install deps
        run: |
          python -m pip install --upgrade pip
          pip install -r requirements.txt || true
      - name: Run checks
        run: |
          python -m compileall .
          pytest -q || echo "Tests failed"
```

You do **not** need CI for local-only work, but this is a ready template if you ever sync to GitHub.

---

## Docker / Colima / LM stack

You experimented with Docker + Colima to offload Docker data to an external drive and keep the Mac internal disk lighter.

### Goals
- Run Docker on macOS arm64 using Colima
- Store Colima VM, Docker configs, and Homebrew cache on external volume
- Use `docker compose` for project services (e.g., database, tools) while keeping models and Agent Zero local

### Environment variables (external drive layout)

You used an external path like:

```bash
export EXT_DOCKER_ROOT="/Volumes/FinesseJones1Ext/docker"
export COLIMA_HOME="$EXT_DOCKER_ROOT/colima"
export DOCKER_CONFIG="$EXT_DOCKER_ROOT/docker-config"
export HOMEBREW_CACHE="$EXT_DOCKER_ROOT/homebrew-cache"
```

These variables should be set in `~/.zshrc` and then sourced:

```bash
echo 'export EXT_DOCKER_ROOT="/Volumes/FinesseJones1Ext/docker"' >> ~/.zshrc
echo 'export COLIMA_HOME="$EXT_DOCKER_ROOT/colima"' >> ~/.zshrc
echo 'export DOCKER_CONFIG="$EXT_DOCKER_ROOT/docker-config"' >> ~/.zshrc
echo 'export HOMEBREW_CACHE="$EXT_DOCKER_ROOT/homebrew-cache"' >> ~/.zshrc
source ~/.zshrc
```

Ensure directory permissions are correct (owned by your user):

```bash
sudo chown -R finessejones1:staff "/Volumes/FinesseJones1Ext"
mkdir -p "$COLIMA_HOME" "$DOCKER_CONFIG/cli-plugins" "$HOMEBREW_CACHE"
```

### Installing Docker, Colima, docker-compose

```bash
brew install colima docker docker-compose

# start Colima
colima start

# verify docker and compose
which docker
docker version
docker compose version
```

If Homebrew installs `docker-compose` as a CLI plugin, ensure the symlink lives under `$DOCKER_CONFIG/cli-plugins`:

```bash
mkdir -p "$DOCKER_CONFIG/cli-plugins"
ln -sfn "$(brew --prefix docker-compose)/libexec/docker/cli-plugins/docker-compose" \
  "$DOCKER_CONFIG/cli-plugins/docker-compose"
```

### Example docker-compose.yml (local Postgres + pgvector for RAG, no models)

In `docker/compose/docker-compose.yml`:

```yaml
version: '3.9'
services:
  pgvector:
    image: ankane/pgvector:latest
    container_name: pgvector
    environment:
      POSTGRES_USER: finesse
      POSTGRES_PASSWORD: change_this_password
      POSTGRES_DB: ragdb
    ports:
      - "5432:5432"  # restrict via firewall if used
    volumes:
      - pg_data:/var/lib/postgresql/data
    restart: unless-stopped

volumes:
  pg_data:
```

Run it:

```bash
cd /path/to/docker/compose
colima start
docker compose up -d
```

You can later wire Agent Zero or a separate ingestion script to use Postgres+pgvector instead of FAISS if you want a persistent DB.

---

## Model-specific notes

### LiquidAI LFM2 RAG models

- Primary RAG generator: `LiquidAI/LFM2-1.2B-RAG` (or a similar RAG-tuned variant).
- Use temperature=0.0 and relatively small max_tokens for factual answers.
- When using via LM Studio or another local host, ensure the chat template matches the model card (system/user/assistant roles).

### NVIDIA Nemotron-3 Nano (LM Studio Community)

- Very large-context model (check LM Studio card for exact context window, often far larger than standard 4k/8k models).
- Good candidate for global summarization or large-context Q&A over many retrieved chunks.
- More resource-intensive; prefer smaller LFM2-based models for day-to-day RAG, and use Nemotron for heavy analysis tasks.

### Embedding model

- `sentence-transformers/all-MiniLM-L6-v2` is a solid, lightweight embedder for semantic search.
- If you find recall lacking for long documents, consider moving to larger embedding models or domain-specific ones and update `EMB_MODEL` in `rag_local.py`.

---

## Security notes for Colima and Docker

- Do not publish Docker ports to 0.0.0.0 unless absolutely necessary. Prefer binding to 127.0.0.1 when exposing dev services.
- Keep images up to date (`docker pull` regularly, or rebuild).
- Avoid running containers as root when possible; use non-root users inside containers.
- Restrict volume mounts to only the directories needed by each container. Avoid mounting your entire `/Volumes` tree into a container.
- Combine this with macOS firewall rules to prevent unintended remote access.
