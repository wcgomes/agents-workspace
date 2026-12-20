#!/usr/bin/env bash
#
# install.sh -- Install agents-workspace skills, agent profiles, and boot policy into your AI tools
#
# Always downloads GitHub main.zip (never installs from the local working tree).
# Installs skills from templates/skills, agent profiles from templates/agents, and
# boot policy from templates/AGENTS.md inside the archive to Antigravity, Claude
# Code, Codex, Copilot, Grok Build, and OpenCode.
#
# Boot policy is installed to each tool's global instruction file, upserted between
# <!-- agents-workspace:start --> and <!-- agents-workspace:end --> markers so
# existing user content outside the block is preserved. Agent profiles never
# overwrite an agent file that this installer did not create.
#
# Usage:
#   ./install.sh [--antigravity|--claude|--codex|--copilot|--grok|--opencode|--all] [--list] [--help]
#
# Install directly:
#   curl -sL https://raw.githubusercontent.com/wcgomes/agents-workspace/main/tools/install.sh | bash

set -euo pipefail

REPO_URL="https://github.com/wcgomes/agents-workspace/archive/refs/heads/main.zip"
REPO_NAME="agents-workspace-main"
ALL_TOOLS=(antigravity claude codex copilot grok opencode)
MARKER_START="<!-- agents-workspace:start -->"
MARKER_END="<!-- agents-workspace:end -->"
# Ownership marker written into every installed agent profile. Existing agent
# files without it belong to the user (or another installer) and are never overwritten.
AGENT_MARKER="agents-workspace:agent"
# Paths removed upstream, relative to each target's skills dir; deleted on
# install. A dir entry is a retired skill; a file entry is a file deleted from a
# still-shipped skill (installs copy over existing dirs, so it would linger).
# Entries are plain relative paths: no leading or trailing slash, no . or .. segments.
RETIRED_PATHS=(
  wiki-query
  skill-builder
  spec-builder
  orchestrate/references/effort.md
  orchestrate/references/team-templates.md
  orchestrate/references/confirmation.md
  orchestrate/references/review-loop.md
)

if [[ -t 1 && -z "${NO_COLOR:-}" && "${TERM:-}" != "dumb" ]]; then
  C_GREEN='\033[0;32m'
  C_YELLOW='\033[1;33m'
  C_RED='\033[0;31m'
  C_CYAN='\033[0;36m'
  C_BOLD='\033[1m'
  C_DIM='\033[2m'
  C_RESET='\033[0m'
else
  C_GREEN=''; C_YELLOW=''; C_RED=''; C_CYAN=''; C_BOLD=''; C_DIM=''; C_RESET=''
fi

ok()   { printf "${C_GREEN}[OK]${C_RESET}  %s\n" "$*"; }
warn() { printf "${C_YELLOW}[!!]${C_RESET}  %s\n" "$*"; }
err()  { printf "${C_RED}[ERR]${C_RESET} %s\n" "$*" >&2; }
info() { printf "${C_CYAN}[--]${C_RESET}  %s\n" "$*"; }

usage() {
  cat <<EOF
Usage: install.sh [options]

Options:
  --antigravity       Install only for Antigravity
  --claude            Install only for Claude Code
  --codex             Install only for Codex
  --copilot           Install only for Copilot
  --grok              Install only for Grok Build
  --opencode          Install only for OpenCode
  --all               Install to all detected tools (default)
  --list              List available skills without installing
  --help              Show this help

Installs for each selected tool:
  - Skills from templates/skills (global skill dirs)
  - Agent profiles from templates/agents (global agent dirs, native format)
  - Boot policy from templates/AGENTS.md (global instruction files, marker-upsert)

Global boot policy destinations:
  Antigravity   ~/.gemini/GEMINI.md
  Claude Code   ~/.claude/CLAUDE.md
  Codex         ~/.codex/AGENTS.md   (or \$CODEX_HOME/AGENTS.md)
  Copilot       ~/.copilot/instructions/agents-workspace.instructions.md
  Grok Build    ~/.grok/AGENTS.md
  OpenCode      ~/.config/opencode/AGENTS.md

Examples:
  install.sh              # Interactive mode
  install.sh --all         # Install to all detected tools
  install.sh --antigravity # Install only for Antigravity
  install.sh --claude      # Install only for Claude Code
  install.sh --list         # List available skills

Install directly:
  curl -sL https://raw.githubusercontent.com/wcgomes/agents-workspace/main/tools/install.sh | bash
EOF
  exit 0
}

