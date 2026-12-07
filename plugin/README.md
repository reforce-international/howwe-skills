# Howwe for Claude

Howwe is where your organization runs its strategy: the strategic plan, goals, initiatives and milestones, and the activities teams commit to at their recurring Strategy Stand-up. This plugin connects Claude to your Howwe account and teaches it how Howwe works, so you can ask about that work, prepare meetings and reports, and keep Howwe up to date in plain language.

## What it helps you with

| Skill | What you get |
|---|---|
| `my-week` | What is late, what is due in the next few days and what you have promised, with the goal or initiative each item moves |
| `stand-up-brief` | A short brief per team before its Strategy Stand-up: what has happened since the last one, what is late or due, and what to decide |
| `report-progress` | Report outcomes and goal actuals, make and complete commitments, add activities, mark activities and milestones as done, and save your own role. Claude shows every change and waits for your yes |
| `initiative-status` | How one initiative is going, and what needs attention before a review |
| `status-report` | A status report on strategy execution for a company's or unit's leadership team |
| `board-report` | The plan and progress for the board or a board committee, group management or a steering group, ending in the decisions needed |
| `owner-conversation` | A one-page brief before a one-to-one with an initiative owner, with three questions to raise |
| `customer-profile` | Your organization's own words, goals, routines and report template, so that reports fit you from the first draft |

Ask in your own words and language, for example:

- "What is on my plate this week?"
- "Prepare the brief for the sales team's Strategy Stand-up."
- "How is our pricing initiative going?"
- "Write a status report for Thursday's leadership meeting."
- "We signed 12 new customers this week, report it."

Status reports, board reports and briefs before a one-to-one come as PowerPoint, Word, PDF or a web page, in your organization's own terms. Your week and the stand-up brief come straight in the conversation.

## Get started

1. Add the Howwe plugin from the Claude directory. It works in Claude chat, Cowork and Claude Code.
2. Sign in with your Howwe account when Claude asks.
3. Ask, for example, "What is on my plate this week?"

You need a Howwe account. In Claude Code you can also install the plugin straight from this repository:

```
/plugin marketplace add reforce-international/howwe-skills
/plugin install howwe@howwe
```

## What the Howwe connector can do

The skills use only part of the Howwe MCP server: they read your Howwe data and, after your yes, report progress and outcomes, make and complete commitments, add activities, mark activities and milestones as done, and save your own role. Outside the skills, Claude can call any of the server's tools when a request calls for them, and some of them do more:

- **Send Howwe's own emails.** Adding a user sends them a welcome mail, with a link to set a password or sign in. Changing a user's email address sends a mail to the new address asking them to verify it. Making someone the owner of a top initiative signs them up for its monthly pulse mail, when your organization uses Howwe's AI. Howwe writes these mails: no tool sends a message that you or Claude write.
- **Change access.** Add people as users of your Howwe organization, change a user's sign-in email address, put users on teams or take them off, and give or take the team leader and team admin roles. Those roles let a user change a team, its work, its members and their roles, and add users, and a team leader may do the same in every team under theirs. Create teams and move them in the team hierarchy, which changes which team leaders reach them.
- **Delete for good.** Delete activities, aggregate targets, milestones and initiatives, and the reports and commitments on an activity. Deleting an aggregate target also deletes its member activities that hold no commitments or reports and support nothing else. Nothing brings a deleted item back. Archiving, which the server also does, can be undone.

The skills' rule to show each change and wait for your yes does not cover those calls, though the tools tell Claude to confirm new users' addresses, a changed email address and a team role with you first, and to archive rather than delete unless you ask for deletion. Each tool acts as the Howwe account you signed in with and does only what that account may do in the Howwe app: adding users and changing other people or teams take the tenant admin, team leader or team admin role Howwe requires for it. No Howwe tool makes anything public or handles payments.

## Your data

- **One connection.** The plugin connects to Howwe's MCP server at `https://api.howwe.io/v1/mcp` and nothing else. Claude reads and writes through it as the account you signed in with, so it sees and changes only what that account may see and change in the Howwe app.
- **No programs of its own.** The plugin is skills, written instructions that Claude follows, and the Howwe connector. It has no scripts, hooks or programs. When you ask for a file, Claude makes it with its own tools, as it would without the plugin.
- **Changes only after your yes.** Before the skills change anything in Howwe, Claude shows exactly what it will write and waits for you to confirm. The skills never send email, create users, delete or archive anything.
- **Reports stay yours.** A report made as a web page is published as a link that only you can open until you share it, when your Claude app can publish one. Otherwise it comes as a file, like PowerPoint, Word and PDF reports.
- **Your role, only with your yes.** Claude may offer once to save a sentence or two about your role. After you say yes, it is saved in Howwe as context for the AI assistants that work with Howwe. Assistants used by colleagues in your Howwe organization can read it too, for example when your manager prepares a one-to-one with you, so keep it about your work.
- **The customer profile stays with you.** It is saved where you choose: as a project file, a document you attach, or in Claude's memory.

Howwe's [privacy policy](https://www.howwe.io/legal/privacy) and [terms of service](https://www.howwe.io/legal/terms) apply to your Howwe data. For help, see [help.howwe.io](https://help.howwe.io).

## About

Made by [Howwe Technologies](https://howwe.io). Licensed under [Apache 2.0](https://github.com/reforce-international/howwe-skills/blob/main/LICENSE). To change the skills or build the packages, see [CONTRIBUTING.md](https://github.com/reforce-international/howwe-skills/blob/main/CONTRIBUTING.md).
