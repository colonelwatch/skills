---
name: pr-author
description: User's guidelines for authoring pull request titles and descriptions, including each PR of a GitHub stacked PR (`gh stack`). Use when writing or revising a PR title or description, in conjunction with another PR authoring skill if it is available.
compatibility: Requires `git` and `gh` (with the `gh stack` extension for stacked PRs).
---

# Guidelines for authoring pull requests

These guidelines are a reflection of their own process for authoring PR descriptions, applied on top of existing guidelines. If these guidelines conflict with the existing ones, confirm the next steps with the user.

They cover titles and descriptions only. Opening PRs, rebasing and linking the stack, and changing commits are out of scope: if one of them is needed, stop and report it.

Run scripts relative to this skill's directory. All scripts in `scripts` are expected to be executable; execute them directly, without an interpreter (e.g. no `bash`).

## Choosing the template

Source the template, and any title format that comes with it, in this order: one the user pasted or named; one in memory, if memory is available; a `.github/pull_request_template.md` (or `.github/PULL_REQUEST_TEMPLATE/`) in the repository. If none is found, ask the user for one rather than inventing sections.

Keep the template's headings, their order and its checklist verbatim. In a stack, read a checkbox about rebasing onto the main branch as the bottom PR being rebased onto it and each other PR onto the branch below.

## Bailing if upstream is not ready

A PR description summarizes a diff against its base, so a description written against the wrong base, or against branches that will still change, is wrong on arrival. Before writing, run `scripts/check_stack.sh REMOTE BASE BRANCH...`, with the branches listed from the bottom of the stack to the top (`gh stack view` lists them; a lone PR is a stack of one). Run it from inside the repository, e.g. `scripts/check_stack.sh origin main feat/1-lint feat/2-tests`.

It prints one line per branch above the base and exits non-zero unless all of these hold, which is what "ready" means here:

- the working tree is clean, so the local branches are what gets described;
- each branch, and the base, exists on the remote and matches its local copy (so a stale local base fails on purpose: the descriptions are written from local branches);
- each branch is based on the tip of the branch below it (its merge base with that branch is that branch's tip), so its diff holds only its own commits;
- each branch has at least one commit over the branch below it; and
- each branch's open PR, if it has one, has the branch below it as its base.

If it fails, do not write anything. Report its output and what would fix it, and stop.

## Gathering the material

For each PR, read `git log --reverse BASE..BRANCH` (full messages) and `git diff BASE...BRANCH`, where `BASE` is the branch below. Describe only that PR's own commits; content from lower PRs belongs to their descriptions.

The commit messages are the source of motivation and context that the diff lacks; `commit-author` is where session transcripts get mined into them. If a change's motivation is in neither the diff nor the commit messages, ask the user rather than guessing.

## Writing the title

Follow the template's title format. Otherwise use a Conventional Commits type and an imperative, lower-case summary of what the PR achieves for the reviewer, not a list of its commits.

When the type is a judgment call (e.g. `refactor` vs `feat` for a change with a small new behavior), present the options to the user with a recommendation instead of choosing silently.

## Writing the description

- **Summaries are lossy on purpose.** Do not restate what the diff already shows: no function or field names, sort orders or implementation steps unless the reviewer needs them to follow the change. The brief description is one or two sentences; each bullet under what changed is one behavior, not one edit.
- **After the summary, surface what appears only in the commit messages**: motivation and context a reviewer cannot recover from the code. Leave out findings about approaches the code does not take, such as a cross-check against a model it does not use; they belong in the commit history.
- **Describe the current behavior as of the base branch**, which in a stack includes what lower PRs removed or changed; skim `git log --oneline` of the lower branches for this.
- **Use the code's own terms.** If commit messages were reworded away from a term (e.g. "lasso" to "L1 penalty"), keep the newer one.
- **Give the reason that makes a choice correct**, not just the choice. For example, "adds `noqa: TRY004`: these checks validate data read from files, not a caller's argument, so a failure is a `ValueError`", not "adds `noqa: TRY004` because the docstrings document `ValueError`".
- **State contrasts explicitly.** When a sentence only makes sense against an alternative, name the alternative ("unlike the cluster-robust score test, McNemar's test ...").
- **Cut what is not relevant to this PR**, e.g. a result from an approach the stack later dropped.
- **Write for the audience's background.** Spell out abbreviations ("one-standard-error", not "one-SE"). Explain a concept rooted in another field in a sentence (e.g. that a "rotation" is a change of basis). Say whether a limitation comes from the mathematics or from the program.
- **Breaking changes** are changes users of the code or its outputs must act on. A behavior change nobody must act on goes under another section, not under breaking changes.
- **Technical debt** includes gaps the PR makes visible, e.g. a feature (such as JSON output) that this PR adds to one command but not to the others.
- **Empty sections:** under a heading that is a question, write "No."; under any other heading, write "N/A".
- **Syntax:** Markdown, using backticks for code symbols, paths and command names, and `<https://...>` for verbatim links. Do not hard-wrap lines: GitHub renders each newline in a PR description as a line break.

## The checklist

Leave every box unticked unless you have evidence for it, such as the project's checks passing on each branch or a transcript showing they were run. Tick a box only after telling the user what the evidence is. If the evidence is partial, say what is missing and let the user decide. Never tick a box only because the template expects it to be ticked.

## Revising and presenting

1. Immediately before presenting, do a revise pass for to-the-point language and for didactic clarity for a technical reader. Keep in mind that the reader has the diff, the commit messages and the linked issue, but not the session transcript.
2. Present every title and description to the user in the session before anything is posted, as a draft or otherwise.
3. Post only when the user asks. Use `gh pr edit N --title ... --body-file FILE`; `--body-file` avoids shell quoting of the body. Mark PRs ready, or add reviewers, only when asked.
4. After posting, compare the live body (`gh pr view N --json body`) against the file to check that nothing was lost.
