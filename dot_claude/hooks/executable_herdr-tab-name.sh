#!/bin/bash
# Name the herdr tab "<number> <two words>" from Claude Code's terminal title (the session topic). Stop hook, so it
# follows the topic and the tab number every turn.
[ -n "$HERDR_PANE_ID" ] && command -v herdr >/dev/null && command -v jq >/dev/null || exit 0
cat >/dev/null
pane=$(herdr pane get "$HERDR_PANE_ID" 2>/dev/null) || exit 0
tab=$(jq -r '.result.pane.tab_id' <<<"$pane")
title=$(jq -r '.result.pane.terminal_title_stripped // empty' <<<"$pane")
case "$title" in ""|"Claude Code"|claude) exit 0 ;; esac
info=$(herdr tab get "$tab" 2>/dev/null) || exit 0
number=$(jq -r '.result.tab.number' <<<"$info")
label=$(jq -r '.result.tab.label // empty' <<<"$info")
short=$(tr -s ' ' '\n' <<<"$title" | grep -viE '^(a|an|the|and|or|for|of|to|in|on|with|from|by|at|vs)$' | head -2 | paste -sd ' ' -)
new="$number ${short:-$title}"
[ "$label" = "$new" ] || herdr tab rename "$tab" "$new" >/dev/null 2>&1
exit 0
