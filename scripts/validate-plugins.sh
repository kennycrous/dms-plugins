#!/usr/bin/env bash
# validate-plugins.sh — Validate all plugin.json manifests in the repo.
#
# Checks:
#   1. Valid JSON syntax
#   2. Required fields are present (id, name, type, component/components)
#   3. Component QML files exist on disk
#
# Usage:
#   ./scripts/validate-plugins.sh

set -euo pipefail

REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
PLUGINS_DIR="$REPO_ROOT/plugins"
ERRORS=0

red()   { printf '\033[1;31m%s\033[0m\n' "$*"; }
green() { printf '\033[1;32m%s\033[0m\n' "$*"; }
yellow(){ printf '\033[1;33m%s\033[0m\n' "$*"; }

if ! command -v jq &>/dev/null; then
  red "Error: jq is required but not installed."
  echo "  Install it with: sudo pacman -S jq  (or your distro's package manager)"
  exit 1
fi

if [ ! -d "$PLUGINS_DIR" ]; then
  yellow "No plugins/ directory found. Nothing to validate."
  exit 0
fi

MANIFESTS=$(find "$PLUGINS_DIR" -name "plugin.json" -type f | sort)

if [ -z "$MANIFESTS" ]; then
  yellow "No plugin.json files found in $PLUGINS_DIR"
  exit 0
fi

echo "Validating DMS plugin manifests..."
echo ""

for manifest in $MANIFESTS; do
  plugin_dir="$(dirname "$manifest")"
  plugin_name="$(basename "$plugin_dir")"

  # 1. Check JSON syntax
  if ! jq empty "$manifest" 2>/dev/null; then
    red "✗ $plugin_name — Invalid JSON syntax"
    ERRORS=$((ERRORS + 1))
    continue
  fi

  # 2. Check required fields
  missing=""
  for field in id name type; do
    val=$(jq -r ".$field // empty" "$manifest")
    if [ -z "$val" ]; then
      missing="$missing $field"
    fi
  done

  if [ -n "$missing" ]; then
    red "✗ $plugin_name — Missing required fields:$missing"
    ERRORS=$((ERRORS + 1))
    continue
  fi

  ptype=$(jq -r '.type' "$manifest")

  # 3. Check component file(s) exist
  if [ "$ptype" = "composite" ]; then
    components=$(jq -r '.components // empty | to_entries[] | .value' "$manifest" 2>/dev/null)
    if [ -z "$components" ]; then
      red "✗ $plugin_name — Composite plugin missing 'components' map"
      ERRORS=$((ERRORS + 1))
      continue
    fi
    comp_ok=true
    while IFS= read -r comp; do
      comp_path="$plugin_dir/$comp"
      if [ ! -f "$comp_path" ]; then
        red "✗ $plugin_name — Component file not found: $comp"
        comp_ok=false
        ERRORS=$((ERRORS + 1))
      fi
    done <<< "$components"
    if $comp_ok; then
      green "✓ $plugin_name ($ptype)"
    fi
  else
    comp=$(jq -r '.component // empty' "$manifest")
    if [ -z "$comp" ]; then
      red "✗ $plugin_name — Missing 'component' field"
      ERRORS=$((ERRORS + 1))
      continue
    fi
    comp_path="$plugin_dir/$comp"
    if [ ! -f "$comp_path" ]; then
      red "✗ $plugin_name — Component file not found: $comp"
      ERRORS=$((ERRORS + 1))
      continue
    fi
    green "✓ $plugin_name ($ptype)"
  fi
done

echo ""
if [ $ERRORS -gt 0 ]; then
  red "Validation failed with $ERRORS error(s)."
  exit 1
else
  green "All plugins validated successfully!"
fi
