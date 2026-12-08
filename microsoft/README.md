# Microsoft 365 Copilot connector

The Howwe connector for Microsoft 365 Copilot, a federated connector in the Connectors Gallery. `package/` is the root of the ZIP, a Microsoft 365 app package: `manifest.json` (app manifest 1.30) declares the Howwe MCP server under `agentConnectors`, and `color.png` (192×192) and `outline.png` (32×32, white on transparent) are its icons.

```
bash microsoft/build.sh                 # dist/microsoft/howwe.zip, the MCP server only
bash microsoft/build.sh --with-skills   # the same, with skills/ declared in agentSkills
```

## Sign-in

Microsoft signs users in through an OAuth client registration of its own, made in the [Teams Developer Portal](https://dev.teams.microsoft.com) under **Tools** > **OAuth client registration**. It uses neither client ID metadata documents nor, since Auth0 has no registration endpoint, dynamic registration, so the registration holds the client ID and secret of an Auth0 application of its own, whose callback is `https://teams.microsoft.com/api/platform/v1.0/oAuthRedirect`.

`referenceId` in `package/manifest.json` is that registration's ID. It names the registration and is no secret. The registration must allow its use by any Microsoft 365 organization, or the connector signs in only in Howwe's own tenant. Adding the MCP server to Microsoft 365 Copilot by hand with this registration works.

## Publishing

Test the package before submitting it: upload it in the Microsoft 365 admin center (**Manage apps** > **Upload custom app**), or with `atk install --file-path dist/microsoft/howwe.zip --scope Personal`, and check it with the Developer Portal's app validation.

Submit it in [Partner Center](https://partner.microsoft.com) under the federated connector program. Merging does not publish it: every package is certified by Microsoft. The submission asks for a test account with setup steps for the reviewers, the list of tools, at least three prompts with their expected answers, a short description of at most 80 characters, up to ten synonyms, and documentation, privacy and support links. Each customer's admin approves the connector before their organization can use it, and users need a Microsoft 365 Copilot license.

- The package holds no list of tools: Copilot reads them from the server with `tools/list`, which manifest 1.29 and later allow, so a renamed or new tool needs no new package. Every tool needs a title and `readOnlyHint`, which the server sets, and tools that write need the user's approval by default.
- Microsoft's submission page speaks of read-only search and fetch tools, while its overview of federated connectors supports tools that write. Confirm with Microsoft that the gallery takes ours, which do both.
- Raise `version` in `package/manifest.json` for every upload, and never change `id`.
- The description, in the manifest and in the listing, must link to signing up, getting started, contact and help; certification refused 1.0.0 for lacking them. 1.0.1 links to `https://www.howwe.io/#book-demo`, `https://www.howwe.io/mcp`, `https://help.howwe.io` and `help@howwe.io`.
- Every listing screenshot needs a caption that names the feature it shows. `copilot_screenshot_captioned_1366x768.png` is `copilot_screenshot_1366x768.png` with one.
- The reviewers try every tool with the test account, so it must be a tenant admin in its tenant, which must have AI and the MCP server on. Without the admin role, `create_initiatives` and `create_teams` are refused (`wrong_role`), and most of the tools that write cannot be tried.
- `--with-skills` adds `skills/`, without each skill's `agents/` folder of ChatGPT metadata, and declares each skill in `agentSkills`, at most 20 skills with at most 20 files besides `SKILL.md` each. That is how a Microsoft 365 plugin carries skills. Confirm with Microsoft that a gallery connector may.

Microsoft's documentation: [submit a federated connector](https://learn.microsoft.com/en-us/microsoft-365/copilot/connectors/submit-federated-connector), [federated connectors](https://learn.microsoft.com/en-us/microsoft-365/copilot/connectors/federated-connectors-overview), [remote MCP servers in a plugin](https://learn.microsoft.com/en-us/plugins/configure-plugin-mcp-servers), [package a plugin](https://learn.microsoft.com/en-us/plugins/package-plugin), [plugins with skills](https://learn.microsoft.com/en-us/microsoft-365/copilot/cowork/cowork-plugin-development).
