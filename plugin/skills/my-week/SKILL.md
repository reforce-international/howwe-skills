---
name: my-week
description: 'Personal overview for anyone working in Howwe, not only managers. What is late, what is due in the next few days and what I have committed to, with the goal or initiative each item moves. Use for "my week", "what do I need to do", "what is late", "what have I promised", "what is on my plate", "min vecka", "vad ska jag göra", "vad har jag lovat", "vad är sent".'
---

# My week

Most people come to Howwe to see what is theirs to do. This gives one person their own picture in a minute: what is late, what is due, what they have promised the team and why it matters.

Read `references/howwe-model.md` before you start. Read `references/writing-to-howwe.md` before you offer to change anything.

## 1. Get the data

- `get_current_user` gives the user's name, their teams and, in the `description` field, their role in their own words. `list_tenants` gives the name the tenant uses for its acceleration meeting, in the `accelerationMeetingName` field.
- Call `get_user_assignments` and pass nothing, so that it answers for the calling user: their open initiatives, milestones and activities, with deadlines.
- `read_activities` with commitments and reports on the user's activities: what they committed to at the last acceleration meeting and what they have reported.
- `list_team_acceleration_meetings` for the user's teams: when the next meeting is, since commitments fall due before it.
- Resolve what the items support with `read_initiatives`, `read_milestones` or `read_goals`, only to name them.

The `overdue` field on each item tells what is late. The `deadlineDate` field tells when it is due; an initiative has an `endDate` field instead. Take "the next few days" to mean the coming seven days, or the days until the next acceleration meeting when that is later.

## 2. What goes in

1. **Late.** Past its deadline and not done.
2. **Due soon.** Due within the window, earliest first.
3. **My commitments.** What the user promised at the last meeting, how far they have come, and when it is due.
4. **Why it matters.** For the two or three most important items, the initiative or goal it moves, in one short line. When the user has described their role, pick and frame these in its light.

Use the customer's names for items and for the meeting. Address the user directly ("you"). Describe the work, never judge the person.

## 3. Form

Short and scannable, in the conversation. Nothing late? Say so first. Nothing at all? Say that too, and suggest looking at the team's milestones.

## 4. After the overview

Offer in one line to report progress or mark something as done. Follow `references/writing-to-howwe.md` for every change, or use the report-progress skill.

When the user's `description` is empty, ask once, in the same closing line or right after it, whether they want to describe their role: a sentence or two on what they do and what they are responsible for, saved in Howwe so that AI assistants can fit their help to it. On a yes, follow "The user's own role" in `references/writing-to-howwe.md`. After a no, do not ask again in this conversation. Where you keep the user's preferences between conversations, keep the no there too, so that later weeks do not ask again.
