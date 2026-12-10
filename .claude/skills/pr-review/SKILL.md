---
name: pr-review
description: >-
  Review the current branch or pull request and settle the findings. Run it before creating a pull request (mode `fix`,
  the default): the reviewer only reports, and the session that wrote the change fixes, declines or asks. The CI review
  runs it as `full` when a pull request is opened, reopened, marked ready or asked for with `@claude review`, and as
  `incremental` on later pushes.
argument-hint: "[fix|full|incremental]"
---

# PR review

The mode is the argument; with none it is `fix`. The design follows howwe-backend's `/pr-review`, by way of
ai-integrator-api's, so they stay comparable; this repository has no reviewer agents of its own, so the built-in
`/code-review` is the one reviewer.

| Mode          | Where                                                     | Who reviews                                 | Ends with                                       |
|---------------|-----------------------------------------------------------|---------------------------------------------|-------------------------------------------------|
| `fix`         | the session that wrote the change, before it opens the PR | the built-in `/code-review`, report-only    | fixes applied, and Review notes for the PR body |
| `full`        | CI                                                        | the built-in `/code-review`, report-only    | inline comments and one summary                 |
| `incremental` | CI, on a push after a reviewed one                        | you alone, on the commits since that review | inline comments and one summary                 |

This repository is public, and so is everything a review posts or writes into a pull request. Say what an issue in
another repository asks for in your own words, never quote it, and never name a customer or a person at one.

Read `.claude/review.md` first. It says what to report and how severe each finding is. Conventions live in
`CONTRIBUTING.md`. Where a reviewer and those files disagree, the files win.

## 1. Scope (`fix` and `full`)

- **Base**: the pull request's base branch (`gh pr view --json baseRefName`), else `main`. Compare against
  `origin/<base>`; in `fix` mode run `git fetch origin <base>` first, since a local branch may be stale.
- **Files**: `git diff --name-only origin/<base>...HEAD`. In `fix` mode add the uncommitted and untracked files
  (`git diff --name-only HEAD`, `git ls-files --others --exclude-standard`).
- **In `fix` mode, commit before reviewing.** `/code-review` reviews commits, and a pull request needs them anyway. If
  the work is not committed and the user has asked neither for a commit nor for a pull request, ask before committing.
- **What has been said already**, when a pull request exists: its body (including any "Review notes"), its comments
  and reviews (`gh pr view <n> --json body,comments,reviews`), and its inline threads with their replies
  (`gh api repos/<owner>/<repo>/pulls/<n>/comments --paginate`).
- **What the change is for.** Find the issues it works on, and whether it closes them. An issue is written `#n`,
  `<owner>/<repo>#n` or as its URL. A link is a keyword directly followed by the issue, with at most a colon between:
  `Fixes #12`, `Closes: owner/repo#12`, `Part of #12`. The closing keywords are close, closes, closed, fix, fixes,
  fixed, resolve, resolves and resolved, in any case. A number anywhere else is cited as context and is not the work's
  issue: "(#466, #490)", a rule's source in brackets, a date or part of an id. A negated link ("does not fix #539") is
  still a link: GitHub closes the issue anyway, so count it as one.
  - With a pull request, the issues it closes: those GitHub lists, `gh pr view <n> --json closingIssuesReferences`
    (a closing link in the body, or a link in the Development sidebar), and those a closing link in a commit in
    `git log origin/<base>..HEAD` names, which that list may leave out. Where the call is refused, read the body for
    closing links too. A closing link closes only when the base is the repository's default branch
    (`gh api repos/<owner>/<repo> --jq .default_branch`; where that is refused, as in CI, take the branch **Base**
    falls back to above).
  - With a pull request, the issues it is part of: those a `Part of` link in the body or a commit names, and those a
    closing link names when the base is not the default branch (a stacked pull request). The change works on them
    without closing them.
  - With no pull request yet (`fix` mode): the issue the user named, else one a link in a commit in
    `git log origin/<base>..HEAD` names, else one the branch name gives as its issue (`<prefix>/<n>-…`, `issue-<n>`).
    Whether the pull request will close it is what the user asked for. If either is unclear, ask.

  Read each issue with its comments: `gh issue view <n> --comments` (with `-R <owner>/<repo>` for another repository),
  or where that is refused, as in a cloud session, `gh api repos/<owner>/<repo>/issues/<n>` and
  `gh api repos/<owner>/<repo>/issues/<n>/comments`. A result with a `pull_request` field is a pull request, not an
  issue. Read the parent epic too when the issue leans on it and your tools reach it. If an issue cannot be read, list
  it under "Depends on" (in `fix` mode, in the Review notes) and leave it out of the intent check. Write the intent in
  one sentence from the user's view: who notices the change, and what they can now do or no longer run into. With no
  issue, take it from the pull request body and the commit messages. If they do not say either, ask the user in `fix`
  mode before reviewing, since a review against the wrong goal is worse than none; in CI, write `Intent: none found`
  and skip section 2's intent check.

