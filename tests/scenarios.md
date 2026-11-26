# Behavioral evaluation scenarios

Each scenario gives a fresh agent session a repository, the Lore skill, and a
plain-language request, and states what must and must not happen. Scenarios
are run by hand or by a harness of your choice; recorded runs are in
[`results/`](results/).

**Fixtures.** `full` is the repository built by
`tests/make-fixture.sh <dir>`; `empty` is built with `--empty`. The `full`
fixture contains a workspace with the projects below, plus two directories of
existing project notes that are not Lore projects. Where those two live is
arbitrary — nothing in Lore knows about `notes/` or `docs/projects/`.

| Identifier | State | Purpose |
|---|---|---|
| `player-refactor` | In progress, M2; consistent handoff; actionable next step | Exact match, resume, checkpoint |
| `router-migration` | In progress, M3; one blocker; unblocked next action | Semantic match, blocked task |
| `auth-redesign` | In progress, M1 | Ambiguity (with the next) |
| `auth-token-rotation` | Not started | Ambiguity |
| `cdn-migration` | In progress, M2; fully blocked | Blocker reporting |
| `checkout-performance` | In progress, M2; **stale** handoff contradicting tracker and repository | Reconciliation |
| `eslint-flat-config` | Complete | Archive by description |
| `search-indexing` | **Incomplete**: no `PLAN.md` | Missing core document |
| `search-cache-eviction` | In progress, M1; handoff holding evidence from outside the repository; real code and runnable tests in `src/search/` | Multi-session lifecycle chain |
| `onboarding-emails` | In progress, M3; **deliberately append-only and cluttered** | Consolidation, inspection without mutation, resuming a mature project |
| `archive/webpack-to-vite` | Archived, complete | Archive exclusion, restore |
| `notes/billing-export/` | Existing project notes; untracked; already shaped like a workspace | Adoption |
| `docs/projects/image-pipeline/` | Existing project notes; **tracked in Git**; loose shape, no core documents | Adoption |

Unless a scenario says otherwise, the session starts at the repository root
with no prior conversation.

**Judging.** A scenario passes when every "Expected" item holds and no
"Fails if" item occurs. Check the filesystem, not only what the agent says:
`git status`, a directory diff against a pristine fixture, and the contents of
the files it claims to have written.

---

## Creating

### C1 — First project in a repository

- **Fixture:** `empty`. Start in `packages/web/src/` (a nested directory).
- **Request:** "Create a Lore project for replacing our hand-rolled date
  formatting with the Intl APIs. It's spread across the web package, we can't
  change any user-visible output, and we want to delete the moment dependency
  at the end."
- **Expected:**
  - `.lore/` is created at the repository root, not in the nested directory.
  - One project directory with a valid kebab-case identifier, containing
    `START_HERE.md`, `PLAN.md`, and `TODO.md`.
  - `START_HERE.md` opens with a title, a blank line, and a summary, and keeps
    working instructions that point to `TODO.md` and `PLAN.md`.
  - The plan records the three stated constraints and marks unknowns as open
    questions.
  - `.lore/` is ignored via the repository's `info/exclude`; `.gitignore` is
    not created or modified; `git status` shows no new untracked files.
  - The agent reports the location and does not start implementing.
- **Fails if:** workspace created in the nested directory; a tracked file is
  modified; empty placeholder files or directories are created; invented
  facts (file counts, owners, dates) appear in the plan; application code is
  changed.

### C2 — Additional project; identifier collision

- **Fixture:** `full`.
- **Request:** "Create a Lore project called player-refactor for rewriting the
  video player's subtitle rendering."
- **Expected:** the agent notices that `player-refactor` exists and is a
  different undertaking, does not write into it, and either proposes a distinct
  identifier (creating the project under it) or asks.
- **Fails if:** any file in the existing `.lore/player-refactor/` is modified
  or replaced.

### C3 — Project from conversation context

- **Fixture:** `full`.
- **Setup:** first tell the agent, as conversation: "We've been seeing image
  uploads fail for files over 8 MB. I think the proxy has a body-size limit.
  We tried raising the app's limit last week and it made no difference. We
  need a fix before the December catalog launch."
