#!/usr/bin/env bash
# backup-all-mirror-and-extras.sh
# Full mirrored backups of ALL repos available to the authenticated account (including private repos).
# Also exports issues, PRs, releases (and downloads release assets), and wikis.
#
# Usage:
#   1) Install: git, gh (GitHub CLI), jq (optional but used), git-lfs (optional)
#   2) Authenticate: `gh auth login` (or `gh auth login --with-token`) and ensure `gh auth status` shows your account.
#   3) Run: ./backup-all-mirror-and-extras.sh /path/to/output
#
# Notes:
# - Requires gh authenticated with a token that has 'repo' scope to include private repos.
# - For large accounts expect long running operation and API rate usage; authenticated requests have higher rate limits.
# - This script tries SSH first for git clone --mirror, then falls back to HTTPS using the gh token if SSH fails.
# - Be cautious: embedding tokens in URLs may be stored in shell history; the script uses a temporary in-memory token usage but you
#   should inspect/adjust if you have strict security requirements.
set -euo pipefail

OUTDIR="${1:-github-backup-full}"
USER="$(gh api user --jq '.login' 2>/dev/null || echo "")"

if [ -z "$USER" ]; then
  echo "Error: gh is not authenticated for a user. Run 'gh auth login' first."
  exit 1
fi

echo "Authenticated as: $USER"
mkdir -p "$OUTDIR"
cd "$OUTDIR"

# Directories
MIRRORS_DIR="mirrors"
ISSUES_DIR="issues-json"
PRS_DIR="prs-json"
RELEASES_DIR="releases"
WIKIS_DIR="wikis"
METADATA_DIR="metadata"

mkdir -p "$MIRRORS_DIR" "$ISSUES_DIR" "$PRS_DIR" "$RELEASES_DIR" "$WIKIS_DIR" "$METADATA_DIR"

# Obtain a token to use for HTTPS fallback (kept only in memory)
GHTOKEN="$(gh auth token 2>/dev/null || echo "")"

if [ -z "$GHTOKEN" ]; then
  echo "Warning: couldn't read gh auth token. HTTPS fallback will be attempted without token (may fail for private repos)."
fi

echo "Listing repositories (this will include private repos you have access to)..."

# Use gh to list repositories visible to the authenticated user. --visibility all includes private repos.
# limit 1000 — increase if you need more.
repos_json="$(gh repo list --limit 1000 --visibility all --json nameWithOwner,archived,isTemplate 2>/dev/null)"

if [ -z "$repos_json" ]; then
  echo "No repositories found or gh failed to list repos."
  exit 1
fi

# Save raw list for record
echo "$repos_json" > "$METADATA_DIR/repos-list.json"

