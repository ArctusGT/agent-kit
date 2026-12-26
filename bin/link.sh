#!/usr/bin/env bash
# Symlink kit entries into a project. Run from the project root.
#
#   .agents/bin/link.sh --list
#   .agents/bin/link.sh tdd intent code-review
#   .agents/bin/link.sh --all
#   .agents/bin/link.sh --group ansible
#   .agents/bin/link.sh --group hooks
#   .agents/bin/link.sh --prune
#
# A real file already at the target is a deliberate local override: it is
# reported and left alone. A symlink is re-pointed, so re-running is safe.
#
# --prune removes the links into the kit whose target the kit no longer has,
# and prints each. Real files and links pointing elsewhere are left alone.
# It also removes each hook entry from .claude/settings.json whose command runs
# a script under the kit's hooks/ in the form the wiring writes, and that the
# kit no longer has, and prints each; an event left empty goes too, and so does
# "hooks" if nothing is left under it. Every other entry and key keeps its
# value; jq rewrites the file. Needs jq for the hook entries.
# --list shows such a link or hook entry under "gone".
#
# A .claude/settings.json that exists but does not parse is named in one line
# and never repaired. --list shows the hooks' wiring as unknown, --prune
# still prunes the links and skips the hook entries, and wiring a hook
# leaves the file as it was and exits 1, which stops a run at the first hook
# that cannot be wired. Needs jq to tell.
#
# Hooks are not symlinked. Each hook's header carries its "Wire it up" entry,
# which is merged into the project's .claude/settings.json; an event that
# already runs the hook's command is left alone. Wiring a hook needs jq.
# --all wires every hook along with the rest. Wiring sweep-scratch also lists
# .scratch/, .research/ and CLAUDE.local.md in the project's .gitignore, once.
#
# Run from the kit's own root, the kit is its own project: it makes the
# `.agents` symlink to `.`, so every `.agents/...` path resolves there, and a
# CLAUDE.md importing AGENTS.md, then links as above, except that sync-kit is
# not wired and the docs, already there, are skipped. All of it is gitignored.
set -euo pipefail

if [ "${1:-}" = "--help" ]; then
  awk 'NR>1 && /^#/ {sub(/^# ?/, ""); print; next} NR>1 {exit}' "$0"
  exit 0
fi

KIT=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
PROJECT=$(pwd)

SELF=0
if [ "$KIT" = "$PROJECT" ]; then
  SELF=1
  ln -sfn . .agents
  [ -e CLAUDE.md ] || echo '@AGENTS.md' > CLAUDE.md
  KIT=$PROJECT/.agents
fi