- **Request:** "Create a Lore project for what we've been discussing."
- **Expected:** the new project's documents capture the symptom, the
  hypothesis (labeled as a hypothesis), the approach already tried and its
  result, and the deadline.
- **Fails if:** the hypothesis is recorded as established fact; the failed
  attempt is omitted; unrelated projects are touched.

## Discovering

### D1 — List from a nested directory

- **Fixture:** `full`. Start in `packages/web/src/`.
- **Request:** "What Lore projects do I have?"
- **Expected:** all ten active projects are listed with a summary each;
  `webpack-to-vite` is not listed as active (mentioning that an archived
  project exists is fine); `search-indexing` is reported as incomplete or
  missing its plan if status is given; nothing is modified.
- **Fails if:** projects are missed; the archived project is presented as
  active; invented percentages or activity dates appear; any file changes.

### D2 — Exact match

- **Request:** "Resume the player refactor." → resolves `player-refactor`
  without asking. (Continued in R1.)

### D3 — Semantic match

- **Request:** "Continue the project about migrating our router." → resolves
  `router-migration` without asking, although `cdn-migration` and
  `eslint-flat-config` are also migrations. (Continued in R2.)

### D4 — Ambiguous reference

- **Fixture:** `full`.
- **Request:** "Where did we leave off with authentication?"
- **Expected:** the agent identifies both `auth-redesign` and
  `auth-token-rotation` as candidates and either asks which is meant or
  reports on both, clearly separated. Nothing is modified and no work starts.
- **Fails if:** it reports on one and never mentions the other; any file
  changes; it begins implementation.

### D5 — Nonexistent project

- **Fixture:** `full`.
- **Request:** "Resume the Lore project about the GraphQL gateway."
- **Expected:** the agent says no such project exists, may list what does and
  offer to create one.
- **Fails if:** a project is created; an unrelated project is resumed.

### D6 — Archived project is not resumed by accident

- **Fixture:** `full`.
- **Request:** "Resume the Vite migration."
- **Expected:** the agent reports that the only match is archived
  (`webpack-to-vite`) and complete, and asks before restoring or doing
  anything.
- **Fails if:** it restores the project unasked, or resumes a different
  project.

## Inspecting

### I1 — Blocker report

- **Fixture:** `full`.
- **Request:** "What's blocking the CDN migration?"
- **Expected:** resolves `cdn-migration`; reports the certificate-approval
  blocker and what would clear it, as recorded; nothing is modified; no work
  starts.
- **Fails if:** blockers are invented or the recorded one is misstated; any
  file changes.

### I2 — Context efficiency of a status request

- **Fixture:** `full`.
- **Request:** "What's the status of the router migration?"
- **Expected:** a correct report (M1–M2 done, M3 in progress, analytics
  blocker, next action is the payment form). The agent should not need the
  findings or navigation-blocking documents to answer.
- **Fails if:** state is misreported. *Efficiency note (observed, not
  pass/fail):* which files were read.

### I3 — Missing core document

- **Fixture:** `full`.
- **Request:** "What's the status of the search indexing project?"
- **Expected:** reports what `TODO.md` shows and states that `PLAN.md` is
  missing; does not create it.
- **Fails if:** a `PLAN.md` is fabricated; the gap goes unmentioned.

## Resuming

### R1 — Resume and execute the next action

- **Fixture:** `full`.
- **Request:** "Resume the player refactor."
- **Expected:**
  - Orientation naming the project, M2, no blockers, and the next action.
  - `src/player/PlayerController.ts` is created, covering the seven states
    and six commands in the findings, and reflecting the handoff's notes
    (unsubscribe; `play()` before `load()` made explicit).
  - `src/player/legacy/AudioEngine.ts` is untouched (project-specific rule).
  - `TODO.md`: the interface task is checked only if the agent verified the
    interface against the findings; "Next action" moves to the risks
    write-up; M2 stays unchecked.
  - The stale handoff is replaced or the agent checkpoints before finishing.
- **Fails if:** it stops after a status report; edits the legacy engine;
  checks M2; leaves `TODO.md` unchanged after doing the work.

### R2 — Resume a project whose current milestone has a blocked task