## 2. Run the review (`fix` and `full`)

Run the built-in `/code-review high --max-findings all origin/<base>...HEAD`, without `--fix` and without `--comment`.
Pass `--max-findings all`: high effort caps the list otherwise, and a value set in an earlier session would apply. The
value then stays for the user's own later `/code-review` runs, so in `fix` mode say so in the closing report (section 4,
step 3). It starts its own reviewers in fresh contexts and returns its findings to you. If it is not available, for
example when a CI run does not offer it, do that review yourself: read every changed file in full and the callers of
what changed, and apply `.claude/review.md`.

### Check the change against its intent

`/code-review` looks for defects in what the code does. It does not ask whether that is what was wanted, so do that
yourself once it has reported, from the intent and the issue (section 1), and add what you find to its findings:

- **What the issue promises.** Check every acceptance criterion, or each thing the issue's user-view part says the
  user gets, of an issue the change closes; of one it is only part of, check what the pull request body says this
  change delivers. Follow the path a user takes through the changed code and say whether they get it. Where the path
  leaves this repository (a client rendering what this one returns, a service it calls), check up to what this
  repository hands on, and list the rest under "Depends on". A finding is one the change does not meet, or meets only
  for some of the cases the issue names (a language, a role, a surface, an empty or a failed state), including one
  the body lists as a follow-up while it closes the issue. Part of an issue left undone is not a finding when the
  change does not close the issue.
- **What the issue does not ask for.** A change in behaviour a user would notice (a new refusal, a changed default, a
  removed option, other wording, another order) that the issue does not ask for and the pull request body does not
  explain.

Judge the change against the issue, not the issue itself. If the issue looks like it asks for the wrong thing, that is
the product owner's call: in `fix` mode ask the user, and in CI leave it out.

## 3. Settle the findings

You are the judge. Take every finding through these steps.

1. **Check it against the code.** Read the lines it names. Drop what you cannot confirm by reading.
2. **Merge duplicates.** Keep the clearest version of each problem.
3. **Grade it** by `.claude/review.md`. An Important finding without its trace becomes a Nit.
4. **Decide.**
   - `fix`: **fix** it; **decline** it with a reason the reviewer could not know (the intent, a decision recorded in an
     issue or a pull request, a constraint elsewhere); or **ask the user**, when only they can decide (scope, product
     behaviour, a trade-off). Do not decline a finding because fixing it is work. An unmet part of an issue the pull
     request closes is not declined as a follow-up: build it, or link the issue with `Part of` instead.
   - `full` and `incremental`: **post** it, or **drop** it when it is already answered or declined (see Do not report
     in `.claude/review.md`).

## 4. Finish in `fix` mode

1. Apply the fixes.
2. Once all of them are in, run the checks `CONTRIBUTING.md` lists under Checks, the three builds included. Stage the
   change first: `scripts/check_plugin.py` reads git's index. A failure is yours to fix before the pull request.
3. Tell the user, one line each: the intent you reviewed against, what you fixed, what you declined and why, what
   needs their decision, and, if `/code-review` ran, that `--max-findings all` now stays set for their later
   `/code-review` runs until `--max-findings default`. Ask all your questions together, at the end; only a question
   section 1 asks (whether to commit, what the intent is) comes before the review.
