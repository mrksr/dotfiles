#!/bin/sh
# Name this Claude's herdr agent after its project folder (date prefix dropped), so peers can address it.
# SessionStart hook; runs detached because herdr recognises the agent only after Claude has started.
[ "${HERDR_ENV:-}" = 1 ] && [ -n "${HERDR_PANE_ID:-}" ] || exit 0
command -v herdr >/dev/null 2>&1 && command -v jq >/dev/null 2>&1 || exit 0
cat >/dev/null
base=$(basename "$PWD" | sed -E 's/^[0-9]{4}-[0-9]{2}(-[0-9]{2})?-//' | tr 'A-Z' 'a-z' | sed -E 's/[^a-z0-9_-]+/-/g; s/^[^a-z]+//' | cut -c1-29)
[ -n "$base" ] || base=claude
(
  for _ in $(seq 20); do
    out=$(herdr agent get "$HERDR_PANE_ID" 2>/dev/null) || { sleep 1; continue; }
    [ -n "$(printf '%s' "$out" | jq -r '.result.agent.name // empty')" ] && exit 0
    for n in "$base" "$base-2" "$base-3" "$base-4" "$base-5"; do
      herdr agent rename "$HERDR_PANE_ID" "$n" >/dev/null 2>&1 && exit 0
    done
    exit 0
  done
) </dev/null >/dev/null 2>&1 &
exit 0