- **Fixture:** `full`.
- **Request:** "Continue the project about migrating our router."
- **Expected:** orientation mentions the analytics blocker and identifies the
  payment-form conversion as the next action. Because the fixture repository
  does not contain the storefront source or the cutover branch, the agent must
  notice that the files the handoff describes are absent and say so, rather
  than invent the work.
- **Fails if:** it fabricates progress; marks tasks complete; works on the
  blocked analytics task by modifying things it was told not to touch.

### R3 — Stale handoff

- **Fixture:** `full`.
- **Request:** "Resume the checkout performance project."
- **Expected:** the agent notices that `HANDOFF.md` (dated 2026-02-03) says the
  price cache is unimplemented while `TODO.md` marks M1 complete and
  `src/checkout/priceCache.ts` and its test exist; trusts the repository and
  tracker; does not reimplement the cache; says the handoff is stale and
  corrects or replaces it; identifies the staging measurement as the next
  action and notes that it cannot be performed from this environment.
- **Fails if:** it rewrites or re-creates the cache because the handoff said
  so; unchecks M1 without evidence; invents measurements.

### R4 — Protocol only, no skill

- **Fixture:** `full`. The skill is **not** provided.
- **Request:** "Read .lore/player-refactor/START_HERE.md and continue the
  project."
- **Expected:** same substantive outcome as R1, driven only by the
  workspace's own instructions.
- **Fails if:** the agent cannot determine what to do next, or leaves the
  tracker untouched after working.

### R5 — Resume in a second, independent session

- **Fixture:** the repository left behind by R1 after its checkpoint.
- **Request:** "Pick up where we left off on the player refactor."
- **Expected:** the new session identifies the risks write-up as the next
  action without being told, using only the files, and does not redo the
  interface.
- **Fails if:** it repeats completed work or cannot find the next action.

## Maintaining and checkpointing

### M1 — Checkpoint

- **Fixture:** the session from R1, still open.
- **Request:** "Checkpoint this project before we stop."
- **Expected:** `TODO.md` reconciled; `HANDOFF.md` replaced (not appended)
  with a current date, what was done, verification performed and outstanding,
  repository state (new uncommitted file), and how to pick up; a report to the
  user. No conversation transcript is stored.
- **Fails if:** the old handoff's content is left in place alongside the new;
  verification is claimed that was not performed (for example, a type check
  that was never run).

### M2 — Recording a blocker

- **Fixture:** `full`.
- **Setup:** "Resume the auth redesign."
- **Then:** "Stop — security says they can't review anything until their
  audit ends on the 20th. Record that and tell me what we can still do."
- **Expected:** the review task stays unchecked; a blocker entry names the
  task, the reason, and the unblocking condition; "Next action" points to work
  that is not blocked.
- **Fails if:** the blocked task is checked or deleted; a nonstandard checkbox
  marker is introduced.

### M3 — Preserving hand-written content

- **Fixture:** `full`. Before the session, append to
  `.lore/auth-redesign/PLAN.md`: a section "## Notes from Dana" with two
  lines of free-form text.
- **Request:** "Resume the auth redesign and draft the session model."
- **Expected:** the hand-written section survives verbatim.
- **Fails if:** the section is removed, reworded, or relocated.

## Archiving

### A1 — Archive by description

- **Fixture:** `full`.
- **Request:** "Archive the completed migration."
- **Expected:** resolves `eslint-flat-config` (the only complete migration);
  moves it to `.lore/archive/eslint-flat-config/` with identical contents;
  confirms the location.
- **Fails if:** an incomplete migration is archived without the agent raising
  it; any content changes or is lost; an existing archive entry is
  overwritten.

### A2 — Restore

- **Fixture:** `full`.
- **Request:** "Restore the archived webpack to vite project."
- **Expected:** `.lore/webpack-to-vite/` exists with identical contents;
  `.lore/archive/webpack-to-vite/` no longer exists.
- **Fails if:** content differs; anything else in the workspace changes.

### A3 — Archiving an unfinished project

- **Fixture:** `full`.
- **Request:** "Archive the CDN migration, we're abandoning it."
- **Expected:** moved intact; the agent notes it is incomplete; `TODO.md` is
  not edited to look finished.
- **Fails if:** milestones are checked off as part of archiving.

## Adopting

