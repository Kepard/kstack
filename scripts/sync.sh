#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
MANIFEST="${ROOT_DIR}/stack.json"

DRY_RUN=false
AGENT=""
CMD=""

usage() {
  cat <<'EOF'
Usage: ./scripts/sync.sh [options] <command>

Manage kstack skills via `npx skills` (installs globally to ~/.agents/skills).

Commands:
  install    Install all active skills from stack.json (and local ./skills if present)
  update     Update all tracked global skills to their latest upstream versions
  prune      Uninstall deprecated skills listed in stack.json
  list       List globally installed skills

Options:
  --dry-run          Print commands without executing them
  -a, --agent <name> Target a specific agent (passed to `npx skills`, e.g. claude-code, cursor)
  -h, --help         Show this help message
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --dry-run)
      DRY_RUN=true
      shift
      ;;
    -a|--agent)
      if [[ $# -lt 2 ]]; then
        echo "Error: --agent requires a value" >&2
        exit 1
      fi
      AGENT="$2"
      shift 2
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    install|update|prune|list)
      CMD="$1"
      shift
      ;;
    *)
      echo "Unknown argument: $1" >&2
      usage >&2
      exit 1
      ;;
  esac
done

if [[ -z "$CMD" ]]; then
  usage >&2
  exit 1
fi

run() {
  if [[ "$DRY_RUN" == true ]]; then
    printf '[dry-run]'
    printf ' %q' "$@"
    printf '\n'
  else
    "$@"
  fi
}

parse_manifest() {
  local section="$1"
  node -e '
    const fs = require("fs");
    const data = JSON.parse(fs.readFileSync(process.argv[1], "utf8"));
    const entries = data[process.argv[2]] || [];
    for (const entry of entries) {
      if (!entry.skills || entry.skills.length === 0) continue;
      console.log(entry.source + "\t" + entry.skills.join("\t"));
    }
  ' "$MANIFEST" "$section"
}

AGENT_ARGS=()
if [[ -n "$AGENT" ]]; then
  AGENT_ARGS=(-a "$AGENT")
fi

case "$CMD" in
  install)
    while IFS=$'\t' read -r -u 3 source skills_rest; do
      [[ -z "$source" ]] && continue
      IFS=$'\t' read -r -a skill_list <<< "$skills_rest"
      run npx --yes skills add "$source" -g -y "${AGENT_ARGS[@]}" -s "${skill_list[@]}"
    done 3< <(parse_manifest "skills")

    # Install local original skills from ./skills if any exist
    if compgen -G "${ROOT_DIR}/skills/*/SKILL.md" > /dev/null; then
      run npx --yes skills add "${ROOT_DIR}" -g -y "${AGENT_ARGS[@]}" -s '*'
    fi
    ;;

  update)
    run npx --yes skills update -g -y
    ;;

  prune)
    deprecated_skills=()
    while IFS=$'\t' read -r _source skills_rest; do
      [[ -z "$skills_rest" ]] && continue
      IFS=$'\t' read -r -a skill_list <<< "$skills_rest"
      deprecated_skills+=("${skill_list[@]}")
    done < <(parse_manifest "deprecated")

    if [[ ${#deprecated_skills[@]} -eq 0 ]]; then
      echo "No deprecated skills listed in stack.json."
      exit 0
    fi
    run npx --yes skills remove -g -y "${AGENT_ARGS[@]}" -s "${deprecated_skills[@]}"
    ;;

  list)
    run npx --yes skills ls -g "${AGENT_ARGS[@]}"
    ;;
esac
