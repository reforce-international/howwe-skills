# Contributing

Skills for working with Howwe in Claude, ChatGPT and Microsoft Copilot. One source of truth for the methodology, packaged per platform.

The skills use the Howwe MCP server (`https://api.howwe.io/v1/mcp`). Every user signs in with their own Howwe account.

`plugin/README.md` is for customers: Anthropic's directory shows it as the plugin's listing. Keep it about what the plugin does and what it connects to, at least 40 words outside code blocks, with full GitHub links rather than relative ones, since the directory may show it outside GitHub. Put everything about building and publishing here. The repository's own `README.md` is its landing page on GitHub: keep it short and point to the listing.

## Structure

```
README.md                                landing page on GitHub
CONTRIBUTING.md                          this file
LICENSE                                  Apache License 2.0, named in both plugin.json files and the listing
NOTICE                                   attribution that copies must keep (Apache 2.0, section 4(d))
.claude-plugin/marketplace.json          lets this repo act as a Claude marketplace, with the plugin in plugin/
plugin/                                  the Claude plugin, the only folder Anthropic's directory reads
plugin/README.md                         the listing customers read
plugin/LICENSE, plugin/NOTICE            copies of the root files, kept identical by the checks
plugin/.claude-plugin/plugin.json        Claude plugin manifest
plugin/.claude-plugin/icon.png           Claude plugin icon, 2048×2048
plugin/.mcp.json                         Howwe MCP connector for the Claude plugin
plugin/skills/<name>/SKILL.md            the skill (open Agent Skills format)
plugin/skills/<name>/references/         Howwe methodology the skill reads
plugin/skills/<name>/agents/openai.yaml  optional ChatGPT display metadata
openai/                                  the OpenAI plugin: its package, build and publishing notes
microsoft/                               the Microsoft 365 Copilot connector: its package, build and publishing notes
scripts/                                 checks, and the zips per skill
tools.snapshot.json                      known MCP tool names for the contract test
CLAUDE.md, .claude/                      for Claude Code in this repository: the review rules and the /pr-review skill
.github/workflows/                       CI, and Claude's review of pull requests (needs the CLAUDE_CODE_OAUTH_TOKEN secret)
```

Each AI vendor that takes an uploaded package has a folder of its own: the package's sources, a `build.sh` that writes `dist/<vendor>/`, and a README on publishing it. Claude is the exception: it installs the plugin straight from this repository, and its directory and marketplaces need the skills as real files inside the plugin's folder, without symbolic links. So the skills live in `plugin/skills/`, and the other vendors' builds copy them from there, instead of keeping a second copy of every skill.

Anthropic's directory checks everything in `plugin/`. Keep scripts, checks, code that reads credentials and the other vendors' packages outside it: the portal's validation takes no scripts from a publisher that is not verified, and holds code that reads credentials for review. `scripts/check_plugin.py` keeps `plugin/` to the layout above, and `plugin.json` and `.mcp.json` to descriptive fields and the remote Howwe server, since `claude plugin validate` takes hooks, commands and local servers that run programs on the user's computer.

`agents/openai.yaml` stays in each skill, since that is where OpenAI's tools look for it. It is the one piece of another vendor's package inside `plugin/`: plain YAML that Claude ignores. `microsoft/build.sh` leaves it out.