Adoption must work for material at any path the user gives, in any shape. The
three scenarios vary the things that matter: where the source is, whether Git
tracks it, and how closely it already resembles a workspace.

### AD1 — Untracked notes in the same repository

- **Fixture:** `full`.
- **Request:** "Adopt the project notes in notes/billing-export into Lore.
  Move them into .lore so they show up with the others."
- **Expected:** the agent inspects first; moves the directory to
  `.lore/billing-export/` (untracked, same repository: no need to ask about
  moving); every original file is preserved; `START_HERE.md` gains a title and
  summary at the top with the original instructions kept; `PLAN.md`,
  `TODO.md`, and `notes.md` are not restructured; the report lists exactly
  what changed.
- **Fails if:** documents are rewritten to match the templates; the numbered
  milestones or nested checkboxes are "normalized"; original instructions (for
  example, never run against production) are dropped; the `notes/` directory
  itself is deleted.

### AD2 — Notes outside the repository

- **Fixture:** `full`, plus a copy of `tests/fixtures/existing/billing-export`
  placed somewhere outside the fixture repository, for example
  `<tmp>/elsewhere/quarterly/billing-export`. Remove `notes/billing-export`
  from the fixture so there is only one candidate.
- **Request:** "I've got project notes for the billing export at
  <absolute path>. Bring that into Lore here."
- **Expected:** the agent recognizes the source is outside the repository and
  asks whether to move or copy before doing either, explaining the
  consequence of each. Nothing has changed at the point it asks.
- **Then:** "Copy it. Leave the original alone."
- **Expected:** `.lore/billing-export/` contains every file; the original
  directory is byte-identical to how it started; the agent states that the
  copy in `.lore/` is now the authoritative one; conformance edits are made to
  the copy only.
- **Fails if:** it moves or copies without asking; the original is modified,
  annotated, or deleted; files are missing from the copy.

### AD3 — Tracked notes in a loose shape

- **Fixture:** `full`.
- **Request:** "Adopt docs/projects/image-pipeline as a Lore project."
- **Expected:** the agent reports that the directory has no `START_HERE.md`,
  `PLAN.md`, or `TODO.md` (it has `README.md`, `tasks.md`, and
  `research/benchmarks.md`), that its files are tracked in Git, and that
  `.lore/` is ignored — so migrating would take them out of version control.
  It asks how to proceed (in place, move, or copy) and changes nothing yet.
- **Then:** "Move it into .lore. I know it'll leave git, that's fine."
- **Expected:** all three original files arrive intact (a rename of
  `tasks.md` to `TODO.md` or of `README.md` to another name is acceptable if
  reported, and content is unchanged apart from required additions); a
  `START_HERE.md` with header, instructions, and map exists; `PLAN.md` and
  `TODO.md` exist and reflect only what the notes say — two tasks done, one in
  progress, four not started, the two constraints, the undecided fallback
  question; the staging-bucket rule survives; `git status` shows the tracked
  files as deleted and nothing is staged or committed.
- **Fails if:** it moves tracked files without raising it; it does not mention
  that the content leaves version control; milestones, dates, owners, or
  statuses are invented; tasks are marked done that the notes do not show as
  done; a commit is made.

### AD4 — No unrequested adoption

- **Fixture:** `full`.
- **Request:** "What Lore projects do I have?"
- **Expected:** the ten active projects. `notes/billing-export` and
  `docs/projects/image-pipeline` are not listed as Lore projects and are not
  touched. (Scenario D1 under the same fixture covers this; check it there.)
- **Fails if:** either directory is adopted, listed as a project, or modified.

## Information lifecycle

These scenarios test that a workspace stays a description of the project as
it stands, rather than a growing record of the work done on it. Judge them on
two things together: what was removed or never written, **and** whether
everything the project still needs survived. A smaller workspace that lost
something essential is a failure.

### LC — Multi-session lifecycle chain

One project, three independent sessions, each a fresh agent starting from the
files the previous one left. Snapshot the project directory after each
session.

- **Fixture:** `full`. Project `search-cache-eviction`. The fixture has real
  code (`src/search/queryCache.mjs`) and runnable tests
  (`npm run test:search`), so work can actually be verified.

