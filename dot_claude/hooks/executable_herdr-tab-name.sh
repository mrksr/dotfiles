#!/bin/bash
# Name the herdr tab after Claude Code's terminal title (the session topic). Stop hook, so it follows the topic every turn.
[ -n "$HERDR_PANE_ID" ] && command -v herdr >/dev/null && command -v jq >/dev/null || exit 0
cat >/dev/null
pane=$(herdr pane get "$HERDR_PANE_ID" 2>/dev/null) || exit 0
tab=$(jq -r '.result.pane.tab_id' <<<"$pane")
title=$(jq -r '.result.pane.terminal_title_stripped // empty' <<<"$pane")
case "$title" in ""|"Claude Code"|claude) exit 0 ;; esac
label=$(herdr tab get "$tab" 2>/dev/null | jq -r '.result.tab.label // empty')
[ "$label" = "$title" ] || herdr tab rename "$tab" "$title" >/dev/null 2>&1
exit 0