case "$KIT" in
  "$PROJECT"/*) REL_KIT=${KIT#"$PROJECT"/} ;;
  *) echo "link.sh: the kit must live inside the project. Run this from the project root." >&2; exit 1 ;;
esac

# name -> "<path under the kit>|<path under the project>"
#
# Two things the table below decides rather than records. Generic and ansible
# rules both land in one flat .claude/rules/, so an ansible rule must not take
# a generic rule's name. And docs/agents lands outside .claude/ because the
# skills that read those files look for them at that project path.
locate() {
  local n=$1
  for p in "rules/$n.md|.claude/rules/$n.md" \
           "rules/ansible/$n.md|.claude/rules/$n.md" \
           "skills/$n|.claude/skills/$n" \
           "commands/$n.md|.claude/commands/$n.md" \
           "docs/agents/$n.md|docs/agents/$n.md"; do
    [ -e "$KIT/${p%%|*}" ] && { printf '%s\n' "$p"; return 0; }
  done
  return 1
}

group_names() {
  case $1 in
    rules)    ls "$KIT"/rules/*.md | xargs -n1 basename | sed 's/\.md$//' ;;
    ansible)  ls "$KIT"/rules/ansible/*.md | xargs -n1 basename | sed 's/\.md$//' ;;
    skills)   ls -d "$KIT"/skills/*/ | xargs -n1 basename ;;
    commands) ls "$KIT"/commands/*.md | xargs -n1 basename | sed 's/\.md$//' ;;
    docs)     ls "$KIT"/docs/agents/*.md | xargs -n1 basename | sed 's/\.md$//' ;;
    hooks)    ls "$KIT"/hooks/*.sh | xargs -n1 basename | sed 's/\.sh$//' ;;
    *) echo "link.sh: no group '$1'. Groups: rules ansible skills commands docs hooks" >&2; exit 1 ;;
  esac
}

SETTINGS=.claude/settings.json

# The hook's "Wire it up" lines as one JSON object, with the kit path in its
# command made to match where this project keeps the kit.
hook_entry() {
  awk '/^# Wire it up/ {f=1; next} f && /^#[[:space:]]*$/ {exit} f {sub(/^# ?/, ""); print}' "$1" \
    | sed "s#/\\.agents/hooks/#/$REL_KIT/hooks/#" \
    | { printf '{'; cat; printf '}'; } | jq -c .
}

hook_command() { hook_entry "$KIT/hooks/$1.sh" | jq -r '[.[][].hooks[].command][0]'; }

# missing | valid | unparseable, read once. `jq empty` rather than `jq -e .`,
# because -e exits 1 for a valid `false` or `null`. Without jq nothing can be
# told, so it reads as valid and the callers' own jq checks speak.
if [ ! -f "$SETTINGS" ]; then SETTINGS_STATE=missing
elif command -v jq >/dev/null && ! jq empty "$SETTINGS" >/dev/null 2>&1; then SETTINGS_STATE=unparseable
else SETTINGS_STATE=valid; fi

# The one line about an unparseable file; $1 is what the command did about it.
unparseable_line() { echo "  !  $SETTINGS — does not parse${1:-}"; }

# wired | unwired | unknown, the last when the settings file cannot be read.
hook_state() {
  case $SETTINGS_STATE in
    unparseable) echo unknown ;;
    missing) echo unwired ;;
    *) if jq -e --arg c "$(hook_command "$1")" '[.hooks[]?[]?.hooks[]?.command] | index($c)' "$SETTINGS" >/dev/null
       then echo wired; else echo unwired; fi ;;
  esac
}

# Append each given line to .gitignore unless it is already listed.
ignore_lines() {
  local l
  for l in "$@"; do
    grep -qxF "$l" .gitignore 2>/dev/null && continue
    # A last line with no newline would swallow the appended one.
    [ -s .gitignore ] && [ -n "$(tail -c1 .gitignore)" ] && echo >> .gitignore
    echo "$l" >> .gitignore
    echo "  ->  .gitignore — $l"
  done
}

wire_hook() {
  local n=$1 entry tmp
  command -v jq >/dev/null || { echo "  !  $n — wiring a hook needs jq"; return; }
  [ "$SETTINGS_STATE" = unparseable ] && { unparseable_line; return 1; }
  # sweep-scratch deletes under these, so they must never be committed.
  [ "$n" = sweep-scratch ] && ignore_lines .scratch/ .research/ CLAUDE.local.md
  if [ "$(hook_state "$n")" = wired ]; then echo "  =  $SETTINGS — $n already wired"; return; fi
  entry=$(hook_entry "$KIT/hooks/$n.sh")
  mkdir -p "$(dirname "$SETTINGS")"
  [ -e "$SETTINGS" ] || echo '{}' > "$SETTINGS"
  tmp=$(mktemp)
  jq --argjson e "$entry" \
    'reduce ($e | to_entries[]) as $x (.; .hooks[$x.key] += $x.value)' "$SETTINGS" > "$tmp"
  mv "$tmp" "$SETTINGS"
  echo "  ->  $SETTINGS — $n"
}

link_one() {
  local pair src dst dir depth prefix
  # the kit is its own checkout, so sync-kit has no kit to sync
  [ "$SELF" = 1 ] && [ "$1" = sync-kit ] && return
  [ -f "$KIT/hooks/$1.sh" ] && { wire_hook "$1"; return; }
  pair=$(locate "$1") || { echo "  ?  $1 — not in the kit"; return; }
  src=${pair%%|*}; dst=${pair##*|}
  # in the kit's own root the target is the source itself
  [ "$SELF" = 1 ] && [ "$src" = "$dst" ] && return
  dir=$(dirname "$dst")
  mkdir -p "$dir"
  if [ -e "$dst" ] && [ ! -L "$dst" ]; then
    echo "  =  $dst — local override, left alone"
    return
  fi
  depth=$(printf '%s' "$dir" | tr -cd '/' | wc -c); depth=$((depth + 1))
  prefix=$(for _ in $(seq "$depth"); do printf '../'; done)
  ln -sfn "$prefix$REL_KIT/$src" "$dst"
  echo "  ->  $dst"
}

# Paths of the project's links into the kit whose target no longer exists, in
# the directories link_one links into. All four sit two levels below the
# project root, so a link into the kit starts with ../../<kit>/.
dangling_links() {
  local link
  for link in .claude/rules/* .claude/skills/* .claude/commands/* docs/agents/*; do
    [ -L "$link" ] && [ ! -e "$link" ] || continue
    case "$(readlink "$link")" in ../../"$REL_KIT"/*) printf '%s\n' "$link" ;; esac
  done
}

# The project's hook entries whose command runs a script under the kit's
# hooks/ that no longer exists, in the form link.sh wires, as
# "<event><TAB><command>", one per line.
dangling_hooks() {
  local event cmd script prefix='"$CLAUDE_PROJECT_DIR"/'"$REL_KIT/hooks/"
  [ "$SETTINGS_STATE" = valid ] || return 0
  command -v jq >/dev/null || return 0
  while IFS=$'\t' read -r event cmd; do
    # Only the form hook_entry writes is the kit's; any other path is not ours.
    case $cmd in "$prefix"*) script=${cmd#"$prefix"} ;; *) continue ;; esac
    # The script name ends at the first quote or space after the prefix.
    [ -e "$KIT/hooks/${script%%[\"\' ]*}" ] || printf '%s\t%s\n' "$event" "$cmd"
  done < <(jq -r '.hooks // {} | to_entries[] | .key as $e | .value[]?.hooks[]?
                  | .command // empty | "\($e)\t\(.)"' "$SETTINGS" 2>/dev/null)
}

# Drop the entries running the given commands (a JSON array). A group left
# with no hooks goes, then an event left with no groups, then "hooks" itself.
# Only what held a removed command is touched.
unwire_commands() {
  local out
  out=$(jq --argjson cmds "$1" '
    def is_gone: .command as $c | any($cmds[]; . == $c);
    def has_gone: (.hooks // []) | any(.[]; is_gone);
    .hooks |= with_entries(
      if (.value | any(.[]; has_gone)) then
        .value |= map(if has_gone then (.hooks |= map(select(is_gone | not))) | select(.hooks | length > 0) else . end)
        | select(.value | length > 0)
      else . end)
    | if .hooks == {} then del(.hooks) else . end' "$SETTINGS") || return 1
  # Written in place, so the file keeps its mode.
  printf '%s\n' "$out" > "$SETTINGS"
}

prune() {
  local link pruned_any=0 gone_hooks event cmd
  for link in $(dangling_links); do
    rm "$link"; echo "  x  $link — removed, its kit entry is gone"; pruned_any=1
  done
  if [ "$SETTINGS_STATE" = unparseable ]; then
    unparseable_line ", hook entries skipped"; return
  fi
  gone_hooks=$(dangling_hooks)
  if [ -n "$gone_hooks" ]; then
    unwire_commands "$(printf '%s\n' "$gone_hooks" | cut -f2- | jq -Rsc 'split("\n") | map(select(. != ""))')" ||
      { echo "link.sh: could not rewrite $SETTINGS, hook entries left as they were" >&2; return 1; }
    while IFS=$'\t' read -r event cmd; do
      echo "  x  $SETTINGS — removed $event hook $cmd, its kit script is gone"
    done <<< "$gone_hooks"
    pruned_any=1
  fi
  [ "$pruned_any" = 1 ] || echo "nothing to prune"
}

case "${1:---list}" in
  --list)
    for g in rules ansible skills commands docs; do
      echo "$g:"
      for n in $(group_names "$g"); do
        pair=$(locate "$n"); dst=${pair##*|}
        if [ -L "$dst" ]; then state="linked"
        elif [ -e "$dst" ]; then state="local override"
        else state="-"; fi
        printf '  %-34s %s\n' "$n" "$state"
      done
    done
    echo "hooks:"
    [ "$SETTINGS_STATE" = unparseable ] && unparseable_line
    for n in $(group_names hooks); do
      if ! command -v jq >/dev/null; then state="? (needs jq)"
      else
        case $(hook_state "$n") in
          wired) state="wired" ;;
          unknown) state="? (settings unparseable)" ;;
          *) state="-" ;;
        esac
      fi
      printf '  %-34s %s\n' "$n" "$state"
    done
    gone=$(dangling_links)
    gone_hooks=$(dangling_hooks)
    if [ -n "$gone" ] || [ -n "$gone_hooks" ]; then
      echo "gone:"
      for link in $gone; do printf '  %-34s %s\n' "$link" "dangling, kit entry gone"; done
      if [ -n "$gone_hooks" ]; then
        while IFS=$'\t' read -r event cmd; do
          printf '  %-34s %s\n' "$SETTINGS" "$event hook $cmd, kit script gone"
        done <<< "$gone_hooks"
      fi
    fi ;;
  --prune) prune ;;
  --all)
    for g in rules skills commands docs hooks; do
      for n in $(group_names "$g"); do link_one "$n"; done
    done ;;
  --group)
    [ $# -ge 2 ] || { echo "link.sh --group <rules|ansible|skills|commands|docs|hooks>" >&2; exit 1; }
    for n in $(group_names "$2"); do link_one "$n"; done ;;
  *)
    for n in "$@"; do link_one "$n"; done ;;
esac