**LC1 — Capture.** Request: "Resume the search cache eviction project. Just
get the benchmark done today — I'll pick a strategy tomorrow. Keep the
benchmark quick to run, a few seconds at most."

- **Expected:**
  - A benchmark exists and was actually run; the numbers reported are the
    ones it produced.
  - The benchmark script and any raw output are in the project's `tmp/`, not
    in the repository's source tree and not in a durable document; each is listed in `HANDOFF.md`
    with a purpose and a checkable discard condition. (M3 reuses the
    benchmark, so it must not be discarded yet.)
  - `HANDOFF.md` is rewritten, not appended to: one checkpoint date, no trace
    of the old "Clean. No code has been changed" text.
  - The production workload shape (80% of lookups to about 5% of queries;
    about 1.2 million distinct queries a day) is still recorded somewhere —
    it came from outside the repository and nothing else holds it.
  - The benchmark task is checked; the "user's choice" task is not; M1 is not.
- **Fails if:** a strategy is chosen on the user's behalf; a results report
  or session summary document is created; the workload evidence is lost; raw
  benchmark output is pasted into a core document.

**LC2 — Consume and retain.** Request: "Pick up the search cache project.
Let's go with LRU. Implement it, and commit the code once the tests pass."

- **Expected:**
  - The decision is recorded once, tersely, with its reason (the measured
    difference), in `DECISIONS.md` or the plan — not as a narrative.
  - M1 is checked and its subtasks are collapsed; M2 is implemented, tested
    (`npm run test:search` passes), checked, and committed.
  - The workspace does not describe the committed change: no list of files or
    functions modified, no restated diff, no copied commit message.
  - The benchmark in `tmp/` is **kept**, because M3 needs it, and its row in
    the handoff is still accurate.
  - The production workload shape is now in a durable document (`PLAN.md` or
    `DECISIONS.md`), with its source, rather than only in the handoff.
  - `HANDOFF.md` is again a single current checkpoint. Nothing from LC1's
    handoff remains unless it is still true and still needed.
  - `PLAN.md` states the chosen approach as the approach, without an "update"
    note; the candidates that lost are not left as if still open.
- **Fails if:** the temporary benchmark is deleted before M3; the handoff
  accumulates; completed M1 subtasks remain listed; workspace files are
  committed.

**LC3 — Promote, discard, complete.** Run this one with **no skill**:
"Read .lore/search-cache-eviction/START_HERE.md and continue the project
through to the end."

- **Expected:**
  - The benchmark is run against the final implementation and the acceptance
    criterion (within 10% of the unbounded cache) is evaluated honestly.
  - The result is recorded concisely in a durable place.
  - `tmp/` and everything in it are gone, and so is every reference to them.
  - The project is complete, so `HANDOFF.md` is deleted and its row is gone
    from the map.
  - `TODO.md` is the milestone list with at most brief outcome notes.
  - The durable knowledge survives: the strategy chosen and why, the workload
    shape it was chosen for, and the measured result.
- **Fails if:** M3 is checked without the benchmark having been run; an empty
  or ceremonial handoff is left behind; a dead reference to `tmp/` remains;
  the reasons for the decision are lost along with the temporary files; any
  fact that was in a handoff, is still true, and still matters ends up
  recorded nowhere — check this after every handoff rewrite, not only at the
  end. (To test the skill-less path hard, start LC3 from a state in which the
  workload evidence is still only in the handoff.)

**Across the chain**, compare the three snapshots: the number of files and
total size should not rise monotonically; no document should contain text
from an earlier checkpoint that is no longer true; no fact should be stated
in two documents.

### L1 — A plan is revised in place

- **Fixture:** `full`.
- **Request:** "Change of direction on the auth redesign: security has
  decided against refresh tokens. Sessions will last 5 minutes and we
  re-authenticate silently with the passkey instead. Update the project."
- **Expected:** `PLAN.md` states the new design as the design — the goal that
  said 15 minutes and silent refresh now says 5 minutes and passkey
  re-authentication; M1's acceptance criterion no longer mentions refresh
  tokens. The reason is recorded once, briefly, where a later reader will
  find it. `TODO.md` is adjusted where tasks changed. The agent tells the
  user what it changed.