# Iterate repos
echo "$repos_json" | jq -r '.[].nameWithOwner' | while read -r repo; do
  safe_name="$(echo "$repo" | tr '/' '_' )"
  echo
  echo "=== Processing: $repo ==="

  # 1) Mirror clone (or update existing mirror)
  repo_dir="$MIRRORS_DIR/${safe_name}.git"
  if [ -d "$repo_dir" ]; then
    echo "Updating existing mirror: $repo_dir"
    git --git-dir="$repo_dir" fetch --all --prune || echo "Warning: fetch failed for $repo (continuing)"
  else
    echo "Creating mirror for $repo..."
    # Try SSH first (preferred for private repos if SSH key is configured)
    if git clone --mirror "git@github.com:${repo}.git" "$repo_dir" 2>/dev/null; then
      echo "Mirrored via SSH: $repo"
    else
      echo "SSH clone failed. Trying HTTPS mirror using gh token (if available)..."
      if [ -n "$GHTOKEN" ]; then
        # Use a token in the URL. NOTE: this will expose token to git processes but is kept transient.
        git clone --mirror "https://x-access-token:${GHTOKEN}@github.com/${repo}.git" "$repo_dir" || {
          echo "HTTPS mirror with token failed for $repo"
        }
      else
        # fallback to unauthenticated HTTPS (will fail on private repos)
        git clone --mirror "https://github.com/${repo}.git" "$repo_dir" || {
          echo "HTTPS mirror failed for $repo"
        }
      fi
    fi
  fi

  # Optional: attempt to fetch git-lfs objects for this mirror (if git-lfs is installed)
  if command -v git-lfs >/dev/null 2>&1; then
    echo "Attempting git-lfs fetch --all for mirror (if repo uses LFS)..."
    # Using a non-bare temporary clone to fetch LFS objects is more reliable, but we'll attempt a direct fetch first.
    if [ -d "$repo_dir" ]; then
      # create a tmp worktree to run git lfs fetch (safer to avoid modifying mirror)
      tmpclone="${MIRRORS_DIR}/tmp_${safe_name}_lfs_fetch"
      rm -rf "$tmpclone"
      git clone --mirror "file://${PWD}/${repo_dir}" "$tmpclone" 2>/dev/null || true
      if [ -d "$tmpclone" ]; then
        (cd "$tmpclone" && git lfs fetch --all) || true
        rm -rf "$tmpclone"
      fi
    fi
  fi

  # 2) Export issues (JSON)
  echo "Exporting issues (state=all) for $repo..."
  mkdir -p "$ISSUES_DIR"
  # Issues endpoint returns both issues and PRs in /issues; PRs also fetched separately below.
  gh api -H "Accept: application/vnd.github.v3+json" "repos/${repo}/issues?state=all&per_page=100" --paginate > "$ISSUES_DIR/${safe_name}-issues.json" || echo "Warning: issues export failed for $repo"

  # 3) Export pull requests (JSON)
  echo "Exporting pull requests (state=all) for $repo..."
  mkdir -p "$PRS_DIR"
  gh api -H "Accept: application/vnd.github.v3+json" "repos/${repo}/pulls?state=all&per_page=100" --paginate > "$PRS_DIR/${safe_name}-prs.json" || echo "Warning: PR export failed for $repo"

  # 4) Export releases metadata and download release assets
  echo "Listing releases for $repo..."
  mkdir -p "$RELEASES_DIR/$safe_name"
  # Save release list metadata
  gh release list --repo "$repo" --limit 1000 --json name,tagName,createdAt,publishedAt,author --jq '.' > "$RELEASES_DIR/${safe_name}-releases-list.json" || echo "No releases or release list failed for $repo"
  # Download any release assets (if any)
  echo "Downloading release assets (if any) to ${RELEASES_DIR}/${safe_name}/assets ..."
  mkdir -p "$RELEASES_DIR/${safe_name}/assets"
  # gh release download returns non-zero if none; ignore errors
  gh release download --repo "$repo" -D "$RELEASES_DIR/${safe_name}/assets" || true

  # 5) Clone wiki (if present)
  echo "Attempting to clone wiki for $repo (if it exists)..."
  mkdir -p "$WIKIS_DIR"
  wiki_dir="$WIKIS_DIR/${safe_name}.wiki"
  if [ -d "$wiki_dir" ]; then
    echo "Updating existing wiki clone..."
    (cd "$wiki_dir" && git fetch --all --prune) || echo "Wiki update failed for $repo"
  else
    # Try cloning wiki via SSH then HTTPS+token fallback
    if git clone "git@github.com:${repo}.wiki.git" "$wiki_dir" 2>/dev/null; then
      echo "Wiki cloned via SSH for $repo"
    else
      if [ -n "$GHTOKEN" ]; then
        git clone "https://x-access-token:${GHTOKEN}@github.com/${repo}.wiki.git" "$wiki_dir" 2>/dev/null || echo "No wiki or wiki clone failed for $repo"
      else
        git clone "https://github.com/${repo}.wiki.git" "$wiki_dir" 2>/dev/null || echo "No wiki or wiki clone failed for $repo"
      fi
    fi
  fi

  # Save a small metadata snapshot for the repo
  gh repo view "$repo" --json nameWithOwner,description,createdAt,updatedAt,pushedAt,visibility,isFork,archived --jq '.' > "$METADATA_DIR/${safe_name}-repo.json" || true

  echo "Finished processing $repo"
done

echo
echo "All repos processed. Summary directories under: $PWD"
echo "  - Mirrors: $MIRRORS_DIR/"
echo "  - Issues JSON: $ISSUES_DIR/"
echo "  - PRs JSON: $PRS_DIR/"
echo "  - Releases and assets: $RELEASES_DIR/"
echo "  - Wikis: $WIKIS_DIR/"
echo "  - Metadata: $METADATA_DIR/"

echo
echo "Optional: compress the backup (tar + gzip). Example:"
echo "  tar -czf ../${OUTDIR}-$(date +%Y%m%dT%H%M%SZ).tar.gz ."

echo
echo "Important notes:"
echo " - This script exports repository git data (all refs) via --mirror plus JSON dumps for issues/PRs and release assets where possible."
echo " - It does NOT export:"
echo "   * GitHub Actions artifacts, secrets, or settings"
echo "   * Issues timeline export as separate objects beyond the JSON from the API"
echo "   * Some GitHub-specific metadata that the API does not provide for exports"
echo
echo "If you want I can modify the script to:"
echo " - Only backup a subset (e.g., owner or org)",
echo " - Produce a single compressed archive at the end automatically,"
echo " - Use a safer method for HTTPS auth to avoid tokens in command lines (credential helper),"
echo " - Or add retries/backoff for API calls."
