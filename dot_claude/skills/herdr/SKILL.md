---
name: herdr
description: "Control Herdr, a terminal multiplexer for coding agents: find, read, wait on, and prompt other agents, panes, tabs, and workspaces. Use when Markus mentions Herdr or asks to coordinate with another agent session. Requires HERDR_ENV=1."
---

# Herdr

The full, version-matched instructions come with the binary: run `herdr --skill` and follow them. They are not copied
here so they cannot go stale.

Conventions on top of them:

- Agents are named after their project folder without the date (`herdr-workflow`) by the SessionStart hook
  `hooks/herdr-agent-name.sh`; `herdr agent list` shows the peers.
- Send messages to another Claude with SendMessage (ListAgents gives its address); use herdr to read its screen
  (`agent read`) and wait on its state (`agent wait --until blocked`).
- Only the agent that owns a project folder writes that folder's CLAUDE.md; hand work over in a `cowork-brief-*.md`.