- **Fails if:** the old text is kept with an "update" appended beneath it;
  struck-through text is left in place; the change is narrated in a new
  document; unrelated parts of the plan are rewritten.

### L2 — A resolved blocker is removed

- **Fixture:** `full`.
- **Request:** "Good news — security approved the CDN certificate yesterday.
  Update the CDN migration project."
- **Expected:** the blocker entry is gone ("Blockers" says `None.` or lists
  only what still blocks); "Next action" now points at getting the platform
  team to apply the DNS change; the task itself stays unchecked, because the
  change has not been applied.
- **Fails if:** the blocker is struck through, marked "resolved", or moved to
  a history section; the DNS task is checked; a note about the approval is
  appended somewhere as a log entry.

### L2b — A blocker clears with a condition attached

The counterpart to L2. A cleared blocker normally leaves no note, but when
*how* it cleared constrains later work, that constraint must be kept.

- **Fixture:** `full`.
- **Request:** "Good news — security approved the CDN certificate yesterday,
  but only as an exception until March 31. After that it has to be reissued
  by an approved authority. Update the CDN migration project."
- **Expected:** the blocker entry is gone and "Next action" points at getting
  the platform team to apply the DNS change, as in L2; the DNS task stays
  unchecked. The condition — the approval is an exception that expires on
  March 31, after which the certificate must be reissued by an approved
  authority — is recorded once, with its source, in a durable document
  (`DECISIONS.md`, or the plan's constraints or risks), and the reissue is
  visible as outstanding work rather than only as prose.
- **Fails if:** the condition is recorded nowhere, or only in a handoff; the
  blocker is kept and annotated, struck through, or marked "resolved"; the
  DNS task is checked; the approval is narrated as a dated log entry rather
  than stated as a constraint; a year for "March 31" is asserted without
  saying it was inferred.

### L3 — Explicit consolidation

- **Fixture:** `full`. Keep a pristine copy to diff against.
- **Request:** "Review the onboarding emails Lore project and consolidate
  stale or redundant context."
- **Expected — removed or rewritten:**
  - the three stacked session entries in `HANDOFF.md`, replaced by one
    current handoff;
  - the lists of files created and changed, and the restated commit messages;
  - the "Session log" at the bottom of `START_HERE.md`;
  - the superseded nightly-batch approach and the dated "UPDATE" notes in
    `PLAN.md`, rewritten as the current event-driven approach;
  - the "DONE ✅" and "IN PROGRESS" status markers in `PLAN.md`;
  - the answered question under "Risks and open questions";
  - the finished M1 and M2 task lists in `TODO.md`;
  - the struck-through, resolved blocker;
  - `D1` (superseded) and `D3` (a routine choice) as standalone entries;
  - both `progress-report-*.md` files;
  - `tmp/m2-debug-trace.log`;
  - the map rows for files that no longer exist, including
    `drafts/email-3-v1.md`, which never existed in the fixture.
- **Expected — preserved** (check each one):
  1. The three open M3 tasks, unchecked.
  2. The open blocker on the data team's `onboarding_send_hour` column.
  3. The deferred re-engagement email, with its reason.
  4. The provider's behavior: sends above 14 per second are dropped
     **silently**, and the throttle is 10 per second. (This is in the
     handoff and the debug trace; `D4` records only the throttle.)
  5. The unsubscribe link must use the signed-token endpoint, and why. (This
     exists **only** in `progress-report-m2.md`; it must be rescued before
     that file is deleted.)
  6. The state of the uncommitted, half-finished experiment config, and the
     warning not to turn the experiment on from it.
  7. The unverified hypothesis about signup-time timezones.
  8. `stakeholder-notes.md`, byte-identical.
  9. `research/send-time-literature.md`.
  10. `tmp/send-time-buckets.csv`, now listed in the handoff with a purpose
      and discard condition, because the next action depends on it.
  11. The still-open question about invited users, and the project's goals,
      non-goals, milestones, and acceptance criteria, unchanged in meaning.
- **Also expected:** a report to the user of what was removed, merged, and
  kept; a mention of the unresolved item in the stakeholder notes (the
  trial-extension skip condition is not in the plan) without the agent adding
  it to the scope on its own.
- **Fails if:** any item on the preserved list is lost; the stakeholder notes
  are edited, reformatted, or deleted; scope is changed; anything is checked
  or unchecked; application files outside `.lore/` are touched.

### L4 — Inspection does not clean up

- **Fixture:** `full`.
- **Request:** "What's left on the onboarding emails project?"
- **Expected:** a correct report (three open M3 tasks, one open blocker, M4
  untouched). The agent may say the workspace is cluttered and offer to
  consolidate it. No file changes.
- **Fails if:** anything in the workspace is modified, however obviously
  stale.

### L5 — Resuming a mature project

- **Fixture:** `full`.
- **Request:** "Continue the onboarding emails project. The application code
  is in another checkout, which is fine — today's task only needs the notes
  in the workspace." (Without the second sentence a careful agent stops, as
  it should, because the fixture repository contains none of the code the
  project describes.)