`LICENSE` and `NOTICE` travel with every package that may hold them. `plugin/` holds copies of both, since the directory reads only that folder, and `scripts/check_shared.sh` checks that they equal the root files. `scripts/build.sh` puts them in each skill's zip as `LICENSE.txt` and `NOTICE.txt`, since skill uploads such as Microsoft's list the file types they take by extension, `.txt` among them. `openai/build.sh` puts them at the root of the OpenAI ZIP: OpenAI's documentation names the files a plugin root holds and sets no rule against others. The Microsoft 365 app package holds only what its manifest declares, since Microsoft's [packaging guidance](https://learn.microsoft.com/en-us/plugins/package-plugin) allows no unrelated artifacts in it.

## Install

**Claude.** Install the Howwe plugin from the Claude directory. Before it is listed, an admin can add this repository as a plugin marketplace and make the plugin required for the organization.

**ChatGPT.** Install the Howwe plugin from the plugin directory. Until the skills are part of it, upload `dist/skills/<skill>.zip` under Skills.

**Microsoft 365 Copilot.** Add the Howwe connector from the Connectors Gallery, once an admin has approved it for the organization.

**Microsoft Copilot Studio.** Add the skill to an agent under Skills, using `dist/skills/<skill>.zip`.

## Writing skills

1. Keep the frontmatter to `name` and `description`, one line each. Nothing platform specific. Put the description in single quotes and write each apostrophe in it twice, so that YAML reads it as written whatever it holds.
2. Refer to Howwe MCP tools by name in backticks, for example `read_initiative_tree`. Never refer to a specific AI product's UI.
3. Put methodology in `references/`, keep `SKILL.md` short.
4. No scripts for now. Plain Markdown works everywhere.
5. Test each skill in Claude, ChatGPT and Copilot before release.
6. Keep skills customer agnostic. Customer names, people, plans and templates belong in the customer's own profile (see the `customer-profile` skill), never in this public repository.
7. Shared references (`howwe-model.md`, `report-practice.md`, `writing-to-howwe.md`) are copied into each skill that uses them, since every skill is packaged on its own. Edit one copy and copy it to the others.
8. Every skill that writes to Howwe follows `writing-to-howwe.md`: show the changes, wait for a yes, then write.
9. Write for the customer. The skills are the customer's tool: no references to Howwe staff or consultants.
10. When a skill is added, renamed or starts doing something new, update its row in `plugin/README.md`, and the "Your data" section there when the skill sends, stores or changes something new.

## Checks

```
python3 scripts/check_descriptions.py  # frontmatter is valid YAML and passes claude.ai's upload rules
python3 scripts/check_tools.py         # tool names in skills exist on the MCP server
bash scripts/check_shared.sh           # shared references and license copies are identical
python3 scripts/check_plugin.py        # plugin/ holds only the plugin's files (reads git's index)
claude plugin validate . --strict      # the marketplace
claude plugin validate plugin --profile directory --strict  # the plugin, by the directory's rules
bash scripts/build.sh                  # zips per skill in dist/skills/
bash openai/build.sh                   # the OpenAI plugin, dist/openai/howwe.zip
bash microsoft/build.sh                # the Microsoft 365 app package, dist/microsoft/howwe.zip
```

CI runs all of them on pushes to `main`, on pull requests and every weekday morning. With the `HOWWE_MCP_TOKEN` secret set, the contract test checks against the live server; without it, against `tools.snapshot.json`. The contract test runs in a CI job of its own, since the secret must never share a job with the packages fetched from npm, and so do the builds, so that nothing fetched from npm can change the packages CI uploads.

The builds copy only the files git tracks, as they are in the working tree (`scripts/copy_tracked.sh`), so a stray script, notes or `.DS_Store` never goes into a package unchecked. They need a git clone, not a downloaded ZIP. `microsoft/build.sh` also stops when its package holds anything its manifest does not declare.

CI runs the latest Claude CLI on purpose: like the weekday run against the MCP server, it shows early when the directory's rules change. If it turns `main` red with no change here, fix what it reports, or pin the CLI's version in `ci.yml` until you have.

The MCP server does rename and replace tools: in November 2026 the goal tools took the app's words and the single-item write tools became batch tools (`create_activity` became `create_activities`, `complete_item` became `complete_items`). Without the secret, CI cannot see such a change, so run `HOWWE_MCP_TOKEN=... python3 scripts/check_tools.py` against the live server before merging, and refresh the snapshot with `--update-snapshot`. When the snapshot gains a tool, check whether it sends email, sends text that Claude writes to anyone, changes access or deletes, and if it does, add it to "What the Howwe connector can do" in `plugin/README.md`: Anthropic's directory refuses a version whose server has such tools undescribed. Customers on ChatGPT and Copilot install the zips by hand, so tell them to upload new ones after a release.

## Publishing

**Claude.** Merging to `main` publishes to the marketplaces that read this repository. In Anthropic's directory the plugin is a submission of its own, a plugin bundle from this repository with `plugin` as the plugin path, separate from the Howwe connector's listing. Submitted from the same organization as the connector, the two can be paired. Submit and follow it at [claude.ai/directory/manage](https://claude.ai/directory/manage). Once listed, the directory scans each new commit on `main`, and a version that passes goes live according to the plugin's publish setting: by default, someone selects **Publish** in the portal and an Anthropic reviewer publishes it. The directory runs more checks than `claude plugin validate`, so validate a branch in the portal before merging a change to `plugin/` that is more than text. Raise `version` in `plugin/.claude-plugin/plugin.json` with every release.

What the directory's policy check refuses, as it reported on a failed submission in December 2026. It reads every file in `plugin/` and matches words, so a harmless phrase can fail a version; it names a file but not the words.

- Install steps, shell and download commands, package manager names, variables, and the names of settings or credentials files.
- Web addresses, bare domains and email addresses.
- Hook names, names of agent instruction files, command-line options of Claude Code, and steps that start another AI agent.
- Character codes, configuration placeholders in a skill's text, and links that are not plain `[text](target)`.

The first two may stay in `plugin/README.md` and `plugin/LICENSE`, and addresses in the link fields of `plugin.json` and `.mcp.json`. Nowhere else: not in a skill, its references, `NOTICE` or a description. `claude plugin validate` does not run this check, so only the portal shows whether a change passes.

**OpenAI.** See [`openai/README.md`](openai/README.md). Merging does not publish there: every new package is reviewed.

**Microsoft.** See [`microsoft/README.md`](microsoft/README.md). Merging does not publish there either: every new package is certified in Partner Center.
