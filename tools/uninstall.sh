#!/usr/bin/env bash
#
# uninstall.sh -- Remove everything agents-workspace installed in your AI tools
#
# Removes this project's skills, its agent profiles, agents left by earlier
# Agency installs, and the managed boot-policy block. Your own skills, agents,
# and instructions outside the managed block are kept; an instruction file left
# empty is deleted.
#
# Usage:
#   ./uninstall.sh [--dry-run] [--help]
#
# Run directly:
#   curl -sL https://raw.githubusercontent.com/wcgomes/agents-workspace/main/tools/uninstall.sh | bash -s -- --dry-run

set -uo pipefail

SKILLS=(build review orchestrate spec wiki spec-builder skill-builder wiki-query)
AGENT_MARKERS="agents-workspace:agent|agents-workspace-specialist:start"
MARKER_START="<!-- agents-workspace:start -->"
MARKER_END="<!-- agents-workspace:end -->"
GROK="${GROK_HOME:-$HOME/.grok}"
CODEX="${CODEX_HOME:-$HOME/.codex}"
DRY_RUN=false
COUNT=0

usage() {
  cat <<EOF
Usage: uninstall.sh [--dry-run] [--help]

Removes from every supported tool:
  - this project's skills (${SKILLS[*]})
  - agent profiles from this installer and agents from earlier Agency installs
  - the managed boot-policy block (the rest of each instruction file stays)

Options:
  --dry-run   List what would be removed without removing anything
  --help      Show this help
EOF
  exit 0
}

show() { printf '%s\n' "$(sed "s|^${HOME}|~|" <<<"$1")"; }

remove() {
  COUNT=$((COUNT + 1))
  if $DRY_RUN; then
    show "would remove: $1"
  else
    rm -rf -- "$1" && show "removed: $1"
  fi
}

for arg in "$@"; do
  case "$arg" in
    --dry-run) DRY_RUN=true ;;
    --help|-h) usage ;;
    *) printf 'Unknown option: %s\n' "$arg" >&2; usage ;;
  esac
done

# 1. Skills shipped by this project.
for d in "$HOME/.claude/skills" "$HOME/.agents/skills" "$HOME/.copilot/skills" \
         "$HOME/.gemini/config/skills" "$HOME/.gemini/antigravity/skills" \
         "$GROK/skills" "$HOME/.config/opencode/skills"; do
  for s in "${SKILLS[@]}"; do
    [[ -e "$d/$s" && ! -L "$d/$s" ]] && remove "$d/$s"
  done
done

# 2. Agent files found by their markers. Antigravity Agency agents are skill
#    folders, so the folder goes.
while IFS= read -r f; do
  [[ -n "$f" ]] || continue
  if [[ "$(basename "$f")" == "SKILL.md" ]]; then remove "$(dirname "$f")"; else remove "$f"; fi
done < <(grep -rlE "$AGENT_MARKERS" \
  "$HOME/.claude/agents" "$HOME/.copilot/agents" "$HOME/.github/agents" \
  "$HOME/.config/opencode/agents" "$GROK/agents" "$CODEX/agents" \
  "$HOME/.gemini/config/agents" "$HOME/.gemini/config/skills" 2>/dev/null)

# 3. Boot policy: strip only the managed block; delete files left empty.
for f in "$HOME/.claude/CLAUDE.md" "$CODEX/AGENTS.md" "$GROK/AGENTS.md" \
         "$HOME/.config/opencode/AGENTS.md" "$HOME/.gemini/GEMINI.md"; do
  [[ -f "$f" ]] && grep -qF "$MARKER_START" "$f" || continue
  COUNT=$((COUNT + 1))
  if $DRY_RUN; then
    show "would remove managed block: $f"
    continue
  fi
  awk -v s="$MARKER_START" -v e="$MARKER_END" \
    'index($0, s) {skip = 1} !skip {print} index($0, e) {skip = 0}' "$f" > "$f.tmp" && mv "$f.tmp" "$f"
  if grep -q '[^[:space:]]' "$f"; then
    show "removed managed block: $f"
  else
    rm -f -- "$f" && show "removed empty file: $f"
  fi
done
copilot="$HOME/.copilot/instructions/agents-workspace.instructions.md"
[[ -f "$copilot" ]] && remove "$copilot"

if $DRY_RUN; then
  printf '%s item(s) would be removed. Run without --dry-run to remove them.\n' "$COUNT"
else
  printf '%s item(s) removed.\n' "$COUNT"
fi
printf 'Codex copies of earlier Agency agents (~/.codex/agents/*.toml) carry no marker; remove them by name.\n'
