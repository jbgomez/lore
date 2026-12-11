# Handoff: <Project title>

**Checkpoint:** <YYYY-MM-DD>

<!--
Template guidance — delete every HTML comment before saving.

Use the actual current date from your environment for Checkpoint; omit the
date line if unavailable rather than guessing.

HANDOFF.md is the project's rolling checkpoint: what the next session needs
that it cannot get from PLAN.md, TODO.md, or the repository. Write it fresh at
each checkpoint — what is true now. Never add this session beneath the last.

Keep only the sections that have content. If none do, delete this file and
remove its row from START_HERE.md's map: no handoff is better than an empty one.

It is not a summary of what was accomplished (TODO.md and the repository's
history show that), not a task list, and not a permanent record. Anything of
lasting value belongs in a durable document, stated once. Do not paste
transcripts, diffs, or command output. Do not record secrets. Use only logs
sanitized before they reach the model.
-->

## Unfinished

<!-- Work that is started but not done, and exactly where it stands. -->

## Unresolved

<!-- Findings and hypotheses that are still open, and things the next session
needs to know that are not obvious from the other documents or the code. -->

## Verification outstanding

<!-- What still needs to be checked. Mention what was already verified only
where that saves the next session from repeating it. Never report checks that
were not run. -->

## Repository state

<!-- From `git status` (never from memory) when in Git: branch, uncommitted
changes (distinguishing this project's changes from unrelated edits), new
untracked files, anything half-applied or knowingly broken. Outside Git, note
modified or half-applied files from the actual filesystem. Paths relative to
the workspace root. -->

## Temporary files

<!-- One row for every file in tmp/. The discard condition should be something
a later session can check. Delete a row when you delete its file; delete tmp/
when it is empty. Remove this section if there are no temporary files. -->

| Path | What it is for | Discard when |
|---|---|---|
| `tmp/<file>` | <purpose> | <checkable condition> |

## Picking up

<!-- How to start on the next action recorded in TODO.md: where to look first,
what to run, what to watch out for. Do not restate the task list. -->