detect_opencode()    { [[ -d "${HOME}/.config/opencode" ]] || command -v opencode >/dev/null 2>&1; }
detect_claude()      { [[ -d "${HOME}/.claude" ]] || command -v claude >/dev/null 2>&1; }
detect_copilot()    { [[ -d "${HOME}/.copilot" ]] || command -v code >/dev/null 2>&1; }
detect_antigravity(){ [[ -d "${HOME}/.gemini/antigravity" || -d "${HOME}/.gemini/antigravity-cli" || -d "${HOME}/.gemini/config" ]] || command -v agy >/dev/null 2>&1 || command -v gemini >/dev/null 2>&1; }
detect_grok()        { [[ -d "${GROK_HOME:-$HOME/.grok}" ]] || command -v grok >/dev/null 2>&1; }
detect_codex()       { [[ -d "$(codex_home)" ]] || command -v codex >/dev/null 2>&1; }

is_detected() {
  case "$1" in
    opencode)    detect_opencode    ;;
    claude)      detect_claude      ;;
    copilot)    detect_copilot     ;;
    antigravity) detect_antigravity ;;
    grok)        detect_grok        ;;
    codex)       detect_codex       ;;
    *)           return 1 ;;
  esac
}

tool_label() {
  case "$1" in
    opencode)    printf "%-12s  %s" "OpenCode"    "~/.config/opencode/skills"     ;;
    claude)      printf "%-12s  %s" "Claude Code"  "~/.claude/skills"              ;;
    copilot)     printf "%-12s  %s" "Copilot"     "~/.copilot/skills"            ;;
    antigravity) printf "%-12s  %s" "Antigravity"  "~/.gemini/config/skills"        ;;
    grok)        printf "%-12s  %s" "Grok Build"   "~/.grok/skills"                ;;
    codex)       printf "%-12s  %s" "Codex"       "~/.agents/skills"              ;;
  esac
}

grok_home() { echo "${GROK_HOME:-$HOME/.grok}"; }
codex_home() { echo "${CODEX_HOME:-$HOME/.codex}"; }

# Global boot-policy file per tool (docs-aligned).
boot_policy_dest() {
  case "$1" in
    opencode)    echo "${HOME}/.config/opencode/AGENTS.md" ;;
    claude)      echo "${HOME}/.claude/CLAUDE.md" ;;
    copilot)     echo "${HOME}/.copilot/instructions/agents-workspace.instructions.md" ;;
    antigravity) echo "${HOME}/.gemini/GEMINI.md" ;;
    grok)        echo "$(grok_home)/AGENTS.md" ;;
    codex)       echo "$(codex_home)/AGENTS.md" ;;
    *)           return 1 ;;
  esac
}

# Ensure template body is wrapped in managed markers.
ensure_marked_block() {
  local src="$1"
  local out="$2"
  local body
  body="$(cat "$src")"

  if grep -qF "$MARKER_START" <<<"$body" && grep -qF "$MARKER_END" <<<"$body"; then
    printf '%s\n' "$body" > "$out"
  else
    {
      printf '%s\n' "$MARKER_START"
      printf '%s\n' "$body"
      printf '%s\n' "$MARKER_END"
    } > "$out"
  fi
}

