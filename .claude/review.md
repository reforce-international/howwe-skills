# Review rules: howwe-skills

What a review of a change to this repository reports, and how severe each finding is. Every review reads this file: the
`/pr-review` skill, the built-in `/code-review` (through `CLAUDE.md`), and the CI review.

It holds no conventions of its own. How skills are written, packaged and published lives in `CONTRIBUTING.md`; the rules
below only say when a review must check it, and how severe a breach is. How a review runs and posts lives in
`.claude/skills/pr-review/SKILL.md`.

Most of what changes here is text that an AI assistant follows, not code. Review it as instructions: read a changed
skill from the top as the assistant would, with its `references/`, and ask what it would now do differently.

## Severity

- **Important**: a defect to fix before merge.
  - The change does not do what its issue asks: an acceptance criterion or a promise in the issue's user-view part
    that it does not meet, in a pull request that closes the issue (even when the body lists it as a follow-up), or
    that the body says this change delivers. Behaviour the issue does not ask for and the pull request body does not
    explain is a Nit, unless another rule here makes it Important. The issue, whether the pull request closes it, and
    the intent come from the `/pr-review` skill, section 1; a review that has not found them that way skips this rule.
  - A skill that now tells the assistant to do the wrong thing: a step that contradicts the skill's own `references/`,
    a field or argument the references do not give the tool, two instructions that cannot both be followed, or a
    reworded line that no longer says what to do.
  - A write to Howwe that the user has not seen and said yes to: a skill, or a line in one, that changes, completes,
    archives or deletes something without the show-and-wait rule in `writing-to-howwe.md`.
  - Something that must not be in a public repository: a customer's name, people, plans or templates; Howwe staff or
    consultants; a token, key or password; an address that is not public.
  - Text in `plugin/` that Anthropic's directory fails a submission for: `CONTRIBUTING.md` § Publishing, "What the
    directory's policy check refuses". The directory matches words, so a harmless phrase counts.
  - A skill that refers to one AI product's interface (`CONTRIBUTING.md` § Writing skills, rule 2). Every skill is also
    packaged for ChatGPT and Copilot.
  - The listing no longer true: a tool that sends email, changes access or deletes, added to `tools.snapshot.json` and
    not described in `plugin/README.md` under "What the Howwe connector can do"; or a skill that sends, stores or
    changes something new with "Your data" there unchanged.
  - A change under `plugin/` without a higher `version` in `plugin/.claude-plugin/plugin.json`.
  - A package that can hold a file nobody checked: a build that copies other than through `scripts/copy_tracked.sh`,
    or a check that stops looking at part of what it guards.
  - A workflow that gives a secret to more than it needs: a secret in a job that runs packages fetched from npm, a
    `pull_request_target` trigger, wider `permissions`, or a checkout that keeps its credentials.
- **Nit**: worth fixing, never blocks.
- **Pre-existing**: a real defect in text or code the change did not touch. One line each.

No section has a cap: report every finding that survives checking. What keeps a review short is the "Do not report" list
below, not a limit on the count.

An Important finding carries its trace: the `file:line`, the words on it, and what the assistant, the directory or the
build does with them. Without the trace it is a Nit at most. Style, tone and wording that changes nothing an assistant
does are never Important.

## Always check

Each rule has a trigger you can see in the diff, and the place that says what is right.

- **A `SKILL.md` changes**: `CONTRIBUTING.md` § Writing skills, all ten rules. Read the whole skill, not the changed
  lines alone, and each file under its `references/` that the change leans on.
- **A line that names an MCP tool changes**: the tool's fields and arguments in that skill's `references/howwe-model.md`.
  CI checks that the name exists; nothing checks how it is used.
- **A skill starts writing to Howwe, or its writing step changes**: `references/writing-to-howwe.md` in that skill.
- **A shared reference changes** (`howwe-model.md`, `report-practice.md`, `writing-to-howwe.md`): every skill that
  holds a copy still agrees with it. CI checks that the copies are identical, not that the skills follow them.
- **A skill is added, renamed or does something new**: its row in `plugin/README.md`, and "Your data" there.
- **`tools.snapshot.json` gains a tool**: `CONTRIBUTING.md` § Checks, the last paragraph.
- **Anything under `plugin/` changes**: `CONTRIBUTING.md` § Publishing, "What the directory's policy check refuses",
  on every changed line, and `version`.
- **`plugin/README.md` changes**: `CONTRIBUTING.md`, the third paragraph. Every claim in it is still true of the
  skills and the connector.
- **`openai/` or `microsoft/` changes**: that folder's README. Say in the summary that the package needs a new
  submission, since merging does not publish there.
- **A build or check script, or a workflow, changes**: `CONTRIBUTING.md` § Checks. Say what the script no longer
  catches, or what the job can now reach.

## Do not report

- Whether the issue asks for the right thing. That is the product owner's call: the review checks the change against
  the issue, and in `fix` mode the author asks the user.
- What CI decides: frontmatter form (`check_descriptions.py`), whether a tool name exists (`check_tools.py`), whether
  shared copies and license copies are identical (`check_shared.sh`), which files and manifest fields `plugin/` may
  hold (`check_plugin.py`), `claude plugin validate`, and whether the packages build.
- Whether Anthropic's directory will pass the change. Report the text rules above; the verdict is the directory's.
- A point already raised on this pull request that the author answered, or one the pull request body's "Review notes"
  declines with a reason. If the answer or the reason is wrong, say why in one line, once.
- A question the repository answers. Never ask the author to confirm something you can check by reading: check it,
  and report it only if it is wrong.
- A concern that depends on the Howwe MCP server, another repository or a vendor's portal. List it once, under
  "Depends on", in the summary.
- The pull request's description restated, its own "Not verified" or "Known" lists, its follow-ups (except an unmet
  part of an issue it closes, see Severity), or a point you yourself call harmless.
- Process reminders: testing in each assistant, submitting a package, updating an issue.
- Anything that could be an artefact of the checkout, such as missing history or a file that looks uncommitted.
- Praise, or a summary of what the change does.

## Paths

- Skip: `LICENSE`, `plugin/LICENSE`, `dist/`, images.
- `tools.snapshot.json`: only the tools it gains or loses.
- `README.md` and `CONTRIBUTING.md`: report only a statement that contradicts the repository.
