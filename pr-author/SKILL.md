---
name: pr-author
description: User's guidelines for authoring pull request titles and descriptions, including each PR of a GitHub stacked PR (`gh stack`). Use when writing or revising a PR title or description, in conjunction with another PR authoring skill if it is available.
compatibility: Requires `git` and `gh` (with the `gh stack` extension for stacked PRs).
---

# Guidelines for authoring pull requests

These guidelines reflect the user's own process for authoring PR descriptions and apply on top of existing guidelines. If they conflict with the existing ones, confirm the next steps with the user.

They cover titles and descriptions only. Opening PRs, rebasing and linking the stack, and changing commits are out of scope: if one of them is needed, stop and report it.

Run scripts relative to this skill's directory. All scripts in `scripts` are expected to be executable; execute them directly, without an interpreter (e.g. no `bash`).

Some steps use memory or session transcripts. Use them if available; otherwise ask the user.

Workflow: choose the template, check the stack, find the facts, close the facts, write the title, write the description, settle the checklist, count, present.

## Choosing the template

Source the template, and any title format that comes with it, in this order:

1. one the user pasted or named;
2. one in memory, if memory is available;
3. a `.github/pull_request_template.md` (or `.github/PULL_REQUEST_TEMPLATE/`) in the repository;
4. otherwise, ask the user. Do not invent sections.

Keep the template's headings, their order and its checklist verbatim. In a stack, read a checkbox about rebasing onto the main branch as the bottom PR being rebased onto it and each other PR onto the branch below.

## Bailing if upstream is not ready

A description written against the wrong base, or against branches that will still change, is wrong. Before writing, run `scripts/check_stack.sh REMOTE BASE BRANCH...` from inside the repository, with the branches from the bottom of the stack to the top (`gh stack view` lists them; a lone PR is a stack of one), e.g. `scripts/check_stack.sh origin main feat/1-lint feat/2-tests`.

It prints one line per branch and exits non-zero unless:

- the working tree is clean;
- each branch, and the base, exists on the remote and matches its local copy (a stale local base fails on purpose);
- each branch is based on the tip of the branch below it;
- each branch has at least one commit over the branch below it; and
- each branch's open PR, if any, has the branch below it as its base.

If it fails, write nothing. Report its output and what would fix it, and stop.

## Finding the facts

Drafting starts only from a closed fact ledger. Build it before writing any title or description.

### Isolation

Build the ledger outside this context, so the drafts are not steered by what was read along the way. Use a Workflow if one is available; otherwise one orchestrator subagent; otherwise a separate non-interactive agent session (e.g. `claude -p "..."`, given as guidance only). Pass only the remote, base, branches and transcript location. Decide from this context which is available; reading a CLI's help text is fine, a test run is not. If none is, confirm the next steps with the user.

### Dossiers

For each commit, write a dossier from `git show` and the base code alone, without reading its message: what changed, and what the base did before. A claim about old behavior cites the base code.

### Cross-examination

Hold each dossier and its commit message against the session transcripts, and record every mismatch:

- a decision in the transcripts that did not land, or was reversed after the commit;
- a change in the diff that no session decided;
- a claim in the message that the code or transcripts contradict or do not support;
- a verification claim, checked against the run itself: the command, the tree it ran on, and its outcome;
- motivation stated only in the transcripts.

Read the user's words, decisions and reasons, not only tool output. When sessions disagree, the latest decision wins. Read the sessions. A keyword that finds nothing proves nothing unless the text is guaranteed to contain it.

Every entry cites its source (`commit:path:line`, `transcript:line`).

### Closing

Present the ledger, with open questions and mismatches first. It is closed when the user has resolved each one and confirms the ledger. A finding against a commit itself (a wrong or stale message) is reported, not fixed: changing commits is out of scope.

Drafting cites only the ledger. A fact missing from it sends you back here, not to a guess.

## Writing the title

1. Use the template's title format.
2. Otherwise, follow the repository's recent PR titles (`gh pr list --state all --limit 20 --json title`): ticket prefix, type prefix, capitalization.
3. If the repository has none to follow, ask.

The summary is imperative, names the changed behavior rather than files, and says what the PR achieves, not a list of commits. Two changes joined by a comma is fine (`PROJ-12: Retry uploads on 503, drop the legacy client`).

When two type prefixes both fit (e.g. `refactor` vs `feat`), give the options with a recommendation instead of choosing silently. A type the branch prefix declares is the user's decision.

## Writing the description

The reader is a teammate who has the diff, the commits and the ticket. Write only what none of those say.

### Section by section

