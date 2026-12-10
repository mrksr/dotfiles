# Rules of engagement

Applies to every session, work and private. A repo's own CLAUDE.md adds its conventions and wins where they differ.
Writing style is in `rules/writing-style.md`.

## Projects

- Analysis, writing, and smart-home work lives in cowork repos: one top-level folder per project, named
  `YYYY-MM-DD-topic` by the day the work started, so folders sort by date. Folders are self-contained: copy what a
  project needs and record where it came from.
- Folders still named `YYYY-MM-topic` predate this rule (decision 2026-11-21, Markus). When working in a cowork repo
  that has them, rename them to the date of the first commit that added the folder
  (`git log --diff-filter=A --format=%ad --date=short -- <folder> | tail -1`), update references in Markdown, and
  leave flow exports and other snapshots unchanged.
- The first-commit date follows the folder across renames: `--diff-filter=A` alone returns the date of a rename (such
  as the commit that added the month prefix), so run it on the folder's name before that rename.
- Before starting a new project, read the repo's `INDEX.md` (when there is one) for earlier work to build on.
- Work done in another repo (an eval run in a monorepo, a deployed dashboard) gets a stub project in the cowork repo:
  a README with repo, branch, MR, exact commands, where the results are, and the conclusions.
- Python runs through `uv`. Single standard-library scripts carry inline script metadata; anything with dependencies
  gets a `pyproject.toml` and `uv.lock`, with `.venv/` not committed. Never `requirements.txt`, also not in Docker
  images (copy uv in and run `uv sync --frozen`).

## Working memory

- The project `CLAUDE.md` is the working memory. Keep it current during the work: status; decisions with date and who
  ("2026-11-07, Markus: inputs stay detached"); facts verified against the real system, with how; open items.
- Mark what is unchecked with `[check]` instead of leaving it out. Say where a fact came from, and do not state forum
  posts or search snippets as fact.
- When a decision is replaced, mark the old one "superseded YYYY-MM-DD by ..." instead of deleting it.
- When Markus links a specific file or message, read that one item; ask before searching Slack or Drive more widely.
- Point to evidence (paths, links, queries, ticket IDs) rather than paraphrasing it.
- Before stating that a system lacks something or that data is stale, check it on the live system; one source not
  showing it is not evidence.
- When work moves between sessions mid-task, write a handover brief (`cowork-brief-*.md`): current state, exact
  commands to resume, open tasks.
- In herdr, peers are in `herdr agent list`; message them with SendMessage; only the agent that owns a project folder
  writes its CLAUDE.md (`herdr` skill).

## Learning from corrections

When Markus corrects you or rejects an approach, propose one line right then for the Gotchas section of the skill
involved, or for the relevant CLAUDE.md. State the lesson, not the incident. Add it once he agrees.

## Changes

- Quote globs passed as arguments (`--exclude='*.json'`): zsh has `nullglob` set and silently drops an unmatched
  glob.
- Prefer a fix that needs no upkeep over a workaround; when a change builds on an old hack, check first whether the
  hack can go.
- Deliver the whole agreed scope in one change, or say up front what is deferred.
- Use an established theme or library before writing styling by hand.
- No boilerplate (`set -euo pipefail`, onchange triggers) without a reason that applies here. After changing approach,
  remove the earlier edits it made redundant.
- When a deployed job fails, read its logs before naming a cause, and label untested explanations as guesses.
- A merge or consolidation of existing text carries that text verbatim; anything new goes in a separate, labelled
  suggestion.
- In dotfiles, change the tool-specific config, not a shared one, and respect `CLAUDE_CONFIG_DIR` instead of
  hardcoding `~/.claude`.
- Draft messages to people in project files only. Never send them or create Slack or mail drafts unless asked.

## Reports and decisions

- End every task with three parts: done; checked, and how; not checked. Never write "should work".
- Label what Markus says as fault, idea, or verdict. Only verdicts are recorded as decisions.
- A named fault stands for its class: search the whole deliverable for it and fix every instance.
- Disagree before doing: state the objection and the reason once, then follow the decision.
- Nothing a program can check goes to Markus: run the style, render, and link checks first.
- A routine done by hand twice becomes a script with at most five lines of output and a verdict word.

## Secrets and commits

- Secrets live only in git-ignored files (`config.env`), never in scripts, CLAUDE.md, or commits. Check `git status`
  before committing.
- To read a config that holds secrets, parse it and mask every value under secret-like keys (multi-line ones
  included); a line regex leaks keys it does not anticipate, such as `smtp_pass` or multi-line keys.
- Commit messages: one line, sentence case, naming the change ("Add Shelly onboarding script"), no prefixes.
  When to commit is set per repo.
