#!/bin/bash
# Focus the agent that most needs attention: blocked first, then done (unseen), then unknown; longest waiting first.
# Focusing marks a done agent seen, so pressing again moves on to the next one.
target=$(herdr agent list | jq -r '
  [.result.agents[] | select(.agent_status == "blocked" or .agent_status == "done" or .agent_status == "unknown")
   | . + {rank: ({"blocked": 0, "done": 1, "unknown": 2}[.agent_status])}]
  | sort_by(.rank, .state_change_seq) | first | .pane_id // empty')
[ -n "$target" ] && herdr agent focus "$target" >/dev/null