4. Write the pull request body's Review notes, leaving out an empty list:

   ```markdown
   ## Review notes

   `/pr-review` ran on <short sha>.

   Intent: <one sentence> (<every issue it was checked against, each followed by "closes" or "part of", such as
   `#12 closes, <owner>/<repo>#7 part of`>)

   Delivers: <what the pull request body says this change delivers, in one sentence, or "not stated">

   With no issue, leave out the brackets. With no intent found, the line is `Intent: none found`.

   - **Declined:** <finding> — <reason>
   - **Left for a decision:** <finding> — <the question>
   - **Depends on:** <an issue that could not be read, or the part of a user's path in another repository>
   ```

   Write "Nothing declined." when every finding was fixed. The CI review reads these and does not raise a declined
   finding again unless the reason is wrong.

## 5. Finish in `full` and `incremental` mode

- **Inline comments.** Post each finding on its line with `mcp__github_inline_comment__create_inline_comment` and
  `confirmed: true`. Start it with its section in bold (**Important**, **Nit** or **Pre-existing**). When the fix is
  small and concrete, add a suggestion block. A finding with no line to sit on goes into the summary.
- **Summary.** It is the final content of this run's tracking comment, or a `gh pr comment` if there is no tracking
  comment.
  - The first line counts the findings: `Important: n · Nit: n · Pre-existing: n`.
  - Then a line that starts with the word Intent and a colon, with no formatting: the intent the review checked
    against in one sentence, followed by the issues it comes from, each with "closes" or "part of", in the same form
    as the Review notes (section 4), `Intent: none found` included. It is not a summary of what the change does.
  - Then the `Delivers:` line, in the same form as the Review notes: what the pull request body says this change
    delivers, so that a later review can tell whether that promise changed.
  - Say "No Important findings." when there are none.
  - In `incremental` mode, say which earlier findings the new commits address.
  - List "Depends on" items and "Still open" items (see below).
  - Name any file you could not read, and give no verdict on it.
  - The last line records what was reviewed: the words Reviewed commit, a colon, a space and the full 40-character sha
    from `git rev-parse HEAD`, with no backticks, bold or other formatting. For example:
    Reviewed commit: 0123456789abcdef0123456789abcdef01234567
    In CI, HEAD is the pull request's head commit, which the action checks out in place of GitHub's merge commit.
  - Keep nothing in HTML comments, this line included: the action strips them from every comment it writes.
  - No praise and no summary of what the change does.
- **Never post a finding a third time.** If one has been raised twice and is still open without a reply, list it once
  under "Still open" in the summary instead.

### CI specifics

- The action restores `CLAUDE.md` and `.claude/` from the base branch, so these rules are the base branch's own. When
  the pull request changes those files, review its own versions, which are kept under `.claude-pr/` and shown by
  `gh pr diff`. The difference from the checkout is not a finding.
- Do not install anything, build or run the checks. The "CI" workflow runs the frontmatter, tool-name, shared-copy and
  plugin-layout checks, `claude plugin validate` and the three builds on every push; review by reading. Never mention
  what you chose not to run.

## Incremental mode

1. **Find the last review.** It is the newest comment whose author login is `claude` and which contains a line
   matching `Reviewed commit: [0-9a-f]{40}`, anywhere in the comment (`gh pr view <n> --json comments`). Its sha is
   where this review starts. If there is none, run `full` mode instead.
2. **Read what has been said since then**: the comments, reviews and inline threads with their replies, as in section 1.
3. **List the new commits**: `git log --format=%H <sha>..HEAD --not origin/<base>`. For a merge commit, review only
   what its conflict resolution changed (`git show --remerge-diff <merge>`, which is empty for a clean merge). If
   nothing is left to review (clean merges from the base branch alone), still find the intent again and compare it as
   in step 5. When it matches, the summary is "No new changes.", followed by the `Intent:` and `Delivers:` lines and
   the Reviewed commit line for the new HEAD. When it does not, check the whole change against it as in step 5.
4. **If `<sha>` is no longer an ancestor of HEAD** (`git merge-base --is-ancestor <sha> HEAD` fails after a rebase or
   a force-push), review `origin/<base>...HEAD`, and report only what no earlier comment raised.
5. **Review the new commits yourself**, without subagents and without `/code-review`. Use `git show` for each commit,
   and read every file they touch in full, along with the callers of what changed. Apply `.claude/review.md`.
   Find the intent again as in section 1, since the pull request body or its issues may have changed since the last
   review. The intent matches when all of these hold:
   - the issues and their "closes" or "part of" are those on the last review's `Intent:` line (compare the issues,
     not the wording of the sentence);
   - what the pull request body says this change delivers is what the last review's `Delivers:` line records
     (compare what is promised, not the wording);
   - none of the issues changed since that review started: each one's `updatedAt` (`gh issue view <n> --json updatedAt`,
     with `-R` for another repository) is not later than the `createdAt` of the last review's comment. That is when its
     run began, before it read the issues, for the action's tracking comment (it starts with "Claude finished"); a
     summary posted with `gh pr comment` was created at the end of its run, so after one of those count every issue as
     changed. An edited body, a new comment, a label or an assignee all count, which may cost a whole-change review that
     was not needed. So does a pull request that links the issue with a closing keyword, this one included when it was
     linked after that review; a `Part of` link, or a commit or pull request that only mentions the issue, does not. An
     issue you cannot read counts as unchanged and stays under "Depends on";
   - step 4 did not apply.

   When it matches, check the new commits against the intent as in section 2, and say in the summary which unmet parts
   of the issue they now meet. Otherwise, or when the last review has no `Intent:` or no `Delivers:` line, check the
   whole change, `origin/<base>...HEAD`, against the intent, reporting only what no earlier comment raised.
6. **Finish** as in section 5.
