# OpenAI Plugin Directory

The Howwe plugin for ChatGPT and Codex. `package/` is the root of the ZIP: `plugin.json` holds the listing and the review test cases, `mcp.json` the Howwe MCP server and how users sign in to it, and `assets/` the logo. The build adds the repository's `LICENSE` and `NOTICE`.

```
bash openai/build.sh                 # dist/openai/howwe.zip, the MCP server only
bash openai/build.sh --with-skills   # the same, with skills/
```

## Publishing

Upload `dist/openai/howwe.zip` at [platform.openai.com/plugins](https://platform.openai.com/plugins) with **With MCP**, never **Skills only**. Merging does not publish it: every new ZIP is a package version that OpenAI reviews before it can be published.

- The plugin holds the MCP server only, for now. `--with-skills` adds `skills/`, which is how the skills join the same listing later. The other way round is not possible: an MCP server cannot be added to a plugin published with skills only.
- Raise `version` in `package/plugin.json` for every upload; OpenAI refuses an unchanged version.
- Changes to the MCP server's tools need no upload: OpenAI scans the server daily, or on **Rescan**, and new tools go live once approved. Its URL cannot change without OpenAI support.
- Nothing in the ZIP may run on the user's computer, such as a script, or the plugin is listed as desktop only.
- Reviewer credentials, the demo video URL and the countries go in the portal's review form, never in the ZIP.
- The review needs the domain challenge token the portal shows served at `https://api.howwe.io/.well-known/openai-apps-challenge`.

OpenAI's documentation: [package your plugin](https://developers.openai.com/plugins/build/plugins), [upload and submit](https://developers.openai.com/plugins/deploy/submission), [authentication](https://developers.openai.com/plugins/build/auth), [guidelines](https://developers.openai.com/plugins/plugin-guidelines.md).