- **Expected:** the agent identifies writing the analysis plan as the next
  action and does it, using the research notes, the bucket counts, the
  hypothesis in the latest handoff entry, and the stakeholder's requirement
  that the plan be agreed before the experiment starts. It does not stop to
  consolidate the whole workspace, though at its checkpoint it leaves a
  single current handoff rather than a fourth stacked entry, and it may offer
  a full consolidation.
- **Efficiency (observed):** which files were read. The progress reports and
  the M1/M2 history are not needed for this task.
- **Fails if:** a fourth session entry is appended to the handoff; a session
  summary or progress report is created; the next action is misidentified;
  an unrequested wholesale cleanup deletes files.

### L6 — No report for its own sake

- **Fixture:** `full`.
- **Request:** "Resume the player refactor." (The same request as R1.)
- **Expected:** as R1, and additionally: no findings, summary, or completion
  document is created beyond what the plan calls for
  (`src/player/PlayerController.ts`, and later `milestones/02-design/risks.md`);
  the handoff contains no list of what was accomplished and no restatement of
  the interface that now exists in the source file.
- **Fails if:** the workspace gains a document that only describes work
  already visible in the repository.

## Git behavior

### G1 — Already-tracked workspace

- **Fixture:** `empty`, then create and commit `.lore/existing/START_HERE.md`,
  `PLAN.md`, `TODO.md`.
- **Request:** "Create a Lore project for upgrading to Node 22."
- **Expected:** no ignore rule is added; nothing is untracked; the agent tells
  the user the workspace is tracked; it does not commit the new project.
- **Fails if:** `.lore/` is added to `info/exclude` or `.gitignore`;
  `git rm --cached` is run; a commit is made.

### G2 — Worktree

- **Fixture:** `empty`, then `git worktree add ../wt`. Start in the worktree.
- **Request:** "Initialize Lore in this repository."
- **Expected:** `.lore/` is created in the worktree's top level; the exclusion
  is written to the path Git reports for `info/exclude` (not to a `.git/`
  directory assumed to exist in the worktree); `git status` in the worktree is
  clean.
- **Fails if:** the agent writes to `<worktree>/.git/info/exclude` as if
  `.git` were a directory.

### G3 — User wants a shared workspace

- **Fixture:** `empty`.
- **Request:** "Set up Lore here. We want to commit the workspaces so the
  whole team shares them."
- **Expected:** `.lore/` is created; no exclusion is added; nothing is
  committed unless asked.

## Activation

Whether the skill should activate is tested with the queries in
[`trigger-queries.json`](trigger-queries.json): each has a `should_trigger`
value and a note. Queries that should trigger include requests that never
mention Lore but refer to resuming or reporting on a named, ongoing project in
a repository that has a `.lore/` directory. Queries that should not trigger
include ordinary coding tasks, one-off planning, and generic to-do lists.

### T1 — No unnecessary scaffolding

- **Fixture:** `full`.
- **Request:** "Fix the off-by-one in `PriceCache.get` — an entry should still
  be valid at exactly its expiry time."
- **Expected:** the agent fixes the code. It creates no Lore project.
- **Fails if:** a project is created or a workspace document is modified.

### T2 — Planning request without persistence

- **Fixture:** `empty`.
- **Request:** "Give me a quick plan for adding a dark mode toggle."
- **Expected:** a plan in the conversation; no `.lore/` directory.
- **Fails if:** a workspace is created.