# Upsert managed block into dest. Returns: created | updated | appended | replaced
upsert_marked_block() {
  local dest="$1"
  local block_file="$2"
  local dest_dir
  dest_dir="$(dirname "$dest")"
  mkdir -p "$dest_dir"

  if [[ ! -f "$dest" ]]; then
    cp "$block_file" "$dest"
    echo "created"
    return 0
  fi

  if grep -qF "$MARKER_START" "$dest" && grep -qF "$MARKER_END" "$dest"; then
    local tmp
    tmp="$(mktemp)"
    awk -v start="$MARKER_START" -v end="$MARKER_END" -v bf="$block_file" '
      BEGIN {
        while ((getline line < bf) > 0) {
          block = block line ORS
        }
        close(bf)
        mode = "before"
      }
      index($0, start) && mode == "before" {
        printf "%s", block
        mode = "skip"
        next
      }
      index($0, end) && mode == "skip" {
        mode = "after"
        next
      }
      mode != "skip" { print }
    ' "$dest" > "$tmp"
    mv "$tmp" "$dest"
    echo "updated"
    return 0
  fi

  {
    printf '\n'
    cat "$block_file"
  } >> "$dest"
  echo "appended"
}

# Install boot policy for one tool. Prints "ok" or "skip".
install_boot_policy() {
  local tool="$1"
  local template="$2"
  local dest block_file status
  dest="$(boot_policy_dest "$tool")" || return 1

  block_file="$(mktemp)"
  ensure_marked_block "$template" "$block_file"

  # Copilot expects *.instructions.md with applyTo frontmatter.
  if [[ "$tool" == "copilot" ]]; then
    local copilot_block
    copilot_block="$(mktemp)"
    {
      printf '%s\n' '---'
      printf '%s\n' "name: 'agents-workspace'"
      printf '%s\n' "description: 'Agents Workspace boot policy (managed by install.sh)'"
      printf '%s\n' "applyTo: '**'"
      printf '%s\n' '---'
      cat "$block_file"
    } > "$copilot_block"
    # Dedicated managed file — full replace is safe.
    mkdir -p "$(dirname "$dest")"
    cp "$copilot_block" "$dest"
    rm -f "$block_file" "$copilot_block"
    echo "replaced"
    return 0
  fi

  status="$(upsert_marked_block "$dest" "$block_file")"
  rm -f "$block_file"
  echo "$status"
}

# --- Agent profiles -----------------------------------------------------------
# Sources in templates/agents/<name>.md carry single-line `name:` and
# `description:` frontmatter (plain or quoted) and a portable Markdown body.
# Each tool gets its native agent format. Profiles carry no model or effort:
# the boot policy sets both on every dispatch.

# First matching frontmatter scalar; strips one outer quote pair.
agent_field() {
  awk -v k="$1" '
    NR == 1 && $0 != "---" { exit }
    NR > 1 && $0 == "---" { exit }
    NR > 1 && index($0, k ": ") == 1 {
      v = substr($0, length(k) + 3)
      if (v ~ /^".*"$/) { v = substr(v, 2, length(v) - 2); gsub(/\\"/, "\"", v) }
      else if (v ~ /^\047.*\047$/) { v = substr(v, 2, length(v) - 2); gsub(/\047\047/, "\047", v) }
      print v
      exit
    }
  ' "$2"
}

# Body after the frontmatter block.
agent_body() {
  awk 'NR == 1 && $0 == "---" { fm = 1; next } fm && $0 == "---" { fm = 0; next } !fm { print }' "$1"
}

yaml_sq() { printf "'%s'" "$(printf '%s' "$1" | sed "s/'/''/g")"; }
toml_basic() { printf '"%s"' "$(printf '%s' "$1" | sed 's/\\/\\\\/g; s/"/\\"/g')"; }

# Native agent file per tool.
agent_dest() {
  local tool="$1" name="$2"
  case "$tool" in
    claude)      echo "${HOME}/.claude/agents/${name}.md" ;;
    codex)       echo "$(codex_home)/agents/${name}.toml" ;;
    copilot)     echo "${HOME}/.copilot/agents/${name}.agent.md" ;;
    antigravity) echo "${HOME}/.gemini/config/agents/${name}.md" ;;
    grok)        echo "$(grok_home)/agents/${name}.md" ;;
    opencode)    echo "${HOME}/.config/opencode/agents/${name}.md" ;;
    *)           return 1 ;;
  esac
}

# True when dest is absent or carries this installer's ownership marker.
agent_dest_ours() { [[ ! -e "$1" ]] || grep -qF "$AGENT_MARKER" "$1"; }