Every section except the brief description and what changed is a stub by default. Fill one only when you can name what the reader would otherwise miss. In practice most PRs end up with two or more stubs. Under a heading that is a question, the stub is "No."; under any other, "N/A". A stub can carry a short reason: "N/A (nothing consumes this yet)".

The rules below name one common template's headings. Map them onto the template's own headings, and treat any other heading as a stub by default too.

- **Brief description.** One or two sentences, each at most 25 words. Start with a verb, no subject: "Adds a retry with backoff to the upload client." Never open with "This PR".
- **Current behavior.** The problem or gap on the base branch, in one to three sentences. This is where the why goes: "The uploader gives up on the first 503, so the nightly sync fails about once a week." For new code, "N/A" or one sentence saying it doesn't exist. Do not recap lower PRs in the stack or what the project does.
- **What changed.** Prose, at most 120 words. Say the decision and its reason in the same sentence ("... because ..."). Longer only for a design PR, and then the length is reasoning, not inventory.
- **Breaking changes.** Only changes someone must act on, in prose, one sentence per consequence: who is affected and what they do. Group renames into one sentence ("Several `report` options were renamed; see `--help`."). A behavior change nobody must act on goes elsewhere.
- **Technical debt.** A real limitation or deferral, one to three sentences each: "Retries are not jittered yet, so clients that fail together retry together." Include gaps the PR makes visible (a feature added to one command but not its siblings).
- **Other information.** Operational notes only: a setup or deploy step, dependent PRs, a review order.

### Delegate instead of restating

- If a commit body already explains something, write "See the commit description." or quote it as a block quote after "Copied from the commit description:".
- Point at another section ("See 'Current behavior'.") instead of repeating it.
- Link a ticket, doc or upstream issue instead of summarizing it.

### Bullets

Prose by default. Use bullets only for parallel, independent items (two to five fixes, PR numbers, a review order), each at most 20 words. Never bullet breaking changes. If a bullet needs two sentences, it is a paragraph.

### Leave out

The diff, the commits or the ticket already say these.

- File, function or field inventories, line counts, sort orders and implementation steps.
- Test narration, version bumps, formatting changes, approaches tried and dropped.
- Process notes about the stack or the session ("kept self-contained in case ...").
- Glosses or definitions of terms and abbreviations the team already uses.
- Results beyond the one number that is the evidence for a claim ("false positives fell from 12 to 2 per day").

### Banned constructions

- Opening any section with "This PR".
- A closing recap.
- Em dashes. Use a comma, parentheses or a new sentence.
- A hedge that names nothing ("may help with performance"). A hedge names the unknown: "Whether this holds for files over 2 GB is untested."

### Allowed

- First person for a decision or an unknown: "I kept the old endpoint rather than migrating its callers here." "I couldn't find out why the cache was disabled."
- Italics on one load-bearing word: "The fix _also_ applies to archived uploads."
- A parenthetical aside that qualifies a claim.

### Other rules

- **Use the code's own terms.** If commits were reworded away from a term, keep the newer one.
- **Give the reason that makes a choice correct**, not just the choice. Write "uses `ValueError` because the input comes from a file, not a caller", not "uses `ValueError` because the docstring says so".
- **Syntax:** Markdown, backticks for code symbols, paths and commands, `<https://...>` for bare links. Do not hard-wrap. GitHub renders each newline in a PR body as a line break.

## The checklist

Tick a box only on evidence:

1. The project's checks passing on each branch (`gh pr checks N`, or the CI status of each branch).
2. Verification entries in the fact ledger (tests run, docs edited).
3. Otherwise, or if the ledger leaves it open, ask the user.

If a box's scope is unclear (e.g. whether "documentation" includes an external wiki), ask. If a box only partly holds, leave it unticked or tick it with a nested one-line note under it saying what is missing; ask the user which of the two. Tell the user the evidence for every tick. Never tick a box because the template expects it.

## Revising and presenting

1. Count before presenting. For each body, check:
   - each filled section other than Brief and What changed: name what the reader would miss without it, or stub it;
   - Brief: at most two sentences of at most 25 words each;
   - What changed: at most 120 words, or a stated reason it is a design PR;
   - bullet lines: each at most 20 words, none under breaking changes;
   - every sentence against the banned constructions.
   Cut until it passes. Revising means cutting, not explaining more.
2. Present every title and body verbatim, exactly as it will be posted, each body in its own fenced block. Never a summary or excerpt in its place. Put questions for the user after the drafts, not inside them.
3. Post only when the user asks. Use `gh pr edit N --title ... --body-file FILE`; `--body-file` avoids shell quoting. Mark PRs ready, or add reviewers, only when asked.
4. After posting, compare the live body (`gh pr view N --json body`) against the file.
