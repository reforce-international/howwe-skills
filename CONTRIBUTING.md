# Contributing

Skills for working with Howwe in Claude, ChatGPT and Microsoft Copilot. One source of truth for the methodology, packaged per platform.

The skills use the Howwe MCP server (`https://api.howwe.io/v1/mcp`). Every user signs in with their own Howwe account.

`README.md` is for customers: Anthropic's directory shows it as the plugin's listing. Keep it about what the plugin does and what it connects to, at least 40 words outside code blocks, with full GitHub links rather than relative ones, since the directory may show it outside GitHub. Put everything about building and publishing here.

## Structure

```
README.md                         the listing customers read
CONTRIBUTING.md                   this file
LICENSE                           Apache License 2.0, named in both plugin.json files and the README
NOTICE                            attribution that copies must keep (Apache 2.0, section 4(d))
skills/<name>/SKILL.md            the skill (open Agent Skills format)
skills/<name>/references/         Howwe methodology the skill reads
skills/<name>/agents/openai.yaml  optional ChatGPT display metadata
.claude-plugin/plugin.json        Claude plugin manifest
.claude-plugin/icon.png           Claude plugin icon, 2048×2048
.claude-plugin/marketplace.json   lets this repo act as a Claude marketplace
.mcp.json                         Howwe MCP connector for the Claude plugin
openai/                           the OpenAI plugin: its package, build and publishing notes
microsoft/                        the Microsoft 365 Copilot connector: its package, build and publishing notes
scripts/                          checks, and the zips per skill
tools.snapshot.json               known MCP tool names for the contract test
```

Each AI vendor that takes an uploaded package has a folder of its own: the package's sources, a `build.sh` that writes `dist/<vendor>/`, and a README on publishing it. Claude is the exception: it installs the plugin straight from this repository, and its directory and marketplaces need the skills as real files inside the plugin's folder, without symbolic links. So the Claude plugin is the repository root and reads `skills/` where it is, instead of keeping a second copy of every skill in a folder of its own.

`agents/openai.yaml` stays in each skill, since that is where OpenAI's tools look for it.

`LICENSE` and `NOTICE` travel with every package that may hold them. The Claude plugin is the repository root, so it has both. `scripts/build.sh` puts them in each skill's zip as `LICENSE.txt` and `NOTICE.txt`, since skill uploads such as Microsoft's list the file types they take by extension, `.txt` among them. `openai/build.sh` puts them at the root of the OpenAI ZIP: OpenAI's documentation names the files a plugin root holds and sets no rule against others. The Microsoft 365 app package holds only what its manifest declares, since Microsoft's [packaging guidance](https://learn.microsoft.com/en-us/plugins/package-plugin) allows no unrelated artifacts in it.

## Install

**Claude.** Install the Howwe plugin from the Claude directory. Before it is listed, an admin can add this repository as a plugin marketplace and make the plugin required for the organization.

**ChatGPT.** Install the Howwe plugin from the plugin directory. Until the skills are part of it, upload `dist/skills/<skill>.zip` under Skills.

**Microsoft 365 Copilot.** Add the Howwe connector from the Connectors Gallery, once an admin has approved it for the organization.

**Microsoft Copilot Studio.** Add the skill to an agent under Skills, using `dist/skills/<skill>.zip`.

## Writing skills

1. Keep the frontmatter to `name` and `description`. Nothing platform specific.
2. Refer to Howwe MCP tools by name in backticks, for example `read_initiative_tree`. Never refer to a specific AI product's UI.
3. Put methodology in `references/`, keep `SKILL.md` short.
4. No scripts for now. Plain Markdown works everywhere.
5. Test each skill in Claude, ChatGPT and Copilot before release.
6. Keep skills customer agnostic. Customer names, people, plans and templates belong in the customer's own profile (see the `customer-profile` skill), never in this public repository.
7. Shared references (`howwe-model.md`, `report-practice.md`, `writing-to-howwe.md`) are copied into each skill that uses them, since every skill is packaged on its own. Edit one copy and copy it to the others.
8. Every skill that writes to Howwe follows `writing-to-howwe.md`: show the changes, wait for a yes, then write.
9. Write for the customer. The skills are the customer's tool: no references to Howwe staff or consultants.
10. When a skill is added, renamed or starts doing something new, update its row in `README.md`, and the "Your data" section there when the skill sends, stores or changes something new.

## Checks

```
python3 scripts/check_descriptions.py  # frontmatter passes claude.ai's upload rules
python3 scripts/check_tools.py   # tool names in skills exist on the MCP server
bash scripts/check_shared.sh     # shared references are identical in every skill
claude plugin validate .         # Claude plugin structure
bash scripts/build.sh            # zips per skill in dist/skills/
bash openai/build.sh             # the OpenAI plugin, dist/openai/howwe.zip
bash microsoft/build.sh          # the Microsoft 365 app package, dist/microsoft/howwe.zip
```

CI runs all of them on pushes to `main`, on pull requests and every weekday morning. With the `HOWWE_MCP_TOKEN` secret set, the contract test checks against the live server; without it, against `tools.snapshot.json`.

The MCP server does rename and replace tools: in November 2026 the goal tools took the app's words and the single-item write tools became batch tools (`create_activity` became `create_activities`, `complete_item` became `complete_items`). Without the secret, CI cannot see such a change, so run `HOWWE_MCP_TOKEN=... python3 scripts/check_tools.py` against the live server before merging, and refresh the snapshot with `--update-snapshot`. Customers on ChatGPT and Copilot install the zips by hand, so tell them to upload new ones after a release.

## Publishing

**Claude.** Merging to `main` publishes to the marketplaces that read this repository. In Anthropic's directory the plugin is a submission of its own, a plugin bundle from this repository's root, separate from the Howwe connector's listing. Submitted from the same organization as the connector, the two can be paired. Submit and follow it at [claude.ai/directory/manage](https://claude.ai/directory/manage). Once listed, the directory scans each new commit on `main`, and a version that passes goes live according to the plugin's publish setting: by default, someone selects **Publish** in the portal and an Anthropic reviewer publishes it. Raise `version` in `.claude-plugin/plugin.json` with every release.

**OpenAI.** See [`openai/README.md`](openai/README.md). Merging does not publish there: every new package is reviewed.

**Microsoft.** See [`microsoft/README.md`](microsoft/README.md). Merging does not publish there either: every new package is certified in Partner Center.