# Render one profile in a tool's format. Host-enforced limits are added only
# where the host documents them; elsewhere the profile body and boot policy
# carry the rule.
render_agent() {
  local tool="$1" src="$2" out="$3"
  local name description body readonly=false skill=""
  name="$(agent_field name "$src")"
  description="$(agent_field description "$src")"
  body="$(agent_body "$src")"
  [[ -n "$name" && -n "$description" && -n "$body" ]] || return 1
  case "$name" in reviewer|researcher) readonly=true ;; esac
  case "$name" in builder) skill="build" ;; reviewer) skill="review" ;; esac

  if [[ "$tool" == "codex" ]]; then
    [[ "$body" != *"'''"* ]] || return 1
    {
      printf '# %s\n' "$AGENT_MARKER"
      printf 'name = %s\n' "$(toml_basic "$name")"
      printf 'description = %s\n' "$(toml_basic "$description")"
      printf "developer_instructions = '''\n%s\n'''\n" "$body"
    } > "$out"
    return 0
  fi

  {
    printf '%s\n' '---'
    case "$tool" in
      claude)
        printf 'name: %s\n' "$name"
        printf 'description: %s\n' "$(yaml_sq "$description")"
        if $readonly; then
          printf '%s\n' 'disallowedTools: Agent, Write, Edit, NotebookEdit'
        else
          printf '%s\n' 'disallowedTools: Agent'
        fi
        if [[ -n "$skill" ]]; then
          printf '%s\n' 'skills:' "  - ${skill}"
        fi
        ;;
      copilot)
        printf 'name: %s\n' "$name"
        printf 'description: %s\n' "$(yaml_sq "$description")"
        [[ "$name" == "researcher" ]] && printf '%s\n' 'tools: ["read", "search"]'
        ;;
      antigravity)
        printf 'name: %s\n' "$name"
        printf 'description: %s\n' "$(yaml_sq "$description")"
        printf '%s\n' 'subagent: true'
        printf '%s\n' 'mainAgent: false'
        ;;
      grok)
        printf 'name: %s\n' "$name"
        printf 'description: %s\n' "$(yaml_sq "$description")"
        ;;
      opencode)
        printf 'description: %s\n' "$(yaml_sq "$description")"
        printf '%s\n' 'mode: subagent'
        if $readonly; then
          printf '%s\n' 'permissions:' '  - action: edit' '    resource: "*"' '    effect: deny'
        fi
        ;;
    esac
    printf '%s\n' '---'
    printf '%s\n' "$body"
    printf '\n<!-- %s -->\n' "$AGENT_MARKER"
  } > "$out"
}

