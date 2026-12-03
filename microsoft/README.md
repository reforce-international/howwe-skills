# Microsoft 365 Copilot connector

The Howwe connector for Microsoft 365 Copilot, a federated connector in the Connectors Gallery. `package/` is the root of the ZIP, a Microsoft 365 app package: `manifest.json` (app manifest 1.30) declares the Howwe MCP server under `agentConnectors`, and `color.png` (192×192) and `outline.png` (32×32, white on transparent) are its icons.

```
bash microsoft/build.sh                 # dist/microsoft/howwe.zip, the MCP server only
bash microsoft/build.sh --with-skills   # the same, with skills/ declared in agentSkills
```

## Before the first upload: sign-in

Microsoft signs users in through an OAuth client registration of its own. It uses neither client ID metadata documents nor, since Auth0 has no registration endpoint, dynamic registration, so it needs an Auth0 application of its own.

1. In Auth0, create an application for Microsoft with the callback `https://teams.microsoft.com/api/platform/v1.0/oAuthRedirect`.
2. In the [Teams Developer Portal](https://dev.teams.microsoft.com), under **Tools** > **OAuth client registration**, add a registration with that application's client ID and secret, the authorization endpoint `https://login.howwe.io/authorize`, the token and refresh endpoint `https://login.howwe.io/oauth/token`, and the scopes `openid profile email offline_access`. Turn on PKCE, and allow its use by any Microsoft 365 organization.
3. The access token must carry the API's audience, `https://api.howwe.io/`, the `resource` in `https://api.howwe.io/.well-known/oauth-protected-resource`; the API refuses any other. Microsoft's documentation does not say that it sends an audience or a resource, so check a token, and add `?audience=https://api.howwe.io/` to the authorization endpoint if it lacks one.
4. Put the registration ID the portal shows in `referenceId` in `package/manifest.json`. It names the registration and is no secret. The build warns while the placeholder is there.

## Publishing

Test the package before submitting it: upload it in the Microsoft 365 admin center (**Manage apps** > **Upload custom app**), or with `atk install --file-path dist/microsoft/howwe.zip --scope Personal`, and check it with the Developer Portal's app validation.

Submit it in [Partner Center](https://partner.microsoft.com) under the federated connector program. Merging does not publish it: every package is certified by Microsoft. The submission asks for a test account with setup steps for the reviewers, the list of tools, at least three prompts with their expected answers, a short description of at most 80 characters, up to ten synonyms, and documentation, privacy and support links. Each customer's admin approves the connector before their organization can use it, and users need a Microsoft 365 Copilot license.

- The package holds no list of tools: Copilot reads them from the server with `tools/list`, which manifest 1.29 and later allow, so a renamed or new tool needs no new package. Every tool needs a title and `readOnlyHint`, which the server sets, and tools that write need the user's approval by default.
- Microsoft's submission page speaks of read-only search and fetch tools, while its overview of federated connectors supports tools that write. Confirm with Microsoft that the gallery takes ours, which do both.
- Raise `version` in `package/manifest.json` for every upload, and never change `id`.
- `--with-skills` adds `skills/` and declares each skill in `agentSkills`, at most 20 skills with at most 20 files besides `SKILL.md` each. That is how a Microsoft 365 plugin carries skills. Confirm with Microsoft that a gallery connector may.

Microsoft's documentation: [submit a federated connector](https://learn.microsoft.com/en-us/microsoft-365/copilot/connectors/submit-federated-connector), [federated connectors](https://learn.microsoft.com/en-us/microsoft-365/copilot/connectors/federated-connectors-overview), [remote MCP servers in a plugin](https://learn.microsoft.com/en-us/plugins/configure-plugin-mcp-servers), [package a plugin](https://learn.microsoft.com/en-us/plugins/package-plugin), [plugins with skills](https://learn.microsoft.com/en-us/microsoft-365/copilot/cowork/cowork-plugin-development).
