#!/usr/bin/env bash
# install.sh — installa la skill shell-memory senza richiedere npm.
#
# Usage:
#   ./install.sh [--dir <path>] [--path <path>] [--agents] [--claude] [--global] [--force]
#   curl -fsSL https://raw.githubusercontent.com/One4Shell/shell-memory-skill/main/install.sh | bash
#   curl -fsSL https://raw.githubusercontent.com/One4Shell/shell-memory-skill/main/install.sh | bash -s -- --agents
set -euo pipefail

SHELL_MEMORY_REPO="${SHELL_MEMORY_REPO:-One4Shell/shell-memory-skill}"
SHELL_MEMORY_BRANCH="${SHELL_MEMORY_BRANCH:-main}"
SKILL_NAME="shell-memory"

TARGET_DIR="$(pwd)"
INSTALL_PATH=".pi/skills/${SKILL_NAME}"
FORCE=0

usage() {
  cat <<'EOF'
Usage: install.sh [options]

Options:
  --dir <path>     Project root to install into (default: current directory)
  --path <path>    Custom install path, relative to --dir
                   (default: .pi/skills/shell-memory)
  --agents         Shorthand for --path .agents/skills/shell-memory
  --claude         Shorthand for --path .claude/skills/shell-memory
  --global         Install into ~/.pi/agent/skills/shell-memory instead
  --force          Overwrite existing files (default: skip files that already exist)
  -h, --help       Show this help
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --dir) TARGET_DIR="$2"; shift 2 ;;
    --path) INSTALL_PATH="$2"; shift 2 ;;
    --agents) INSTALL_PATH=".agents/skills/${SKILL_NAME}"; shift ;;
    --claude) INSTALL_PATH=".claude/skills/${SKILL_NAME}"; shift ;;
    --global) TARGET_DIR="$HOME"; INSTALL_PATH=".pi/agent/skills/${SKILL_NAME}"; shift ;;
    --force) FORCE=1; shift ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown option: $1" >&2; usage; exit 1 ;;
  esac
done

DEST="${TARGET_DIR%/}/${INSTALL_PATH}"
mkdir -p "$DEST"

copy_tree() {
  local src="$1" dst="$2"
  mkdir -p "$dst"
  while IFS= read -r -d '' file; do
    local rel="${file#"$src"/}"
    case "$rel" in
      *__pycache__*|*.pyc|*.pyo|.DS_Store|.gitkeep) continue ;;
    esac
    local out="$dst/$rel"
    mkdir -p "$(dirname "$out")"
    if [[ -e "$out" && $FORCE -eq 0 ]]; then
      echo "skip (exists): $rel"
    else
      cp "$file" "$out"
      echo "install: $rel"
    fi
  done < <(find "$src" -type f -print0)
}

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]:-$0}")" >/dev/null 2>&1 && pwd)"
LOCAL_SRC="${SCRIPT_DIR}/skills/${SKILL_NAME}"

if [[ -d "$LOCAL_SRC" ]]; then
  # Running from a local checkout — no network needed.
  copy_tree "$LOCAL_SRC" "$DEST"
else
  # Running via curl | bash — fetch a tarball of the repository.
  TMP="$(mktemp -d)"
  trap 'rm -rf "$TMP"' EXIT
  echo "Fetching ${SHELL_MEMORY_REPO}@${SHELL_MEMORY_BRANCH}..."
  curl -fsSL "https://codeload.github.com/${SHELL_MEMORY_REPO}/tar.gz/refs/heads/${SHELL_MEMORY_BRANCH}" \
    -o "$TMP/shell-memory.tar.gz"
  tar -xzf "$TMP/shell-memory.tar.gz" -C "$TMP"
  REPO_ROOT="$(find "$TMP" -maxdepth 1 -type d -name '*-*' | head -n1)"
  copy_tree "${REPO_ROOT}/skills/${SKILL_NAME}" "$DEST"
fi

echo
echo "shell-memory installed to: $DEST"
echo "Avvia Pi nel progetto e usa /skill:shell-memory (o lascia che la carichi da sola)."