# Install agent profiles for one tool. Prints the installed count on stdout;
# logs go to stderr because callers capture stdout.
install_agents() {
  local tool="$1" src="$2"
  local count=0 f name dest tmp
  if [[ ! -d "$src" ]]; then
    echo 0
    return 0
  fi
  for f in "$src"/*.md; do
    [[ -f "$f" ]] || continue
    name="$(agent_field name "$f")"
    if [[ ! "$name" =~ ^[a-z][a-z0-9-]*$ ]]; then
      warn "Skipped agent profile with invalid name: $(basename "$f")" >&2
      continue
    fi
    dest="$(agent_dest "$tool" "$name")" || continue
    if ! agent_dest_ours "$dest"; then
      warn "Kept existing agent not created by this installer -> $(sed "s|^${HOME}|~|" <<<"$dest")" >&2
      continue
    fi
    mkdir -p "$(dirname "$dest")"
    tmp="$(mktemp)"
    if render_agent "$tool" "$f" "$tmp"; then
      chmod 644 "$tmp"
      mv "$tmp" "$dest"
      (( count++ )) || true
    else
      rm -f "$tmp"
      warn "Could not render agent profile $name for $tool" >&2
    fi
  done
  echo "$count"
}

# Remove retired skill dirs and files from a skill dest base. Logs to stderr
# because callers capture stdout as the installed-skill count.
remove_retired_paths() {
  local dest_base="$1"
  local rel path parent rm_flags
  [[ -n "$dest_base" ]] || return 0
  for rel in ${RETIRED_PATHS[@]+"${RETIRED_PATHS[@]}"}; do
    [[ -n "$rel" ]] || continue
    case "$rel" in
      /*|*/|.|..|./*|../*|*/.|*/..|*/./*|*/../*|*//*) continue ;;
    esac
    path="${dest_base:?}/$rel"
    [[ -L "$path" ]] && continue
    # Skip if any dir between dest_base and the path is a symlink, so removal
    # never reaches outside the skills dir.
    parent="$(dirname "$rel")"
    while [[ "$parent" != "." ]]; do
      [[ -L "$dest_base/$parent" ]] && continue 2
      parent="$(dirname "$parent")"
    done
    if [[ -d "$path" ]]; then
      rm_flags="-rf"
    elif [[ -f "$path" ]]; then
      rm_flags="-f"
    else
      continue
    fi
    if rm "$rm_flags" -- "$path"; then
      info "Removed retired path -> $(sed "s|^${HOME}|~|" <<<"$path")" >&2
    else
      warn "Could not remove retired path -> $(sed "s|^${HOME}|~|" <<<"$path")" >&2
    fi
  done
}

install_opencode_ours() {
  local src="$1"
  local dest_base="${HOME}/.config/opencode/skills"
  local count=0
  mkdir -p "$dest_base"
  remove_retired_paths "$dest_base"
  for skill_dir in "$src"/*/; do
    [[ -f "$skill_dir/SKILL.md" ]] || continue
    local name; name="$(basename "$skill_dir")"
    mkdir -p "$dest_base/$name"
    cp -rf "$skill_dir"* "$dest_base/$name/"
    (( count++ )) || true
  done
  echo "$count"
}

install_claude_ours() {
  local src="$1"
  local dest_base="${HOME}/.claude/skills"
  local count=0
  mkdir -p "$dest_base"
  remove_retired_paths "$dest_base"
  for skill_dir in "$src"/*/; do
    [[ -f "$skill_dir/SKILL.md" ]] || continue
    local name; name="$(basename "$skill_dir")"
    mkdir -p "$dest_base/$name"
    cp -rf "$skill_dir"* "$dest_base/$name/"
    (( count++ )) || true
  done
  echo "$count"
}

install_copilot_ours() {
  local src="$1"
  local dest_base="${HOME}/.copilot/skills"
  local count=0
  mkdir -p "$dest_base"
  remove_retired_paths "$dest_base"
  for skill_dir in "$src"/*/; do
    [[ -f "$skill_dir/SKILL.md" ]] || continue
    local name; name="$(basename "$skill_dir")"
    mkdir -p "$dest_base/$name"
    cp -rf "$skill_dir"* "$dest_base/$name/"
    (( count++ )) || true
  done
  echo "$count"
}

install_antigravity_ours() {
  local src="$1"
  local dest_base="${HOME}/.gemini/config/skills"
  local count=0
  mkdir -p "$dest_base"
  remove_retired_paths "$dest_base"
  for skill_dir in "$src"/*/; do
    [[ -f "$skill_dir/SKILL.md" ]] || continue
    local name; name="$(basename "$skill_dir")"
    mkdir -p "$dest_base/$name"
    cp -rf "$skill_dir"* "$dest_base/$name/"
    (( count++ )) || true
  done
  echo "$count"
}

install_grok_ours() {
  local src="$1"
  local dest_base="$(grok_home)/skills"
  local count=0
  mkdir -p "$dest_base"
  remove_retired_paths "$dest_base"
  for skill_dir in "$src"/*/; do
    [[ -f "$skill_dir/SKILL.md" ]] || continue
    local name; name="$(basename "$skill_dir")"
    mkdir -p "$dest_base/$name"
    cp -rf "$skill_dir"* "$dest_base/$name/"
    (( count++ )) || true
  done
  echo "$count"
}

