#!/bin/bash
# Name a Claude pane's herdr tab "<position> <two words>" and its pane "<project> - <two words>" (or "<two words>"
# outside a dated project folder), from Claude Code's terminal title. Stop hook for its own pane; pass pane IDs to
# rename others ("herdr-tab-name.sh w1E:p1 w1E:p2"). Also reports a $project sidebar token: the dated project folder
# the session last touched, from its transcript.
command -v herdr >/dev/null && command -v jq >/dev/null || exit 0
claude_dir=${CLAUDE_CONFIG_DIR:-$HOME/.claude}
if [ $# -eq 0 ]; then [ -n "$HERDR_PANE_ID" ] || exit 0; cat >/dev/null; set -- "$HERDR_PANE_ID"; fi
for id in "$@"; do
  pane=$(herdr pane get "$id" 2>/dev/null) || continue
  read -r tab ws < <(jq -r '.result.pane | "\(.tab_id) \(.workspace_id)"' <<<"$pane")
  title=$(jq -r '.result.pane.terminal_title_stripped // empty' <<<"$pane")
  case "$title" in ""|"Claude Code"|claude) continue ;; esac
  short=$(tr -s ' ' '\n' <<<"$title" | grep -viE '^(a|an|the|and|or|for|of|to|in|on|with|from|by|at|vs)$' | head -2 | paste -sd ' ' -)
  short=${short:-$title}
  cwd=$(jq -r '.result.pane.foreground_cwd // .result.pane.cwd' <<<"$pane")
  project=$(grep -oE '/[0-9]{4}-[0-9]{2}(-[0-9]{2})?-[^/]+' <<<"$cwd" | head -1 | sed -E 's#^/[0-9]{4}-[0-9]{2}(-[0-9]{2})?-##')
  if [ -z "$project" ]; then
    sid=$(jq -r '.result.pane.agent_session.value // empty' <<<"$pane")
    transcript=$(ls "$claude_dir"/projects/*/"$sid".jsonl 2>/dev/null | head -1)
    [ -n "$sid" ] && [ -n "$transcript" ] && project=$(grep -oE "$cwd/[0-9]{4}-[0-9]{2}(-[0-9]{2})?-[A-Za-z0-9._-]+" "$transcript" | tail -1 | sed -E 's#.*/##')
    if [ -n "$project" ]; then meta=(--token "project=$project"); else meta=(--clear-token project); fi
    herdr pane report-metadata "$id" --source local.cowork-names "${meta[@]}" >/dev/null 2>&1
    plabel=$short
  else
    herdr pane report-metadata "$id" --source local.cowork-names --token project="$(basename "${cwd%%/$project*}")/$project" >/dev/null 2>&1
    plabel="$project - $short"
  fi
  [ "$(jq -r '.result.pane.label // empty' <<<"$pane")" = "$plabel" ] || herdr pane rename "$id" "$plabel" >/dev/null 2>&1
  tabs=$(herdr tab list --workspace "$ws" 2>/dev/null) || continue
  pos=$(jq -r --arg t "$tab" '[.result.tabs[].tab_id] | index($t) + 1' <<<"$tabs")
  tlabel="$pos $short"
  [ "$(jq -r --arg t "$tab" '.result.tabs[] | select(.tab_id == $t) | .label // empty' <<<"$tabs")" = "$tlabel" ] \
    || herdr tab rename "$tab" "$tlabel" >/dev/null 2>&1
done
exit 0
