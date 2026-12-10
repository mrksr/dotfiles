#!/bin/bash
# Report each agent's stripped terminal title as workspace metadata token "title".
# With an event, handle only that pane; otherwise (startup, manual run) all agents.
herdr="${HERDR_BIN_PATH:-herdr}"
pane=$(printf '%s' "${HERDR_PLUGIN_EVENT_JSON:-}" | jq -r '.. | objects | .pane_id? // empty' 2>/dev/null | head -1)
if [ -n "$pane" ]; then
  rows=$("$herdr" pane get "$pane" | jq -c '.result.pane | select(.agent)')
else
  rows=$("$herdr" agent list | jq -c '.result.agents[]')
fi
printf '%s\n' "$rows" | jq -r 'select(.terminal_title_stripped // "" | length > 0) | [.workspace_id, .terminal_title_stripped] | @tsv' |
  while IFS=$'\t' read -r ws title; do
    "$herdr" workspace report-metadata "$ws" --source space-titles --token "title=$title" >/dev/null
  done