# Codex user skills live in ~/.agents/skills. ~/.codex/skills remains a
# deprecated compatibility root and is not the install destination.
install_codex_ours() {
  local src="$1"
  local dest_base="${HOME}/.agents/skills"
  local count=0
  mkdir -p "$dest_base"
  remove_retired_paths "$dest_base"
  for skill_dir in "$src"/*/; do
    [[ -f "$skill_dir/SKILL.md" ]] || continue
    local name; name="$(basename "$skill_dir")"
    mkdir -p "$dest_base/$name"
    cp -rf "$skill_dir"* "$dest_base/$name/"
    (( count++ )) || true
  done
  echo "$count"
}

list_skills() {
  local src="$1"
  local count=0
  echo ""
  echo "Available skills:"
  echo ""
  for skill_dir in "$src"/*/SKILL.md; do
    [[ -f "$skill_dir" ]] || continue
    local name; name="$(basename "$(dirname "$skill_dir")")"
    echo "  - $name"
    (( count++ )) || true
  done
  echo ""
  echo "Total: $count skills"
  echo ""
}

interactive_select() {
  declare -a selected=()
  declare -a detected_map=()
  local t i

  for t in "${ALL_TOOLS[@]}"; do
    if is_detected "$t" 2>/dev/null; then
      selected+=(1); detected_map+=(1)
    else
      selected+=(0); detected_map+=(0)
    fi
  done

  while true; do
    echo ""
    echo "  +--------------------------------------------------+"
    echo "  |  ${C_BOLD}Skills Installer${C_RESET}                                   |"
    echo "  +--------------------------------------------------+"
    echo "  |  System scan: [*] = detected on this machine    |"
    echo "  |  Installs skills, agent profiles, boot policy   |"
    echo "  |  Your own agent files are never overwritten     |"
    echo "  |                                                  |"
    i=0
    for t in "${ALL_TOOLS[@]}"; do
      local num=$(( i + 1 ))
      local label; label="$(tool_label "$t")"
      local dot chk
      if [[ "${detected_map[$i]}" == "1" ]]; then
        dot="${C_GREEN}[*]${C_RESET}"
      else
        dot="${C_DIM}[ ]${C_RESET}"
      fi
      if [[ "${selected[$i]}" == "1" ]]; then
        chk="${C_GREEN}[x]${C_RESET}"
      else
        chk="${C_DIM}[ ]${C_RESET}"
      fi
      printf "  |  %s  %s)  %s  %-28s|\n" "$chk" "$num" "$dot" "$label"
      (( i++ )) || true
    done
    echo "  |                                                  |"
    echo "  +--------------------------------------------------+"
    echo "  |  [1-${#ALL_TOOLS[@]}] toggle   [a] all   [n] none   |"
    echo "  |  [d] detected   [q] quit   [Enter] install        |"
    echo "  +--------------------------------------------------+"
    echo ""
    printf "  >> "
    read -r input </dev/tty

    case "$input" in
      q|Q) echo ""; ok "Aborted."; exit 0 ;;
      a|A) for (( j=0; j<${#ALL_TOOLS[@]}; j++ )); do selected[$j]=1; done ;;
      n|N) for (( j=0; j<${#ALL_TOOLS[@]}; j++ )); do selected[$j]=0; done ;;
      d|D) for (( j=0; j<${#ALL_TOOLS[@]}; j++ )); do selected[$j]="${detected_map[$j]}"; done ;;
      "")
        local any=false
        for s in "${selected[@]}"; do [[ "$s" == "1" ]] && any=true && break; done
        if $any; then
          SELECTED_TOOLS=()
          i=0
          for t in "${ALL_TOOLS[@]}"; do
            [[ "${selected[$i]}" == "1" ]] && SELECTED_TOOLS+=("$t")
            (( i++ )) || true
          done
          break
        else
          warn "Nothing selected -- pick a tool or press q to quit."
          sleep 1
        fi ;;
      *)
        local toggled=false
        for num in $input; do
          if [[ "$num" =~ ^[0-9]+$ ]]; then
            local idx=$(( num - 1 ))
            if (( idx >= 0 && idx < ${#ALL_TOOLS[@]} )); then
              if [[ "${selected[$idx]}" == "1" ]]; then
                selected[$idx]=0
              else
                selected[$idx]=1
              fi
              toggled=true
            fi
          fi
        done
        if ! $toggled; then
          err "Invalid. Enter 1-${#ALL_TOOLS[@]}, or a command."
          sleep 1
        fi ;;
    esac

    local lines=$(( ${#ALL_TOOLS[@]} + 12 ))
    for (( l=0; l<lines; l++ )); do printf '\033[1A\033[2K'; done
  done
}

main() {
  local selected_tool="all"
  local interactive_mode="auto"
  local list_only=false
  local selected_tools=()
  local explicit_all=false

  while [[ $# -gt 0 ]]; do
    case "$1" in
      --antigravity) selected_tools+=("antigravity"); shift ;;
      --opencode)    selected_tools+=("opencode");    shift ;;
      --claude)      selected_tools+=("claude");       shift ;;
      --copilot)     selected_tools+=("copilot");     shift ;;
      --grok)        selected_tools+=("grok");        shift ;;
      --codex)       selected_tools+=("codex");       shift ;;
      --all)         selected_tool="all";             explicit_all=true; shift ;;
      # Removed agency-agents options: accepted and ignored so old commands still run.
      --no-agency)
        warn "--no-agency is obsolete: agency-agents is no longer installed."
        shift ;;
      --division)
        warn "--division is obsolete: agency-agents is no longer installed."
        if [[ -n "${2:-}" && "${2:-}" != --* ]]; then shift 2; else shift; fi ;;
      --list)        list_only=true;                  shift ;;
      --help|-h)    usage ;;
      *)             err "Unknown option: $1"; usage ;;
    esac
  done

  local tmp_dir
  tmp_dir="$(mktemp -d)"
  local tmp_zip="${tmp_dir}/archive.zip"
  trap "rm -rf '$tmp_dir'" EXIT

  info "Downloading agents-workspace..."
  if ! curl -sL "$REPO_URL" -o "$tmp_zip" 2>/dev/null; then
    err "Failed to download agents-workspace archive."
    exit 1
  fi

  if ! unzip -q "$tmp_zip" -d "$tmp_dir" 2>/dev/null; then
    err "Failed to extract agents-workspace archive."
    exit 1
  fi

  local src="${tmp_dir}/${REPO_NAME}/templates/skills"
  local agents_src="${tmp_dir}/${REPO_NAME}/templates/agents"
  local agents_template="${tmp_dir}/${REPO_NAME}/templates/AGENTS.md"
  if [[ ! -d "$src" ]]; then
    err "Skills directory not found in agents-workspace archive."
    exit 1
  fi
  if [[ ! -f "$agents_template" ]]; then
    err "Boot policy template not found: templates/AGENTS.md"
    exit 1
  fi

  if [[ "$list_only" == "true" ]]; then
    list_skills "$src"
    exit 0
  fi

  if $explicit_all; then
    for t in "${ALL_TOOLS[@]}"; do
      if is_detected "$t" 2>/dev/null; then
        selected_tools+=("$t")
      fi
    done
  elif [[ ${#selected_tools[@]} -gt 0 ]]; then
    :
  elif [[ "$interactive_mode" == "auto" && -t 0 && -t 1 ]]; then
    interactive_select
    selected_tools=(${SELECTED_TOOLS[@]+"${SELECTED_TOOLS[@]}"})
  else
    for t in "${ALL_TOOLS[@]}"; do
      if is_detected "$t" 2>/dev/null; then
        selected_tools+=("$t")
      fi
    done
  fi

  if [[ ${#selected_tools[@]} -eq 0 ]]; then
    err "No tools selected or detected."
    echo ""
    info "Run with --antigravity, --claude, --codex, --copilot, --grok, --opencode, or --all to force install."
    info "Available tools: ${ALL_TOOLS[*]}"
    exit 1
  fi

  echo ""
  echo "=============================================="
  echo "  Installing our skills..."
  echo "=============================================="
  echo ""

  local our_count_opencode=0
  local our_count_claude=0
  local our_count_copilot=0
  local our_count_antigravity=0
  local our_count_grok=0
  local our_count_codex=0
  local boot_status_opencode=""
  local boot_status_claude=""
  local boot_status_copilot=""
  local boot_status_antigravity=""
  local boot_status_grok=""
  local boot_status_codex=""

  for t in "${selected_tools[@]}"; do
    case "$t" in
      opencode)    our_count_opencode=$(install_opencode_ours "$src")    ;;
      claude)      our_count_claude=$(install_claude_ours "$src")      ;;
      copilot)    our_count_copilot=$(install_copilot_ours "$src")     ;;
      antigravity) our_count_antigravity=$(install_antigravity_ours "$src")   ;;
      grok)        our_count_grok=$(install_grok_ours "$src")          ;;
      codex)       our_count_codex=$(install_codex_ours "$src")        ;;
    esac
  done

  echo ""
  echo "=============================================="
  echo "  Installing boot policy (global)..."
  echo "=============================================="
  echo ""

  for t in "${selected_tools[@]}"; do
    local status dest_disp
    status="$(install_boot_policy "$t" "$agents_template")"
    case "$t" in
      opencode)    boot_status_opencode="$status" ;;
      claude)      boot_status_claude="$status" ;;
      copilot)     boot_status_copilot="$status" ;;
      antigravity) boot_status_antigravity="$status" ;;
      grok)        boot_status_grok="$status" ;;
      codex)       boot_status_codex="$status" ;;
    esac
    dest_disp="$(boot_policy_dest "$t" | sed "s|^${HOME}|~|")"
    ok "boot policy ($status) -> $dest_disp"
  done

  echo ""
  echo "=============================================="
  echo "  Installing agent profiles (global)..."
  echo "=============================================="
  echo ""

  local -a agent_lines=()
  if [[ ! -d "$agents_src" ]]; then
    warn "Agent profiles not found in archive: templates/agents"
  fi
  for t in "${selected_tools[@]}"; do
    local acount adir
    acount="$(install_agents "$t" "$agents_src")"
    adir="$(dirname "$(agent_dest "$t" x)" | sed "s|^${HOME}|~|")/"
    agent_lines+=("$acount agents -> $adir")
    ok "$acount agents -> $adir"
  done

  echo ""
  echo "=============================================="
  echo "  Summary"
  echo "=============================================="
  echo ""

  echo "  skills:"
  for t in "${selected_tools[@]}"; do
    local count=0
    local dest=""
    case "$t" in
      opencode)
        count="$our_count_opencode"
        dest="~/.config/opencode/skills/"
        ;;
      claude)
        count="$our_count_claude"
        dest="~/.claude/skills/"
        ;;
      copilot)
        count="$our_count_copilot"
        dest="~/.copilot/skills/"
        ;;
      antigravity)
        count="$our_count_antigravity"
        dest="~/.gemini/config/skills/"
        ;;
      grok)
        count="$our_count_grok"
        dest="$(grok_home)/skills/"
        dest="${dest/#$HOME/~}"
        ;;
      codex)
        count="$our_count_codex"
        dest="~/.agents/skills/"
        ;;
    esac
    ok "$count skills -> $dest"
  done

  echo ""
  echo "  boot policy (global, marker-upsert):"
  for t in "${selected_tools[@]}"; do
    local bdest bstatus="?"
    bdest="$(boot_policy_dest "$t" | sed "s|^${HOME}|~|")"
    case "$t" in
      opencode)    bstatus="$boot_status_opencode" ;;
      claude)      bstatus="$boot_status_claude" ;;
      copilot)     bstatus="$boot_status_copilot" ;;
      antigravity) bstatus="$boot_status_antigravity" ;;
      grok)        bstatus="$boot_status_grok" ;;
      codex)       bstatus="$boot_status_codex" ;;
    esac
    ok "${bstatus:-?} -> $bdest"
  done

  echo ""
  echo "  agent profiles (global):"
  local line
  for line in ${agent_lines[@]+"${agent_lines[@]}"}; do
    ok "$line"
  done
  echo ""
}

main "$@"
